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
-- and queues behind the answer otherwise. A re-read is also held for a
-- couple of frames and dropped if the screen is covered again at once;
-- see hold() below. Within one answer, a line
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
    civvaccess_shared.speechHeld = nil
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
-- the key being answered now (if any). TickPump.runOnce uses this. The
-- wrapper holds answering as an upvalue and, if this Context's env has
-- been wiped by the time it runs (its SpeechPipeline global reads nil),
-- does nothing rather than throw; TickPump drops such callbacks before
-- calling them, so this is the second line of defence.
function SpeechPipeline.carryKey(fn)
    local token = SpeechPipeline.currentKey()
    if token == nil then
        return fn
    end
    local answering = SpeechPipeline.answering
    return function(...)
        if SpeechPipeline == nil then
            return
        end
        return answering(token, fn, ...)
    end
end

-- Decide (interrupt, token) for a line: token is the key it answers, or
-- nil when it is not part of any key's answer. aboutScreen marks a re-read
-- of a re-exposed screen (see the header).
local function decide(kind, token, aboutScreen)
    if kind == SpeechPipeline.EVENT then
        return false, nil
    end
    if kind == SpeechPipeline.MORE then
        return false, token
    end
    if kind ~= nil and kind ~= SpeechPipeline.SCREEN then
        Log.error("SpeechPipeline.speak: unknown kind '" .. tostring(kind) .. "'; queueing")
        return false, token
    end
    aboutScreen = aboutScreen or kind == SpeechPipeline.SCREEN
    if aboutScreen and token ~= nil and keyState().answered == token then
        return false, token
    end
    if kind == SpeechPipeline.SCREEN then
        return true, token
    end
    return token ~= nil, token
end

local function emit(filtered, kind, token, aboutScreen)
    if not _enabled or civvaccess_shared.muted then
        return
    end
    local interrupt
    interrupt, token = decide(kind, token, aboutScreen)
    local k = keyState()
    local folded = string.lower(filtered)
    if token ~= nil and k.answered == token and k.answeredText == folded then
        return
    end
    if token ~= nil then
        k.answered = token
        k.answeredText = folded
    end
    if token ~= nil then
        k.spoken = (k.spoken or 0) + 1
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

-- Re-reads of a re-exposed screen are held for a couple of frames before
-- they speak. A handler is often only uncovered for an instant: one screen
-- closes and the next opens (Pause Menu to Save, leader screen to trade),
-- and the floor of the map stack (Scanner, "map mode") is re-exposed in
-- between though the player never lands on it. The hold drops the re-read
-- when, before it speaks:
--   * a handler is pushed on top (another screen covered it);
--   * a later re-exposure happened (only the screen the player ends up on
--     is read);
--   * the same key spoke another line after it (the old behaviour, where
--     the later line interrupted the re-read, now without the half-word).
-- Otherwise it speaks with the key's token it was held under, so it still
-- answers that key (interrupting as its first line, following its earlier
-- lines). State lives on civvaccess_shared: HandlerStack bumps the push and
-- re-exposure counters from whichever Context mutates the stack.
local HOLD_FRAMES = 2

-- Each hold schedules its own flush, which only acts while that hold is
-- still the current one; a superseded or reset hold's flush does nothing,
-- so no flag can strand later holds if a flush never runs.
local function flushHeld(held)
    if civvaccess_shared.speechHeld ~= held then
        return
    end
    held.frames = held.frames - 1
    if held.frames > 0 then
        TickPump.runOnce(function()
            flushHeld(held)
        end)
        return
    end
    civvaccess_shared.speechHeld = nil
    if (civvaccess_shared.stackPushes or 0) ~= held.pushes then
        return
    end
    if (civvaccess_shared.speechReexposeGen or 0) ~= held.gen then
        return
    end
    if (keyState().spoken or 0) ~= held.spoken then
        return
    end
    if held.token ~= nil and keyState().noRereadFor == held.token then
        return
    end
    for _, line in ipairs(held.lines) do
        SpeechPipeline.answering(held.token, function()
            emit(line.text, line.kind, SpeechPipeline.currentKey(), true)
        end)
    end
end

local function hold(filtered, kind)
    local gen = civvaccess_shared.speechReexposeGen or 0
    local held = civvaccess_shared.speechHeld
    if held == nil or held.gen ~= gen then
        held = {
            lines = {},
            gen = gen,
            pushes = civvaccess_shared.stackPushes or 0,
            token = SpeechPipeline.currentKey(),
            frames = HOLD_FRAMES,
        }
        civvaccess_shared.speechHeld = held
        TickPump.runOnce(function()
            flushHeld(held)
        end)
    end
    held.lines[#held.lines + 1] = { text = filtered, kind = kind }
    held.spoken = keyState().spoken or 0
end

-- The current key's action tears down the screens behind it (loading a
-- save from the in-game Load menu): re-reads of screens re-exposed as they
-- close during this key's answer are dropped rather than read out on the
-- way to the load screen.
function SpeechPipeline.dropRereads()
    local token = SpeechPipeline.currentKey()
    if token ~= nil then
        keyState().noRereadFor = token
    end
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
    -- Kinds are strings. Anything else is a trailing return value from a
    -- text-producing call (speak(item:announce(menu)) also passes the
    -- item's sections table), so it means "plain line", as it always did.
    if type(kind) ~= "string" then
        kind = nil
    end
    local reexposing = (civvaccess_shared.speechReexposing or 0) > 0
    if reexposing and kind ~= SpeechPipeline.EVENT and TickPump ~= nil then
        hold(filtered, kind)
        return
    end
    emit(filtered, kind, SpeechPipeline.currentKey(), reexposing)
end

function SpeechPipeline.stop()
    SpeechEngine.stop()
end
