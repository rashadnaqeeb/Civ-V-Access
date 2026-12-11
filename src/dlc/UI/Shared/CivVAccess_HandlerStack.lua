-- LIFO stack of active UI handlers. Top of stack is the currently focused
-- screen; InputRouter walks from the top. State lives on the proxy-owned
-- civvaccess_shared table so every Context sandbox references the same stack.
--
-- Handler shape (a plain Lua table pushed onto the stack):
--   name               (string, required) unique-ish; used by removeByName and logs.
--   capturesAllInput   (bool, default false) barrier for InputRouter's top-down
--                      walk. Stays false for almost all handlers. Set true only
--                      for modal-like contexts (popups, confirmations, overlays)
--                      that should swallow unbound keys.
--   bindings           (array, optional) entries built with HandlerStack.bind:
--                      {key, mods, fn, help}. The handler owns its bindings;
--                      there is no central registry. `help` is the binding's
--                      line in the ? help overlay, or false for a binding
--                      deliberately left out of help (no-op blocks, keys a
--                      sibling binding's line already covers, keys that do
--                      nothing in the current game). nil is a bug: push logs
--                      it and the binding_help test suite fails on it.
--                      A help line is {keyLabel, description, when?}: keyLabel
--                      is a TXT_KEY for a merged, human-readable chord label
--                      ("Up/Down", "Ctrl+Shift+Left/Right") and description is
--                      a TXT_KEY, or a fn returning one for a key whose
--                      meaning follows a live mode. `when` (fn -> bool), if
--                      present, is evaluated every time the overlay opens and
--                      hides the line while false, for a binding whose
--                      availability follows a live setting. Several bindings
--                      share one line table to merge chords ("Up/Down").
--                      Entries without a key are help rows rather than
--                      bindings; dispatch never matches them:
--                        HandlerStack.helpOnly(line, key?, mods?)  a key
--                          handled outside bindings (engine passthrough keys,
--                          the InputRouter numpad mirror, an installed
--                          screen's Esc through priorInput). key / mods name
--                          the chord when there is one, so a higher handler
--                          binding it hides the row.
--                        HandlerStack.typeAheadHelp(line)  the type-ahead
--                          letters, listed only while the handler is the top
--                          of the stack (InputRouter feeds type-ahead to the
--                          top handler only).
--                        HandlerStack.helpSlot(name)  list the help of the
--                          reachable handler named `name` at this point
--                          instead of at that handler's own stack position.
--                      ? help lists each handler's lines in bindings order,
--                      one row per keyLabel, so the bindings array also sets
--                      the help order. A line is left out when every chord
--                      it covers is bound by a handler above it (or earlier
--                      in the same handler), help = false no-ops included,
--                      since those keys never reach it. See
--                      HandlerStack.collectHelpEntries.
--   onActivate         (fn(self), optional) fired on push / re-exposure
--                      (becomes top of stack).
--   onSuspend          (fn(self), optional) fired when this handler stops being
--                      the top because something is pushed above it. Distinct
--                      from onDeactivate: the handler is still on the stack and
--                      will receive onActivate again when re-exposed. Use for
--                      pausing background work that only makes sense while the
--                      handler is the input target (looping audio, periodic
--                      polling). onDeactivate is for cleanup that runs when
--                      the handler is being removed.
--   onDeactivate       (fn(self), optional) fired on removal from the stack.
--   tick               (fn(self), optional) called every frame by TickPump on
--                      the active handler only.
--   blocksPushAbove    (fn(self, incoming) -> bool, optional) gate predicate
--                      consulted by push when this handler is the top. Return
--                      true to refuse the incoming handler a spot above this
--                      one (it is tucked just below instead, silently, and
--                      surfaces when this handler is removed). For hard modal
--                      gates like the hotseat PlayerChange switcher that must
--                      not be buried by events the engine draws behind them.
--   beaconsTransparent (bool, default false) handler is treated as pass-
--                      through by Beacons.refresh's top-down stack walk.
--                      For cursor-still-on-map flows like the Tab unit-
--                      action menu and the target / strike / gift pickers
--                      where the user is still on the world map and the
--                      audio bookmarks should keep playing despite a non-
--                      Baseline handler being on top.
--
-- Push when a screen opens; removeByName when it closes.

HandlerStack = {}

civvaccess_shared = civvaccess_shared or {}
civvaccess_shared.stack = civvaccess_shared.stack or {}
local _shared = civvaccess_shared

-- Forward declaration; defined below. Referenced by invoke / fireOnActivate
-- so a callback whose owning Context env has been wiped is skipped rather
-- than called (it would throw on its first global access).
local isDeadEnv

-- Mutation listener for stack-driven side effects (currently Beacons.
-- refresh, which evaluates the audibility policy). Stored on the shared
-- table -- not on HandlerStack itself -- because every Context that
-- includes CivVAccess_HandlerStack gets its own HandlerStack global, so
-- a per-Context field would only fire for mutations from the Context
-- that registered the listener. civvaccess_shared is the proxy-injected
-- cross-Context bridge; storing here lets a push from CityView /
-- ChooseProductionPopup / etc. also reach the listener registered by
-- Beacons in WorldView. Single-listener slot rather than a registry; if
-- a second subscriber ever materializes, change to a table and append-
-- only.
-- envProbe is an optional closure created in the same env as fn (Beacons
-- registers it from the in-game WorldView env). notifyMutated probes it to
-- detect a wiped env and drop the dead registration instead of calling fn.
function HandlerStack.setOnMutated(fn, envProbe)
    _shared.onMutated = fn
    _shared.onMutatedProbe = envProbe
end

local function notifyMutated()
    local fn = _shared.onMutated
    if type(fn) ~= "function" then
        return
    end
    -- The onMutated closure (Beacons.refresh) is captured in the in-game
    -- WorldView env. After a return to the front-end -- or load-from-game --
    -- that env is wiped and the closure throws on its first global access
    -- (civvaccess_shared reads nil). Front-end screens drive their own
    -- BaseMenu pushes through this same shared stack, so without the probe
    -- every lobby / staging mutation re-fires the dead closure. Drop a dead
    -- registration; a fresh in-game boot re-registers through setOnMutated.
    local probe = _shared.onMutatedProbe
    if type(probe) == "function" then
        local ok, alive = pcall(probe)
        if not (ok and alive) then
            _shared.onMutated = nil
            _shared.onMutatedProbe = nil
            return
        end
    end
    Log.tryCall("HandlerStack.onMutated", fn)
end

local function invoke(handler, methodName)
    -- A handler re-exposed by pop / removeByName may be a floor handler
    -- (Scanner) stranded from a prior game; its onActivate closure throws in
    -- the wiped env. Skip rather than call -- the dead entry is evicted by
    -- purgeDeadEnv or the next in-game boot's removeByName.
    if isDeadEnv(handler) then
        return
    end
    local fn = handler[methodName]
    if type(fn) ~= "function" then
        return
    end
    local ok, err = pcall(fn, handler)
    if not ok then
        Log.error("HandlerStack " .. methodName .. " failed on '" .. tostring(handler.name) .. "': " .. tostring(err))
    end
    return ok
end

-- Constructor for a single binding entry. Handlers import this as
-- `local bind = HandlerStack.bind` so call sites read as bind(key, mods, fn, help).
-- help is a help line table or false; see the bindings field in the header.
function HandlerStack.bind(key, mods, fn, help)
    return { key = key, mods = mods, fn = fn, help = help }
end

-- Help row for a key handled outside the bindings walk. Sits in the bindings
-- array so it takes its place in the help order; it has no key, so dispatch
-- never matches it. key / mods, when given, name the chord the row describes
-- so a handler above that binds the chord hides it, as for a binding.
function HandlerStack.helpOnly(line, key, mods)
    return { help = line, helpKey = key, helpMods = mods }
end

-- Help row for the type-ahead letters. InputRouter routes printable keys to
-- the top handler's handleSearchInput only, so the row is listed only while
-- its handler is the top of the stack.
function HandlerStack.typeAheadHelp(line)
    return { help = line, typeAhead = true }
end

-- Help row that lists the help of the reachable handler named `name` at this
-- point. That handler's own stack position then contributes nothing. Lets a
-- handler stacked above (Scanner over Baseline) have its keys read in the
-- middle of the lower handler's list rather than at the top.
function HandlerStack.helpSlot(name)
    return { helpSlot = name }
end

-- MOD_ALT bit-mask value mirrored from individual handlers (Civ V's modifier
-- mask: 1=Shift, 2=Ctrl, 4=Alt). Hardcoded here so the shared block helper
-- below doesn't have to take it as a parameter.
local MOD_ALT = 4
local function noop() end

-- Append Alt-blocked direct-move and quick-action no-op bindings to a
-- handler's `bindings` array. Used by interface modes that need to suppress
-- Baseline's Alt+QAZEDC direct-move and Alt+letter quick-action bindings
-- while a target / strike / gift picker is live -- e.g. UnitTargetMode,
-- GiftMode, CityRangeStrikeMode. Without these blocks, a stray Alt+key
-- during target mode commits a movement / fortify / pillage on the actor
-- and fights the picker.
--
-- opts:
--   directMove   bool. Block Q,E,A,D,Z,C (the 6 hex-direction keys).
--                Default true for all three callers.
--   quickActions bool. Block F,S,W,H,P,R,U,M,X (sleep / sentry / wake / heal /
--                pillage / ranged / upgrade / move-to / skip turn). Set by
--                UnitTargetMode and GiftMode; CityRangeStrikeMode leaves these
--                unblocked. M is in the list because Alt+M's quickAction re-
--                enters target mode -- without the block, pressing Alt+M while
--                target mode is already on top stacks a second copy.
function HandlerStack.appendAltBlocks(bindings, opts)
    opts = opts or {}
    if opts.directMove ~= false then
        bindings[#bindings + 1] = HandlerStack.bind(Keys.Q, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.E, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.A, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.D, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.Z, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.C, MOD_ALT, noop, false)
    end
    if opts.quickActions then
        bindings[#bindings + 1] = HandlerStack.bind(Keys.F, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.S, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.W, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.H, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.P, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.R, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.U, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.M, MOD_ALT, noop, false)
        bindings[#bindings + 1] = HandlerStack.bind(Keys.X, MOD_ALT, noop, false)
    end
end

-- Append no-op blocks for the squad map-mode keys (the Alt+arrow squad
-- family and F11). Called by the unit / city pickers so a squad-management
-- key pressed mid-pick neither opens the squad editor / menu over the picker
-- nor (for Alt+Up) trips the exclusive-picker refusal with a stray squad
-- readout from the Baseline handler. Gate the call on
-- EngineData.squadsAvailable() at the call site: these keys are only
-- Baseline-bound while squads are live, and blocking them unconditionally
-- would swallow vanilla engine bindings (e.g. F11) outside squad play.
function HandlerStack.appendSquadBlocks(bindings)
    bindings[#bindings + 1] = HandlerStack.bind(Keys.VK_UP, MOD_ALT, noop, false)
    bindings[#bindings + 1] = HandlerStack.bind(Keys.VK_DOWN, MOD_ALT, noop, false)
    bindings[#bindings + 1] = HandlerStack.bind(Keys.VK_LEFT, MOD_ALT, noop, false)
    bindings[#bindings + 1] = HandlerStack.bind(Keys.VK_RIGHT, MOD_ALT, noop, false)
    bindings[#bindings + 1] = HandlerStack.bind(Keys.VK_F11, 0, noop, false)
end

function HandlerStack._reset()
    _shared.stack = {}
end

-- Detect whether a handler's owning Context env has been wiped. The probe
-- is a closure captured in the handler's home env at create time; if that
-- env's globals are nil (the case after a skin-set transition unloads the
-- Context, e.g. front-end-to-in-game on game start, or load-game-from-game
-- wiping in-game Contexts), the probe returns nil/false and we treat the
-- handler as dead. Handlers without a probe are assumed alive (subs that
-- aren't BaseMenu-built, like Help / per-screen pickers, opt out by
-- omission).
function isDeadEnv(handler)
    if handler == nil then
        return false
    end
    local probe = handler._envProbe
    if type(probe) ~= "function" then
        return false
    end
    local ok, alive = pcall(probe)
    return not (ok and alive)
end

-- Walk the stack top-to-bottom and remove any entry whose env probe says
-- the owning Context's env has been wiped. Used at LoadScreenClose to
-- evict front-end handlers stranded by the skin transition (WaitingForPlayers,
-- LoadScreen, etc.) before in-game seating runs, and at the start of every
-- InputRouter dispatch as defense-in-depth in case the wipe lands after
-- LoadScreenClose. onDeactivate is intentionally NOT invoked: it is itself
-- a closure in the dead env and would throw on its first global access.
--
-- Also removes a handler whose _orphanProbe says its Context is hidden
-- (BaseMenu.install's evictWhenHidden): a modal the engine took down
-- without firing the hide that would have popped it. A probe that throws
-- keeps the handler (the dead-env check covers a wiped env).
local function isOrphaned(handler)
    local probe = handler._orphanProbe
    if type(probe) ~= "function" then
        return false
    end
    local ok, hidden = pcall(probe)
    return ok and hidden == true
end

function HandlerStack.purgeDeadEnv()
    local removed = 0
    for i = #_shared.stack, 1, -1 do
        local h = _shared.stack[i]
        if isOrphaned(h) then
            table.remove(_shared.stack, i)
            removed = removed + 1
            Log.warn("HandlerStack.purgeDeadEnv: evicted handler '" .. tostring(h.name) .. "' whose Context is hidden")
        elseif isDeadEnv(h) then
            table.remove(_shared.stack, i)
            removed = removed + 1
            Log.warn(
                "HandlerStack.purgeDeadEnv: evicted dead-env handler '"
                    .. tostring(h.name)
                    .. "' (depth="
                    .. #_shared.stack
                    .. ")"
            )
        end
    end
    return removed
end

function HandlerStack.count()
    return #_shared.stack
end

function HandlerStack.active()
    return _shared.stack[#_shared.stack]
end

function HandlerStack.at(i)
    return _shared.stack[i]
end

-- Keyed bindings whose help is nil: the author neither named a help line
-- nor opted out with false. Returned in bindings order. The binding_help
-- test suite asserts this is empty for every handler factory.
function HandlerStack.bindingsMissingHelp(handler)
    local out = {}
    if type(handler.bindings) ~= "table" then
        return out
    end
    for _, b in ipairs(handler.bindings) do
        if b.key ~= nil and b.help == nil then
            out[#out + 1] = b
        end
    end
    return out
end

-- Log every binding that has no help decision, so a key missing from the ?
-- help overlay is visible in the log rather than silently absent.
local function warnIfMissingHelp(handler, callerName)
    for _, b in ipairs(HandlerStack.bindingsMissingHelp(handler)) do
        Log.warn(
            "HandlerStack."
                .. callerName
                .. ": '"
                .. tostring(handler.name)
                .. "' binding key="
                .. tostring(b.key)
                .. " mods="
                .. tostring(b.mods)
                .. " has no help line; ? help will not list it."
                .. " Set help to a line (or false to leave it out)."
        )
    end
end

-- Fire onActivate when a handler becomes the new top. Returns false (and
-- logs) if the callback throws, so the caller can refuse the push and
-- avoid leaving a half-installed handler on the stack.
-- Re-expose a handler that was under the one just removed. Its onActivate
-- re-reads where the player is; SpeechPipeline reads these markers to hold
-- that re-read briefly (dropping it if another screen covers it or a later
-- re-exposure supersedes it) and to keep it behind a line the same key
-- already spoke. Shared because the speech may come from another Context's
-- SpeechPipeline copy.
local function reexpose(handler)
    civvaccess_shared.speechReexposeGen = (civvaccess_shared.speechReexposeGen or 0) + 1
    civvaccess_shared.speechReexposing = (civvaccess_shared.speechReexposing or 0) + 1
    invoke(handler, "onActivate")
    civvaccess_shared.speechReexposing = civvaccess_shared.speechReexposing - 1
end

local function fireOnActivate(handler, callerName, abortVerb)
    -- A handler going on top covers whatever was re-exposed a moment ago;
    -- SpeechPipeline drops that screen's held re-read (see its header).
    civvaccess_shared.stackPushes = (civvaccess_shared.stackPushes or 0) + 1
    if isDeadEnv(handler) then
        return true
    end
    local fn = handler.onActivate
    if type(fn) ~= "function" then
        return true
    end
    local ok, err = pcall(fn, handler)
    if not ok then
        Log.error(
            "HandlerStack."
                .. callerName
                .. " onActivate failed on '"
                .. tostring(handler.name)
                .. "': "
                .. tostring(err)
                .. " (handler not "
                .. abortVerb
                .. ")"
        )
        return false
    end
    return true
end

function HandlerStack.push(handler)
    if handler == nil then
        Log.warn("HandlerStack.push: nil handler")
        return false
    end
    warnIfMissingHelp(handler, "push")
    -- A gate handler on top can refuse to let an unsolicited handler land
    -- above it. The hotseat PlayerChange switcher uses this: during a player
    -- handoff the engine can show a full-screen event (a diplo popup, etc.)
    -- drawn behind the switcher, and its handler would otherwise push on top
    -- here, stealing input and announcing a screen the user can't see. A
    -- blocked handler is tucked just below the gate instead -- it never
    -- becomes the top, so onActivate (and its announcement) never fires and
    -- input keeps routing to the switcher. It surfaces normally when the gate
    -- is removed, because removeByName reactivates the new top. The gate's
    -- predicate decides what to allow through (its own children, the global
    -- Settings / Help overlays), so the user's own actions still open on top.
    local gateTop = _shared.stack[#_shared.stack]
    if gateTop ~= nil and type(gateTop.blocksPushAbove) == "function" then
        local ok, blocked = pcall(gateTop.blocksPushAbove, gateTop, handler)
        if not ok then
            Log.error(
                "HandlerStack.push: blocksPushAbove on '" .. tostring(gateTop.name) .. "' failed: " .. tostring(blocked)
            )
        elseif blocked then
            table.insert(_shared.stack, #_shared.stack, handler)
            Log.debug(
                "HandlerStack.push tucked '"
                    .. tostring(handler.name)
                    .. "' below gate '"
                    .. tostring(gateTop.name)
                    .. "' (depth="
                    .. #_shared.stack
                    .. ")"
            )
            notifyMutated()
            return true
        end
    end
    -- Mutual exclusion for the map-overlay pickers (UnitTargetMode,
    -- SquadMoveMode, GiftMode, CityRangeStrike). They all sit above Baseline
    -- with capturesAllInput = false so cursor / info keys fall through, which
    -- also means a Baseline key that enters a second picker (Alt+M from a
    -- squad destination pick, Alt+Up from a unit target pick, a gift from the
    -- diplo screen, etc.) would stack two half-active pickers. Refuse the
    -- second one; the caller's enter() unwinds whatever engine interface mode
    -- it set on the way in. Dead-env pickers stranded from a prior game don't
    -- count -- they are evicted on the next boot.
    if handler.exclusivePicker then
        for i = #_shared.stack, 1, -1 do
            local existing = _shared.stack[i]
            if existing.exclusivePicker and not isDeadEnv(existing) then
                Log.debug(
                    "HandlerStack.push refused '"
                        .. tostring(handler.name)
                        .. "': exclusive picker '"
                        .. tostring(existing.name)
                        .. "' already active"
                )
                return false
            end
        end
    end
    if not fireOnActivate(handler, "push", "pushed") then
        return false
    end
    -- Suspend the previously-top handler before the new one shadows it.
    -- onSuspend fires after the new handler's onActivate has succeeded so
    -- a refused push (onActivate threw) doesn't strand the previous top
    -- in a half-suspended state.
    local prevTop = _shared.stack[#_shared.stack]
    if prevTop ~= nil then
        invoke(prevTop, "onSuspend")
    end
    _shared.stack[#_shared.stack + 1] = handler
    Log.debug("HandlerStack.push '" .. tostring(handler.name) .. "' (depth=" .. #_shared.stack .. ")")
    notifyMutated()
    return true
end

-- Insert a handler at a specific stack position. idx 1 is the bottom; idx
-- equal to count()+1 is the top and is equivalent to push. onActivate fires
-- only when the inserted handler becomes the new top -- inserting below the
-- current top leaves the active handler unchanged, so no announcement.
--
-- Used by Boot to seat Baseline / Scanner at the floor of the in-game stack
-- without burying any popup (PlayerChange in hotseat) that pushed itself
-- before LoadScreenClose fired.
function HandlerStack.insertAt(handler, idx)
    if handler == nil then
        Log.warn("HandlerStack.insertAt: nil handler")
        return false
    end
    warnIfMissingHelp(handler, "insertAt")
    local n = #_shared.stack
    if type(idx) ~= "number" or idx < 1 or idx > n + 1 then
        Log.warn(
            "HandlerStack.insertAt: idx out of range ("
                .. tostring(idx)
                .. ", stack size "
                .. n
                .. ") for '"
                .. tostring(handler.name)
                .. "'"
        )
        return false
    end
    if idx == n + 1 and not fireOnActivate(handler, "insertAt", "inserted") then
        return false
    end
    -- Same suspend rule as push: when the inserted handler becomes the
    -- new top, the previous top gets onSuspend. Insertions below the top
    -- don't change who is responsible for input, so no suspend fires.
    if idx == n + 1 and n > 0 then
        invoke(_shared.stack[n], "onSuspend")
    end
    table.insert(_shared.stack, idx, handler)
    Log.debug(
        "HandlerStack.insertAt '" .. tostring(handler.name) .. "' (idx=" .. idx .. ", depth=" .. #_shared.stack .. ")"
    )
    notifyMutated()
    return true
end

-- Handlers stacked above the topmost one named `name`, bottom to top. Empty
-- when it is the top or not on the stack.
function HandlerStack.above(name)
    local out = {}
    for i = #_shared.stack, 1, -1 do
        if _shared.stack[i].name == name then
            for j = i + 1, #_shared.stack do
                out[#out + 1] = _shared.stack[j]
            end
            break
        end
    end
    return out
end

-- Seat handler just beneath the lowest of `subs` still on the stack, or push
-- it when none survive. Used by the installs to return a screen under the
-- sub-menus it had open before a Ctrl+I pedia round trip hid it: the subs
-- outlive the hide, and a plain push would bury them under the screen.
-- Inserting below the top fires no onActivate, so the sub the user is in
-- stays active and silent. Each surviving sub then gets onScreenReshown, for
-- subs holding the screen's controls that its show may have rebuilt (a
-- pulldown sub-menu re-captures its entries).
function HandlerStack.pushBeneath(handler, subs)
    local idx = nil
    local surviving = {}
    for i = 1, #_shared.stack do
        for _, sub in ipairs(subs) do
            if _shared.stack[i] == sub then
                idx = idx or i
                surviving[#surviving + 1] = sub
                break
            end
        end
    end
    if idx == nil then
        return HandlerStack.push(handler)
    end
    local ok = HandlerStack.insertAt(handler, idx)
    for _, sub in ipairs(surviving) do
        invoke(sub, "onScreenReshown")
    end
    return ok
end

function HandlerStack.pop()
    local n = #_shared.stack
    if n == 0 then
        Log.warn("HandlerStack.pop: empty stack")
        return nil
    end
    local top = _shared.stack[n]
    _shared.stack[n] = nil
    invoke(top, "onDeactivate")
    Log.debug("HandlerStack.pop '" .. tostring(top.name) .. "' (depth=" .. #_shared.stack .. ")")
    local newTop = _shared.stack[#_shared.stack]
    if newTop ~= nil then
        reexpose(newTop)
    end
    notifyMutated()
    return top
end

function HandlerStack.replace(handler)
    local n = #_shared.stack
    if n > 0 then
        local top = _shared.stack[n]
        _shared.stack[n] = nil
        invoke(top, "onDeactivate")
        Log.debug("HandlerStack.replace '" .. tostring(top.name) .. "' (depth=" .. #_shared.stack .. ")")
    end
    return HandlerStack.push(handler)
end

function HandlerStack.popAbove(target)
    local found = false
    for i = 1, #_shared.stack do
        if _shared.stack[i] == target then
            found = true
            -- Pop everything above i without reactivating intermediates.
            for j = #_shared.stack, i + 1, -1 do
                local h = _shared.stack[j]
                _shared.stack[j] = nil
                invoke(h, "onDeactivate")
                Log.debug("HandlerStack.popAbove '" .. tostring(h.name) .. "' (depth=" .. #_shared.stack .. ")")
            end
            -- Target is now the top and is (re)exposed.
            reexpose(_shared.stack[i])
            notifyMutated()
            break
        end
    end
    return found
end

-- reactivate defaults true. Pass false when the caller is about to push
-- something (BaseMenu.install's idempotent clear before repush):
-- firing onActivate on the handler underneath would spuriously announce a
-- screen the user is about to be pulled off of.
function HandlerStack.removeByName(name, reactivate)
    if reactivate == nil then
        reactivate = true
    end
    for i = #_shared.stack, 1, -1 do
        if _shared.stack[i].name == name then
            local h = _shared.stack[i]
            local wasTop = (i == #_shared.stack)
            table.remove(_shared.stack, i)
            invoke(h, "onDeactivate")
            Log.debug("HandlerStack.removeByName '" .. tostring(h.name) .. "' (depth=" .. #_shared.stack .. ")")
            if wasTop and reactivate then
                local newTop = _shared.stack[#_shared.stack]
                if newTop ~= nil then
                    reexpose(newTop)
                end
            end
            notifyMutated()
            return true
        end
    end
    return false
end

-- Drain edit-mode subs above the named handler by invoking each sub's plain-
-- Esc binding (which runs the sub's commit-cancel exit path), then remove
-- the named handler. For BaseMenu hosts that can have BaseMenuEditMode subs
-- pushed above them, where closing the host without first running the sub's
-- exit would orphan EditMode state (RegisterCallback still wrapping the
-- EditBox, _editMode flag still set on the dead sub). Falls back to a hard
-- pop if a sub has no plain-Esc binding or if its binding throws -- without
-- the fallback the inner loop would never advance past the sub.
--
-- Returns true when the named handler was found and removed; false when
-- it isn't on the stack (caller treats false as "already closed", which is
-- how toggle-pattern callers detect they should open instead of close).
function HandlerStack.drainAndRemove(name, reactivate)
    if reactivate == nil then
        reactivate = true
    end
    for i = #_shared.stack, 1, -1 do
        if _shared.stack[i].name == name then
            while #_shared.stack > i do
                local top = _shared.stack[#_shared.stack]
                local escBinding
                if type(top.bindings) == "table" then
                    for _, b in ipairs(top.bindings) do
                        if b.key == Keys.VK_ESCAPE and (b.mods or 0) == 0 then
                            escBinding = b
                            break
                        end
                    end
                end
                if escBinding ~= nil then
                    if
                        not Log.tryCall(
                            "HandlerStack.drainAndRemove: sub '" .. tostring(top.name) .. "' Esc",
                            escBinding.fn
                        )
                    then
                        HandlerStack.pop()
                    end
                else
                    HandlerStack.pop()
                end
            end
            HandlerStack.removeByName(name, reactivate)
            return true
        end
    end
    return false
end

function HandlerStack.deactivateAll()
    for i = #_shared.stack, 1, -1 do
        local h = _shared.stack[i]
        _shared.stack[i] = nil
        invoke(h, "onDeactivate")
    end
    notifyMutated()
end

function HandlerStack.clear()
    _shared.stack = {}
    notifyMutated()
end

-- Always-on help rows appended at the bottom of every collected list, for
-- the mod-wide hotkeys InputRouter handles before the bindings walk, so no
-- handler binds them. Help lines, same shape as a binding's help.
HandlerStack.commonHelpEntries = {
    {
        keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_F12",
        description = "TXT_KEY_CIVVACCESS_HELP_DESC_OPEN_SETTINGS",
    },
    {
        keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_SHIFT_F12",
        description = "TXT_KEY_CIVVACCESS_HELP_DESC_TOGGLE_MUTE",
    },
}

-- A line carrying `when` is listed only while its predicate holds, so a
-- binding behind a live setting is advertised exactly when it fires. Declined
-- lines never claim their keyLabel, leaving a lower handler's meaning for
-- the same chord free to surface. A throwing predicate drops the row and logs:
-- a help list that promises a dead key sends the user hunting for a feature
-- that isn't there.
local function helpLineActive(line)
    if line.when == nil then
        return true
    end
    local ok, active = pcall(line.when)
    if not ok then
        Log.error(
            "HandlerStack.collectHelpEntries: `when` predicate for '"
                .. tostring(line.keyLabel)
                .. "' failed: "
                .. tostring(active)
        )
        return false
    end
    return active == true
end

-- A function description names the TXT_KEY for the live mode. Resolved at
-- collect time so the overlay reads the key's current meaning. A throwing
-- resolver drops the row and logs, same reasoning as `when`.
local function resolveDescription(line)
    local d = line.description
    if type(d) ~= "function" then
        return d
    end
    local ok, key = pcall(d)
    if not ok then
        Log.error(
            "HandlerStack.collectHelpEntries: description resolver for '"
                .. tostring(line.keyLabel)
                .. "' failed: "
                .. tostring(key)
        )
        return nil
    end
    return key
end

-- Walk the stack top-to-bottom (mirroring InputRouter's dispatch walk),
-- collecting each reachable handler's help lines from its bindings, in
-- bindings order. Stops after the first capturesAllInput handler
-- (inclusive). A line whose chords are all bound higher up is dropped, since
-- none of its keys reach it. Deduplicates by the keyLabel string -- the
-- topmost handler wins, so a lower handler's different meaning for the same
-- label is dropped; bindings sharing one line collapse to one row.
-- A helpSlot row splices the named reachable handler's lines in at that
-- point instead. Returns {keyLabel, description} rows with descriptions
-- resolved to TXT_KEYs.
-- Convention: keyLabels must be canonically merged ("Up/Down" not "Up"),
-- otherwise dedupe can't collapse equivalent entries from stacked handlers.
function HandlerStack.collectHelpEntries()
    local reachable = {}
    for i = #_shared.stack, 1, -1 do
        local h = _shared.stack[i]
        reachable[#reachable + 1] = h
        if h.capturesAllInput then
            break
        end
    end
    -- Handlers some reachable handler slots into its own list. The first
    -- (topmost) reachable handler with a slotted name is the one spliced.
    local slotNames = {}
    for _, h in ipairs(reachable) do
        if type(h.bindings) == "table" then
            for _, b in ipairs(h.bindings) do
                if b.helpSlot ~= nil then
                    slotNames[b.helpSlot] = true
                end
            end
        end
    end
    local slotted = {}
    for _, h in ipairs(reachable) do
        if slotNames[h.name] and slotted[h.name] == nil then
            slotted[h.name] = h
        end
    end

    -- Which lines can still fire. Walked in dispatch order (top down), so
    -- a chord a handler above binds, or an earlier binding in the same
    -- handler, claims it first. A line stays live while any chord it covers
    -- is unclaimed; a line with no chord (a plain help-only row) stays live.
    local claimed = {}
    local lineStates = {}
    for _, h in ipairs(reachable) do
        local states = {}
        local mine = {}
        if type(h.bindings) == "table" then
            for _, b in ipairs(h.bindings) do
                local key = b.key or b.helpKey
                if key ~= nil then
                    local chord = tostring(key) .. "/" .. tostring(b.mods or b.helpMods or 0)
                    if b.help then
                        local st = states[b.help] or {}
                        if not claimed[chord] and not mine[chord] then
                            st.live = true
                        end
                        states[b.help] = st
                    end
                    mine[chord] = true
                elseif b.help then
                    local st = states[b.help] or {}
                    st.live = true
                    states[b.help] = st
                end
            end
        end
        for chord in pairs(mine) do
            claimed[chord] = true
        end
        lineStates[h] = states
    end
    local top = reachable[1]

    local seen = {}
    local out = {}
    local function take(line)
        local k = tostring(line.keyLabel)
        if seen[k] or not helpLineActive(line) then
            return
        end
        local description = resolveDescription(line)
        if description == nil then
            return
        end
        seen[k] = true
        out[#out + 1] = { keyLabel = line.keyLabel, description = description }
    end
    -- Slots expand one level: a slotted handler's own slots are ignored, so
    -- two handlers naming each other cannot recurse.
    local function takeHandler(h, expandSlots)
        if type(h.bindings) ~= "table" then
            return
        end
        for _, b in ipairs(h.bindings) do
            if b.helpSlot ~= nil then
                local target = slotted[b.helpSlot]
                if expandSlots and target ~= nil and target ~= h then
                    takeHandler(target, false)
                end
            elseif b.help and lineStates[h][b.help].live and (not b.typeAhead or h == top) then
                take(b.help)
            end
        end
    end
    for _, h in ipairs(reachable) do
        if slotted[h.name] ~= h then
            takeHandler(h, true)
        end
    end
    for _, e in ipairs(HandlerStack.commonHelpEntries) do
        take(e)
    end
    return out
end
