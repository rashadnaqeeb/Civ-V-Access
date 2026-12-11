-- Central announcement pipeline. All feature code speaks through here.
-- Pipeline: caller -> SpeechPipeline -> TextFilter -> SpeechEngine -> Tolk.
--
-- The speech rule. Callers never choose between interrupting and queueing;
-- they call SpeechPipeline.speak(text, kind) and say what kind of line it
-- is. The rule, decided here and nowhere else:
--
--   * A plain line (kind nil) interrupts only when it answers a key the
--     player just pressed. Everything else queues.
--   * SpeechPipeline.MORE continues the line spoken just before it (the
--     second half of one answer). It always queues.
--   * SpeechPipeline.EVENT reports something the game did (notifications,
--     reveals, other civs' moves, turn change). It always queues, even when
--     the game happens to raise it while a key is being handled, so a
--     side effect of the player's command never cuts off the command's own
--     answer.
--   * SpeechPipeline.SCREEN is the title of a screen or popup as it opens.
--     It always interrupts, including popups the game opens by itself
--     (choose tech, production, policy, religion): the screen in front of
--     the player has changed, and a change of UI interrupts whatever was
--     being said about the old one. Grep SCREEN to find every line it
--     covers.
--
-- One key, several lines. Plain lines in the same answer each interrupt,
-- so a later line replaces an earlier one (a sub-menu closes, its parent
-- re-reads, then the real answer speaks and cuts the re-read). Two kinds
-- of line are about the screen rather than the answer, and must not cut
-- off an answer the same key already gave:
--
--   * a SCREEN title, when the key's confirmation opened that screen
--     ("building Warrior", then the production menu's title);
--   * a re-read of the screen underneath, spoken while HandlerStack
--     re-exposes a handler after the one above it closed ("moved up",
--     then the queue menu re-reading; "Manage territory", then
--     "map mode").
--
-- Each of these interrupts when it is the first line of the key's answer,
-- and queues behind the answer otherwise. Within one answer, a line
-- identical (ignoring case) to the line just before it is dropped, so a
-- confirmation that names the screen it opens is heard once.
--
-- What "answers a key" means. InputRouter calls keyPressed() for every
-- key-down it sees. From then until the next TickPump frame (capped at
-- KEY_FRAME_SECONDS, for Contexts where nothing pumps) a plain line
-- answers that key: this covers the binding itself, the vendor input
-- handler that runs after an unconsumed dispatch, and any engine event the
-- command raises synchronously. Answers that arrive later carry an
-- explicit token instead of relying on a time window:
--
--   * TickPump.runOnce captures currentKey() when a callback is queued and
--     re-enters it through answering() when the callback runs, so a
--     deferred re-read ("speak the post-commit label next tick") still
--     answers the key, through any number of re-queues.
--   * An engine event that is the result of a command (a unit's move
--     finishing, a combat the player started) captures the token when the
--     command is sent (currentKey()) or, when the command site is not
--     reachable, takes latestKey() at event time; the listener speaks
--     inside answering(token, fn).
--
-- A token stops counting as soon as the player presses another key (a late
-- answer must never cut off the answer to a newer key) or ANSWER_SECONDS
-- after its key, whichever comes first. An expired token just makes the
-- line queue, which is always safe.
--
-- Why tokens rather than one long window: a window long enough for a move
-- or combat round-trip in multiplayer (seconds) would also let any
-- notification or AI move that lands in it interrupt, which is exactly
-- what the rule forbids. The frame window is kept only for the synchronous
-- tail of the key's own handling, where nothing the game starts by itself
-- can run.

-- speak() filters through TextFilter and outputs through SpeechEngine.
-- Included here, when this Context's env lacks them, so any module that
-- pulls SpeechPipeline in as a dependency (InputRouter, TickPump) gets a
-- working pipeline.
if TextFilter == nil then
    include("CivVAccess_TextFilter")
end
if SpeechEngine == nil then
    include("CivVAccess_SpeechEngine")
end

SpeechPipeline = {}

civvaccess_shared = civvaccess_shared or {}

SpeechPipeline.MORE = "more"
SpeechPipeline.EVENT = "event"
SpeechPipeline.SCREEN = "screen"

local DEDUPE_WINDOW_SECONDS = 0.05
-- Upper bound on the synchronous answer window when no TickPump frame
-- arrives to close it. A frame is ~16-33ms; this only matters in a Context
-- with no pump installed.
local KEY_FRAME_SECONDS = 0.25
-- Upper bound on a deferred answer. Long enough for an animated multi-tile
-- move or a multiplayer round-trip; any newer key ends it sooner.
local ANSWER_SECONDS = 10

local _enabled = true
local _lastInterruptText = nil
local _lastInterruptTime = 0

-- Swappable seams for tests.
SpeechPipeline._timeSource = os.clock
SpeechPipeline._speakAction = function(text, interrupt)
    SpeechEngine.say(text, interrupt)
end

-- Key state lives on civvaccess_shared: the key is dispatched in one
-- Context and its answer is often spoken from another (a binding fires a
-- LuaEvent, a popup Context opens), each with its own copy of this module.
--   seq    increments per key-down; a token is the seq of its key
--   time   when that key went down
--   frame  civvaccess_shared.tickFrame at that moment
--   wp/lp  the raw key, so a second dispatch of the same key-down (WorldView
--          declines, InGame retries) does not count as a new key
--   scope  explicit answer scope set by answering(): a token, false for
--          "explicitly not an answer", nil for "use the key frame"
local function keyState()
    local k = civvaccess_shared.speechKey
    if k == nil then
        k = { seq = 0, time = -math.huge, frame = -1 }
        civvaccess_shared.speechKey = k
    end
    return k
end

function SpeechPipeline.isActive()
    return _enabled
end

function SpeechPipeline.setEnabled(enabled)
    _enabled = enabled and true or false
end

function SpeechPipeline._reset()
    _lastInterruptText = nil
    _lastInterruptTime = 0
    _enabled = true
    civvaccess_shared.muted = false
    civvaccess_shared.speechKey = nil
end

-- Mark a key-down. Called by InputRouter for every key-down it handles, and
-- by input handlers that act on a key before (or instead of) dispatching it.
function SpeechPipeline.keyPressed(wp, lp)
    local k = keyState()
    local now = SpeechPipeline._timeSource()
    local frame = civvaccess_shared.tickFrame or 0
    if wp ~= nil and k.wp == wp and k.lp == lp and k.frame == frame and (now - k.time) < KEY_FRAME_SECONDS then
        return k.seq
    end
    k.seq = k.seq + 1
    k.time = now
    k.frame = frame
    k.wp = wp
    k.lp = lp
    return k.seq
end

local function tokenValid(k, token)
    return token == k.seq and (SpeechPipeline._timeSource() - k.time) <= ANSWER_SECONDS
end

-- The token of the key the current code is answering, or nil when the
-- current code is not answering a key. Capture this when sending a command
-- whose result arrives later.
function SpeechPipeline.currentKey()
    local k = keyState()
    if k.scope ~= nil then
        return k.scope or nil
    end
    if k.seq == 0 then
        return nil
    end
    if k.frame ~= (civvaccess_shared.tickFrame or 0) then
        return nil
    end
    if (SpeechPipeline._timeSource() - k.time) > KEY_FRAME_SECONDS then
        return nil
    end
    return k.seq
end

-- The token of the most recent key, whether or not the current code is
-- answering it. For engine events that are certainly the result of the
-- player's own command but whose command site can't hand over a token
-- (a combat the active player started). answering() still refuses it once
-- a newer key has gone down or it has aged out.
function SpeechPipeline.latestKey()
    local k = keyState()
    if k.seq == 0 then
        return nil
    end
    return k.seq
end

-- Run fn(...) as the answer to the key identified by token. A nil, stale or
-- superseded token runs fn as not-an-answer, so its plain lines queue.
-- Nests; the previous scope is restored even if fn throws (the error is
-- re-raised for the caller's own pcall / Log.tryCall to report).
function SpeechPipeline.answering(token, fn, ...)
    local k = keyState()
    local prior = k.scope
    if token ~= nil and tokenValid(k, token) then
        k.scope = token
    else
        k.scope = false
    end
    local results = { pcall(fn, ...) }
    k.scope = prior
    if not results[1] then
        error(results[2], 0)
    end
    return unpack(results, 2)
end

-- Run fn(...) as the game's own doing: its plain lines queue even while a
-- key is being handled. For a listener that can fire synchronously inside
-- a key's command but reports a side effect of it (a rebuilt list, a
-- changed preamble) rather than the key's answer.
function SpeechPipeline.asGameEvent(fn, ...)
    return SpeechPipeline.answering(nil, fn, ...)
end

-- Wrap fn so that, whenever it is later called, it runs as the answer to
-- the key being answered now (if any). TickPump.runOnce uses this.
function SpeechPipeline.carryKey(fn)
    local token = SpeechPipeline.currentKey()
    if token == nil then
        return fn
    end
    return function(...)
        return SpeechPipeline.answering(token, fn, ...)
    end
end

-- Decide (interrupt, token) for a line: token is the key it answers, or
-- nil when it is not part of any key's answer.
local function decide(kind)
    -- Kinds are strings. Anything else is a trailing return value from a
    -- text-producing call (speak(item:announce(menu)) also passes the
    -- item's sections table), so it means "plain line", as it always did.
    if type(kind) ~= "string" then
        kind = nil
    end
    if kind == SpeechPipeline.EVENT then
        return false, nil
    end
    local token = SpeechPipeline.currentKey()
    if kind == SpeechPipeline.MORE then
        return false, token
    end
    if kind ~= nil and kind ~= SpeechPipeline.SCREEN then
        Log.error("SpeechPipeline.speak: unknown kind '" .. tostring(kind) .. "'; queueing")
        return false, token
    end
    local aboutScreen = kind == SpeechPipeline.SCREEN or (civvaccess_shared.speechReexposing or 0) > 0
    if aboutScreen and token ~= nil and keyState().answered == token then
        return false, token
    end
    if kind == SpeechPipeline.SCREEN then
        return true, token
    end
    return token ~= nil, token
end

-- Hotseat hard mute: civvaccess_shared.muted is set by the Ctrl+Shift+F12
-- hook in InputRouter; it lives on civvaccess_shared so every Context's
-- SpeechPipeline include reads the same flag.
function SpeechPipeline.speak(text, kind)
    if not _enabled or civvaccess_shared.muted then
        return
    end
    local filtered = TextFilter.filter(text)
    if filtered == nil or filtered == "" then
        return
    end
    local interrupt, token = decide(kind)
    local k = keyState()
    local folded = string.lower(filtered)
    if token ~= nil and k.answered == token and k.answeredText == folded then
        return
    end
    if token ~= nil then
        k.answered = token
        k.answeredText = folded
    end
    if interrupt then
        local now = SpeechPipeline._timeSource()
        if filtered == _lastInterruptText and (now - _lastInterruptTime) < DEDUPE_WINDOW_SECONDS then
            return
        end
        _lastInterruptText = filtered
        _lastInterruptTime = now
    end
    SpeechPipeline._speakAction(filtered, interrupt)
end

function SpeechPipeline.stop()
    SpeechEngine.stop()
end
