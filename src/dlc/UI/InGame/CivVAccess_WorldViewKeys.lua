-- WorldView-Context input hook. Runs in WorldView.lua's sandbox (appended
-- at the bottom of our WorldView.lua override). The base WorldView
-- registers its own InputHandler via ContextPtr:SetInputHandler; we
-- re-register a wrapper that dispatches through our HandlerStack first
-- and, on a miss, falls through to the base handler so camera pan /
-- zoom / strategic-view toggle continue to work for sighted testers.
--
-- Why here in addition to InGame: WorldView is a child LuaContext under
-- InGame and sits earlier in the input dispatch chain. Its
-- DefaultMessageHandler returns true for VK_PRIOR / VK_NEXT (plus arrows
-- and OEM_PLUS/MINUS), so without this hook the scanner's PageUp/PageDown
-- cycle bindings with any modifier layer are swallowed before InGame's
-- InputHandler ever runs. Cursor keys (Q/A/D/Z/C) are not bound in
-- WorldView and bubble to InGame today -- those still work fine; this
-- hook is specifically for the keys WorldView would otherwise eat.
--
-- On dispatch hit, we return true and InGame never runs, so bindings
-- fire exactly once. On miss, we return false and InGame's own
-- InputRouter wrapper walks the same stack a second time; that is a
-- deterministic no-op (same bindings, same event) and costs one extra
-- small-loop pass per unbound keypress.
--
-- Dependencies are re-included in this sandbox because Civ V Contexts
-- are fenv-sandboxed (per-Context globals); HandlerStack state is still
-- shared via civvaccess_shared.stack, so both Contexts read and write
-- the same LIFO of handlers.

include("CivVAccess_Polyfill")
include("CivVAccess_Log")
include("CivVAccess_HandlerStack")
include("CivVAccess_InputRouter")
include("CivVAccess_TickPump")

local WM_KEYDOWN = 256
local WM_SYSKEYDOWN = 260
local WM_KEYUP = 257
local WM_SYSKEYUP = 261
local basePriorInput = InputHandler

-- Suppress the key-up of any key whose key-down we consumed. WorldView sits
-- earlier in the dispatch chain and wins the race for stack-bound keys, so
-- it must catch their key-ups too -- otherwise the up stroke bubbles to
-- InGame and on to the engine's key-up view toggles (grid, strategic view).
-- See InputRouter's pendingKeyUpSuppress note.
ContextPtr:SetInputHandler(function(msg, wp, lp)
    if msg == WM_KEYDOWN or msg == WM_SYSKEYDOWN then
        local mods = InputRouter.currentModifierMask()
        if InputRouter.dispatch(wp, mods, msg, lp) then
            InputRouter.holdKeyUp(wp)
            return true
        end
        InputRouter.takeKeyUp(wp)
    elseif msg == WM_KEYUP or msg == WM_SYSKEYUP then
        if InputRouter.takeKeyUp(wp) then
            return true
        end
    end
    return basePriorInput(msg, wp, lp)
end)

-- WorldView is always visible during gameplay, so its SetUpdate fires
-- reliably. Boot.lua (included from WorldView.lua above) also calls
-- TickPump.install on this same ContextPtr. SetUpdate is replace-
-- semantics, so the second call is effectively a no-op; leaving this
-- call in place keeps WorldViewKeys' TickPump dependency explicit
-- rather than relying on Boot's ordering above it.
TickPump.install(ContextPtr)

-- Vox Populi's massed air strike (Shift + right-click with an aircraft)
-- sequences its strikes from this Context's update: the body arms
-- SetUpdate(MassedStrikeUpdate) and ends the run with ClearUpdate. The first
-- unhooks TickPump for the length of the strike and the second leaves it
-- unhooked for the rest of the session, which stops every deferred
-- announcement with nothing in the log. The body passes MassedStrikeUpdate by
-- global name at arming time, so wrapping the global keeps the pump turning
-- while a strike runs and re-arms it once the strike clears its own update
-- (g_MassedStrike goes nil on every exit path). Absent on the other engines'
-- WorldView bodies. The Tab menu's massed strike (AirGroupActions) hands
-- this same global to SetUpdate, so its runs are covered too, and each step
-- lets it announce the end of a run it launched.
local baseMassedStrikeUpdate = MassedStrikeUpdate
if type(baseMassedStrikeUpdate) == "function" then
    MassedStrikeUpdate = function(fDTime)
        baseMassedStrikeUpdate(fDTime)
        if g_MassedStrike == nil then
            TickPump.install(ContextPtr)
        end
        Log.tryCall("AirGroupActions.onStrikeStep", AirGroupActions.onStrikeStep)
        TickPump.tick()
    end
end

Log.info("CivVAccess_WorldViewKeys: installed InputHandler over base WorldView")
