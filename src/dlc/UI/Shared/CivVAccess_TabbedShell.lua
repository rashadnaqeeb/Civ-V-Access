-- TabbedShell hosts an array of tab objects under one HandlerStack handler.
-- Tab/Shift+Tab cycling is owned by the shell; only the shell pushes onto
-- HandlerStack. Each tab is a normal handler-shaped object plus implements
-- onTabActivated(announce) and onTabDeactivated() for lifecycle speech. Tabs
-- can be backed by anything: BaseMenu (via TabbedShell.menuTab), BaseTable,
-- or a hand-rolled handler with its own cursor (e.g., the tech-tree DAG, when
-- F6 is retrofitted).
--
-- Tab object contract:
--   tabName        TXT_KEY string spoken on Tab/Shift+Tab cycle (announce=true).
--   bindings       array of {key, mods, fn, description}, composed into the
--                  shell's bindings on activation. Tab/Shift+Tab/Esc are
--                  filtered out -- the shell owns those chords.
--   helpEntries    array of {keyLabel, description}, composed after the
--                  shell's own help entries.
--   onTabActivated(announce)
--                  announce=false on first-open: the shell already
--                  interrupting displayName + queued tabName; the
--                  tab queues its opening content. announce=true on
--                  Tab cycle and on shell re-activation after a sub pop:
--                  the tab interrupts with its tabName then queues
--                  content.
--   onTabDeactivated()
--                  optional cleanup; called before each tab change and on
--                  shell hide.
--   handleSearchInput(self, vk, mods)
--                  optional; the shell's handleSearchInput delegates to the
--                  active tab so type-ahead routes to whatever is focused.
--   clearSearchIfActive(self) -> bool
--                  optional; consulted by install's Esc handler before
--                  onEscape / priorInput. Return true after clearing a live
--                  type-ahead buffer so Esc clears the buffer in place rather
--                  than closing the screen. menuTab and BaseTable both
--                  implement this; tabs without a search buffer (TechTree
--                  DAG) can omit it.
--
-- BaseMenu compatibility: TabbedShell.menuTab wraps BaseMenu.create with
-- silentDisplayName=true (shell speaks tabName instead) and toggles the
-- BaseMenu instance's _chainSpeech flag during onTabActivated so its
-- re-activation speech queues rather than interrupting.
--
-- Spec for TabbedShell.create:
--   name              (string, required) HandlerStack identity.
--   displayName       (string, required) screen header spoken on first open.
--   preamble          (string | fn() -> string, optional) spoken between
--                     displayName and tabName on first open and on F1
--                     re-read. Function form is re-evaluated each call so
--                     dynamic values (per-turn state) stay live.
--   tabs              (array, required) tab objects implementing the contract
--                     above. Must have at least one entry.
--   initialTabIndex   (number, optional, 1-based, default 1) first-open
--                     landing tab.
--   capturesAllInput  (bool, default true) modal barrier for InputRouter.
--   onEscape          (fn(self) -> bool, optional) consulted by install's Esc
--                     handler before priorInput. Return true to consume.
--   onCycleEdge       (fn(direction) -> bool, optional) called when a Tab /
--                     Shift+Tab cycle would wrap (advancing past the last tab
--                     or before the first). direction is +1 / -1. Return true
--                     to suppress the wrap (e.g. when the hook fires a
--                     cross-Context tab switch and the shell will be popped
--                     by a subsequent ShowHide). Default: wrap as today.
--
-- TabbedShell.install wraps a Context's existing ShowHide / Input handlers
-- the same way BaseMenu.install does: pushes the shell on show, pops on
-- hide, dispatches via InputRouter, falls through to priorInput on
-- unbound Esc.

TabbedShell = {}

local MOD_SHIFT = 1

-- Strip Tab / Shift+Tab / Esc from a tab handler's bindings so the shell's
-- own bindings (which compose in front) win those chords. Keep every other
-- tab-bound chord intact.
local function filterTabBindings(bindings)
    if type(bindings) ~= "table" then
        return {}
    end
    local out = {}
    for _, b in ipairs(bindings) do
        local mods = b.mods or 0
        local strip = false
        if b.key == Keys.VK_TAB and (mods == 0 or mods == MOD_SHIFT) then
            strip = true
        elseif b.key == Keys.VK_ESCAPE and mods == 0 then
            strip = true
        end
        if not strip then
            out[#out + 1] = b
        end
    end
    return out
end

-- Validate a tab object passed in spec.tabs. Each tab is a free-form table
-- so we only require what the shell actually consumes; missing-but-optional
-- fields (helpEntries, onTabDeactivated, handleSearchInput) are tolerated.
local function checkTab(tab, i)
    Log.check(type(tab) == "table", "tabs[" .. i .. "] must be a table")
    Log.check(type(tab.tabName) == "string" and tab.tabName ~= "", "tabs[" .. i .. "].tabName required")
    Log.check(type(tab.onTabActivated) == "function", "tabs[" .. i .. "].onTabActivated required")
    Log.check(
        tab.bindings == nil or type(tab.bindings) == "table",
        "tabs[" .. i .. "].bindings must be a table if provided"
    )
    Log.check(
        tab.helpEntries == nil or type(tab.helpEntries) == "table",
        "tabs[" .. i .. "].helpEntries must be a table if provided"
    )
    Log.check(
        tab.onTabDeactivated == nil or type(tab.onTabDeactivated) == "function",
        "tabs[" .. i .. "].onTabDeactivated must be a function if provided"
    )
    Log.check(
        tab.handleSearchInput == nil or type(tab.handleSearchInput) == "function",
        "tabs[" .. i .. "].handleSearchInput must be a function if provided"
    )
end

-- Compose shell-level bindings + active tab's bindings (with Tab/Esc
-- stripped). Shell entries come first so a chord defined at both levels
-- resolves to the shell's binding (relevant for Tab/Shift+Tab/F1, which
-- the shell always owns even if a tab erroneously declared them).
local function composeBindings(self)
    local out = {}
    for _, b in ipairs(self._shellBindings) do
        out[#out + 1] = b
    end
    local tab = self._tabs[self._activeIdx]
    for _, b in ipairs(filterTabBindings(tab.bindings or {})) do
        out[#out + 1] = b
    end
    return out
end

-- Shell-level help + active tab's help. ? help dedupes by keyLabel string,
-- so duplicate "Esc" entries from a tab's authored list won't double up.
local function composeHelpEntries(self)
    local out = {}
    for _, e in ipairs(self._shellHelpEntries) do
        out[#out + 1] = e
    end
    local tab = self._tabs[self._activeIdx]
    if type(tab.helpEntries) == "table" then
        for _, e in ipairs(tab.helpEntries) do
            out[#out + 1] = e
        end
    end
    return out
end

local function rebuildExposed(self)
    self.bindings = composeBindings(self)
    self.helpEntries = composeHelpEntries(self)
end

-- Resolve the spoken tab name. tabName is a TXT_KEY; the shell unconditionally
-- runs it through Text.key so call sites can treat it like any other authored
-- string. Tabs may set tabNameVerboseSuffixKey (a TXT_KEY) to have a kind
-- word like "table" appended under the Verbosity setting -- BaseTable uses
-- this so cycle and first-open both speak "<tabName>, table" when verbose.
local function resolveTabName(tab)
    return Verbosity.appendSuffix(Text.key(tab.tabName), tab.tabNameVerboseSuffixKey)
end

-- Resolve the optional shell preamble. String preambles return as-is;
-- function preambles are pcalled fresh each call so per-turn state is
-- live (mirrors BaseMenu.preamble). Errors log through the mod log
-- wrapper and degrade to nil rather than blocking the open path.
local function resolvePreamble(self)
    local p = self.preamble
    if p == nil then
        return nil
    end
    if type(p) == "function" then
        local ok, result = pcall(p)
        if not ok then
            Log.error("TabbedShell '" .. tostring(self.name) .. "' preamble fn failed: " .. tostring(result))
            return nil
        end
        return result
    end
    return p
end

local function deactivateTab(tab)
    if type(tab.onTabDeactivated) == "function" then
        Log.tryCall("TabbedShell deactivate '" .. tostring(tab.tabName) .. "'", tab.onTabDeactivated, tab)
    end
end

local function activateTab(tab, announce)
    Log.tryCall("TabbedShell activate '" .. tostring(tab.tabName) .. "'", tab.onTabActivated, tab, announce)
end

-- Switch to a new tab index (forward or backward through the array, with
-- wrap). Same-index calls are no-ops because cycling onto the active tab
-- is meaningless and would re-fire onActivate spuriously.
--
-- If spec.onCycleEdge is set and the cycle would wrap, the hook is called
-- and (when it returns true) wrap is suppressed -- used by the F4 shell to
-- fire a cross-Context switch (showDeals) instead of looping back to the
-- first tab. The shell will be popped by the subsequent ShowHide so we
-- don't deactivate or update _activeIdx here; resetTabsForNextOpen during
-- the hide path handles the next-open state.
local function cycleTab(self, direction)
    local n = #self._tabs
    local newIdx = self._activeIdx + direction
    local wraps = newIdx < 1 or newIdx > n
    if wraps and type(self._onCycleEdge) == "function" then
        local ok, consumed =
            Log.tryCall("TabbedShell '" .. tostring(self.name) .. "' onCycleEdge", self._onCycleEdge, direction)
        if ok and consumed then
            return
        end
    end
    if n <= 1 then
        return
    end
    if newIdx < 1 then
        newIdx = n
    end
    if newIdx > n then
        newIdx = 1
    end
    if newIdx == self._activeIdx then
        return
    end
    deactivateTab(self._tabs[self._activeIdx])
    self._activeIdx = newIdx
    rebuildExposed(self)
    activateTab(self._tabs[self._activeIdx], true)
end

-- F1 re-reads displayName then the shell preamble (if any) then the
-- active tab's name. The tab itself doesn't expose a re-read hook, so we
-- don't dive deeper -- if the tab has its own header (BaseMenu's preamble,
-- BaseTable's column header), F1 inside the tab could chain through
-- onTabActivated(true), but we start with the simpler
-- "screen-name + preamble + tab-name" since that's the minimum users
-- need to re-orient.
local function readShellHeader(self)
    SpeechPipeline.speak(self.displayName)
    local preambleText = resolvePreamble(self)
    if preambleText ~= nil and preambleText ~= "" then
        SpeechPipeline.speak(preambleText, SpeechPipeline.MORE)
    end
    local tab = self._tabs[self._activeIdx]
    if tab ~= nil then
        SpeechPipeline.speak(resolveTabName(tab), SpeechPipeline.MORE)
    end
end

local function buildShellBindings(self)
    return {
        {
            key = Keys.VK_TAB,
            mods = 0,
            description = "Next tab",
            fn = function()
                cycleTab(self, 1)
            end,
        },
        {
            key = Keys.VK_TAB,
            mods = MOD_SHIFT,
            description = "Previous tab",
            fn = function()
                cycleTab(self, -1)
            end,
        },
        {
            key = Keys.VK_F1,
            mods = 0,
            description = "Read shell header",
            fn = function()
                readShellHeader(self)
            end,
        },
    }
end

-- Reuses the BaseMenu help-entry templates so the ? overlay reads
-- consistently with every other tabbed screen in the mod.
local function buildShellHelpEntries()
    return {
        { keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_TAB", description = "TXT_KEY_CIVVACCESS_HELP_DESC_NEXT_TAB" },
        { keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_TAB", description = "TXT_KEY_CIVVACCESS_HELP_DESC_PREV_TAB" },
        { keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_F1", description = "TXT_KEY_CIVVACCESS_HELP_DESC_READ_HEADER" },
    }
end

function TabbedShell.create(spec)
    Log.check(type(spec) == "table", "TabbedShell.create requires a spec table")
    Log.check(type(spec.name) == "string" and spec.name ~= "", "spec.name required")
    Log.check(type(spec.displayName) == "string" and spec.displayName ~= "", "spec.displayName required")
    Log.check(type(spec.tabs) == "table" and #spec.tabs >= 1, "spec.tabs must be a non-empty array")
    for i, tab in ipairs(spec.tabs) do
        checkTab(tab, i)
    end
    Log.check(
        spec.initialTabIndex == nil
            or (
                type(spec.initialTabIndex) == "number"
                and spec.initialTabIndex >= 1
                and spec.initialTabIndex <= #spec.tabs
            ),
        "spec.initialTabIndex must be a positive number within tabs range if provided"
    )
    Log.check(spec.onEscape == nil or type(spec.onEscape) == "function", "spec.onEscape must be a function if provided")
    Log.check(
        spec.onCycleEdge == nil or type(spec.onCycleEdge) == "function",
        "spec.onCycleEdge must be a function if provided"
    )
    Log.check(
        spec.preamble == nil
            or (type(spec.preamble) == "string" and spec.preamble ~= "")
            or type(spec.preamble) == "function",
        "spec.preamble must be a non-empty string or a function if provided"
    )

    local self = {
        name = spec.name,
        displayName = spec.displayName,
        preamble = spec.preamble,
        capturesAllInput = spec.capturesAllInput ~= false,
        _tabs = spec.tabs,
        _activeIdx = spec.initialTabIndex or 1,
        _onEscape = spec.onEscape,
        _onCycleEdge = spec.onCycleEdge,
        _initialized = false,
    }

    self._shellBindings = buildShellBindings(self)
    self._shellHelpEntries = buildShellHelpEntries()
    rebuildExposed(self)

    function self.onActivate()
        if not self._initialized then
            self._initialized = true
            SpeechPipeline.speak(self.displayName, SpeechPipeline.SCREEN)
            -- Optional preamble between displayName and tabName. Resolved
            -- fresh each open so a function preamble reads live state
            -- (per-turn supply, gold, etc.).
            local preambleText = resolvePreamble(self)
            if preambleText ~= nil and preambleText ~= "" then
                SpeechPipeline.speak(preambleText, SpeechPipeline.MORE)
            end
            -- Queue the active tab's name after the screen header so the
            -- user knows where they landed. Tab content then queues
            -- after; announce=false suppresses an interrupt on the tab's
            -- own tabName speech that would clobber the chain.
            SpeechPipeline.speak(resolveTabName(self._tabs[self._activeIdx]), SpeechPipeline.MORE)
            activateTab(self._tabs[self._activeIdx], false)
            return
        end
        -- Re-activation (sub pop). Re-announce active tab so user hears
        -- where they landed back on. announce=true so the tab speaks its
        -- tabName interrupt + content queued.
        activateTab(self._tabs[self._activeIdx], true)
    end

    function self.onDeactivate()
        deactivateTab(self._tabs[self._activeIdx])
    end

    -- Type-ahead pass-through. InputRouter calls top.handleSearchInput
    -- before the binding walk; the shell delegates to whichever tab is
    -- active so BaseMenu / BaseTable type-ahead routes correctly.
    function self.handleSearchInput(_me, vk, mods)
        local tab = self._tabs[self._activeIdx]
        if type(tab.handleSearchInput) ~= "function" then
            return false
        end
        local ok, consumed = Log.tryCall(
            "TabbedShell handleSearchInput in '" .. tostring(tab.tabName) .. "'",
            tab.handleSearchInput,
            tab,
            vk,
            mods
        )
        return ok and consumed == true
    end

    -- Programmatic tab jump. Used by F2 wrapper to land on a non-default
    -- initial tab when popup data hints which tab to open. Same-index
    -- calls are coalesced (cycleTab no-ops on same idx).
    function self.switchToTab(idx)
        if type(idx) ~= "number" or idx < 1 or idx > #self._tabs then
            return
        end
        if idx == self._activeIdx then
            return
        end
        deactivateTab(self._tabs[self._activeIdx])
        self._activeIdx = idx
        rebuildExposed(self)
        activateTab(self._tabs[self._activeIdx], true)
    end

    function self.activeTabIndex()
        return self._activeIdx
    end

    function self.activeTab()
        return self._tabs[self._activeIdx]
    end

    -- Recompose self.bindings / self.helpEntries from the active tab. Call
    -- after mutating tab.helpEntries (or tab.bindings) so the live shell
    -- handler picks up the change without a tab cycle. Help.lua reads
    -- handler.helpEntries at ? press time, so a refresh here propagates.
    function self.rebuildExposed()
        rebuildExposed(self)
    end

    return self
end

-- Build a tab object backed by a BaseMenu list. Sets silentDisplayName so
-- BaseMenu doesn't speak its own header (the shell speaks tabName instead),
-- and toggles the BaseMenu's _chainSpeech flag during onTabActivated so
-- re-activation content queues after the shell's tabName interrupt
-- rather than clobbering it.
--
-- Args:
--   tabName   (TXT_KEY) spoken on tab cycle.
--   menuSpec  same shape as BaseMenu.create's spec, minus name (we generate
--             one). silentDisplayName is forced to true. displayName must
--             still be present (BaseMenu requires it) but is unspoken.
function TabbedShell.menuTab(args)
    Log.check(type(args) == "table", "TabbedShell.menuTab requires args")
    Log.check(type(args.tabName) == "string" and args.tabName ~= "", "args.tabName required")
    Log.check(type(args.menuSpec) == "table", "args.menuSpec required")

    local menuSpec = {}
    for k, v in pairs(args.menuSpec) do
        menuSpec[k] = v
    end
    menuSpec.silentDisplayName = true
    -- BaseMenu requires displayName for its own validation (and F1 readHeader);
    -- default to the tabName so a F1 inside the BaseMenu re-reads the tab name.
    if menuSpec.displayName == nil or menuSpec.displayName == "" then
        menuSpec.displayName = Text.key(args.tabName)
    end
    menuSpec.name = menuSpec.name or ("TabbedShell.menuTab." .. Text.key(args.tabName))

    local menu = BaseMenu.create(menuSpec)

    local tab = {
        tabName = args.tabName,
        bindings = menu.bindings,
        helpEntries = menu.helpEntries,
        _menu = menu,
    }

    function tab.onTabActivated(self, announce)
        if announce then
            SpeechPipeline.speak(resolveTabName(self))
        end
        -- _chainSpeech makes BaseMenu's re-activation queue (MORE). First-
        -- open already queues content (silentDisplayName masks
        -- the only interrupting line in that branch), so the flag is harmless
        -- there.
        self._menu._chainSpeech = true
        Log.tryCall("TabbedShell.menuTab '" .. tostring(self.tabName) .. "' onActivate", self._menu.onActivate)
        self._menu._chainSpeech = nil
    end

    function tab.onTabDeactivated(self)
        if type(self._menu.onDeactivate) == "function" then
            Log.tryCall("TabbedShell.menuTab '" .. tostring(self.tabName) .. "' onDeactivate", self._menu.onDeactivate)
        end
    end

    -- BaseMenu's handleSearchInput hook is exposed as `handler.handleSearchInput`.
    -- Forward so type-ahead in the BaseMenu list works while it's the active
    -- tab. menu's expected signature is (self, vk, mods); we pass menu as self.
    function tab.handleSearchInput(_self, vk, mods)
        if type(menu.handleSearchInput) == "function" then
            return menu.handleSearchInput(menu, vk, mods)
        end
        return false
    end

    -- Esc-to-clear hook the shell consults before falling through to onEscape /
    -- priorInput. Returns true when there was an active type-ahead buffer to
    -- clear (and announces "search cleared"); false lets the shell continue.
    function tab.clearSearchIfActive()
        local search = menu._search
        if search == nil then
            return false
        end
        if search:isSearchActive() or search:hasBuffer() then
            search:clear()
            SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_SEARCH_CLEARED"))
            return true
        end
        return false
    end

    -- Reset the inner BaseMenu's first-open state. Called by the shell's
    -- install hide handler so the next open is a fresh first-open across
    -- all tabs. _initialized is the BaseMenu flag that gates first-open
    -- vs re-activation in BaseMenu.onActivate.
    function tab.resetForNextOpen(self)
        self._menu._initialized = false
    end

    -- Expose the inner menu for callers that need to push items, set the
    -- cursor, or refresh dynamic preambles between tab cycles.
    function tab.menu()
        return menu
    end

    return tab
end

-- Wrap a Context's existing ShowHide / Input handlers around a TabbedShell.
-- Mirrors BaseMenu.install: push on show, pop on hide, dispatch input via
-- InputRouter, fall through to priorInput on unbound Esc.
--
-- Spec fields specific to install (the rest are documented in TabbedShell.create):
--   priorShowHide,    chained beneath our wrapper so the engine's wiring
--   priorInput        keeps working underneath.
--   shouldActivate    fn() -> bool; if false on a non-hide ShowHide, skip
--                     the push without blocking the prior ShowHide.
--   onShow            fn(handler); runs after priorShowHide and before the
--                     push so callers can stage tab state.
--   deferActivate     when true, push fires next tick through TickPump so a
--                     same-frame hide can cancel before speech.
--   tickOwner         default true; install wires ContextPtr SetUpdate to
--                     TickPump for runOnce callbacks.
--   suppressReactivateOnHide
--                     fn() -> bool. When the panel hides and this returns
--                     true, removeByName passes reactivate=false so the
--                     handler beneath us does not re-announce. Used by
--                     cross-Context tab switches (F4 Relations to Deals)
--                     to keep Scanner from saying "map mode" in the gap
--                     between this panel hiding and the sibling pushing.
function TabbedShell.install(ContextPtr, spec)
    local handler = TabbedShell.create(spec)
    local priorShowHide = spec.priorShowHide
    local priorInput = spec.priorInput
    local deferActivate = spec.deferActivate == true
    local shouldActivate = spec.shouldActivate
    local onShow = spec.onShow
    local tickOwner = spec.tickOwner ~= false
    local onEscape = spec.onEscape
    local suppressReactivateOnHide = spec.suppressReactivateOnHide
    local pendingPush = false

    if tickOwner then
        TickPump.install(ContextPtr)
    end

    -- Esc-handling flow shared by the explicit InputHandler branch (top ==
    -- handler) and the dispatch-reachable binding below: try the active
    -- tab's type-ahead buffer first, then spec.onEscape, then priorInput
    -- which fires the screen's engine-defined OnClose.
    local function handleEscape(msg, wp, lp)
        local activeTab = handler._tabs[handler._activeIdx]
        if activeTab ~= nil and type(activeTab.clearSearchIfActive) == "function" then
            local ok, consumed = Log.tryCall(
                "TabbedShell '" .. handler.name .. "' clearSearchIfActive in '" .. tostring(activeTab.tabName) .. "'",
                activeTab.clearSearchIfActive,
                activeTab
            )
            if ok and consumed then
                return true
            end
        end
        if onEscape ~= nil then
            local ok, consumed = Log.tryCall("TabbedShell '" .. handler.name .. "' onEscape", onEscape, handler)
            if ok and consumed then
                return true
            end
        end
        if priorInput then
            return priorInput(msg or 256, wp or Keys.VK_ESCAPE, lp or 0)
        end
        return false
    end

    -- Esc binding so InputRouter.dispatch can close the screen when our
    -- handler is at the top of HandlerStack but a different Context owns
    -- input routing -- the screen's own InputHandler never fires, and
    -- without an Esc match on our bindings the capturesAllInput barrier
    -- swallows the key. Mirrors the per-popup fix in
    -- CivVAccess_ChooseProductionPopupAccess.lua, lifted into the framework
    -- so every TabbedShell screen (Culture Overview, Trade Route Overview,
    -- F2-F8 advisors) is immune. filterTabBindings strips Esc from tab
    -- bindings already, so this never collides with a tab-authored binding.
    table.insert(handler._shellBindings, {
        key = Keys.VK_ESCAPE,
        mods = 0,
        description = "Close",
        fn = handleEscape,
    })
    rebuildExposed(handler)

    -- Sub-handlers above the shell when a Ctrl+I pedia trip hid it; see
    -- BaseMenu.install's transitSubs.
    local transitSubs = nil

    local function pushHandler()
        local subs = transitSubs
        transitSubs = nil
        if subs ~= nil and #subs > 0 then
            HandlerStack.pushBeneath(handler, subs)
        else
            HandlerStack.push(handler)
        end
    end

    local function runDeferredPush()
        if not pendingPush then
            return
        end
        pendingPush = false
        if ContextPtr:IsHidden() then
            return
        end
        pushHandler()
    end

    local function resetTabsForNextOpen()
        for _, tab in ipairs(handler._tabs) do
            if type(tab.resetForNextOpen) == "function" then
                Log.tryCall(
                    "TabbedShell '" .. handler.name .. "' resetForNextOpen on '" .. tostring(tab.tabName) .. "'",
                    tab.resetForNextOpen,
                    tab
                )
            end
        end
        handler._initialized = false
        handler._activeIdx = spec.initialTabIndex or 1
        rebuildExposed(handler)
    end

    ContextPtr:SetShowHideHandler(function(bIsHide, bIsInit)
        if priorShowHide then
            Log.tryCall("TabbedShell '" .. handler.name .. "' priorShowHide", priorShowHide, bIsHide, bIsInit)
        end
        if bIsInit then
            return
        end
        local reactivate = bIsHide
        if bIsHide and suppressReactivateOnHide ~= nil then
            local ok, suppress =
                Log.tryCall("TabbedShell '" .. handler.name .. "' suppressReactivateOnHide", suppressReactivateOnHide)
            if ok and suppress then
                reactivate = false
            end
        end
        if bIsHide then
            transitSubs = civvaccess_shared.pediaTransitArmed and HandlerStack.above(handler.name) or nil
        end
        HandlerStack.removeByName(handler.name, reactivate)
        if bIsHide then
            -- See CivVAccess_BaseMenuInstall.lua for the pediaTransitArmed
            -- rationale: in-flight Ctrl+I -> pedia means we are about to be
            -- displaced rather than closed. Skip resetTabsForNextOpen so
            -- _activeIdx and each tab's cursor survive the round-trip; the
            -- next show takes onActivate's re-activation branch.
            if not civvaccess_shared.pediaTransitArmed then
                resetTabsForNextOpen()
            end
            pendingPush = false
            return
        end
        if shouldActivate ~= nil then
            local ok, should = Log.tryCall("TabbedShell '" .. handler.name .. "' shouldActivate", shouldActivate)
            if not ok or not should then
                return
            end
        end
        if onShow ~= nil then
            Log.tryCall("TabbedShell '" .. handler.name .. "' onShow", onShow, handler)
        end
        if deferActivate then
            pendingPush = true
            if not tickOwner then
                TickPump.install(ContextPtr)
            end
            TickPump.runOnce(runDeferredPush)
        else
            pushHandler()
        end
    end)

    ContextPtr:SetInputHandler(function(msg, wp, lp)
        local top = HandlerStack.active()
        -- Esc on the screen itself bypasses InputRouter.dispatch, so mark
        -- the key-down here; whatever its handling speaks answers the key.
        if msg == 256 or msg == 260 then
            SpeechPipeline.keyPressed(wp, lp)
        end
        if (msg == 256 or msg == 260) and wp == Keys.VK_ESCAPE then
            if top == handler then
                -- Esc on the shell itself: route through the shared
                -- handleEscape so the type-ahead-buffer-first / onEscape /
                -- priorInput flow stays identical between this branch and
                -- the _shellBindings binding consulted by dispatch.
                return handleEscape(msg, wp, lp)
            end
            local mods = InputRouter.currentModifierMask()
            if InputRouter.dispatch(wp, mods, msg, lp) then
                return true
            end
            if priorInput then
                return priorInput(msg, wp, lp)
            end
            return false
        end
        local mods = InputRouter.currentModifierMask()
        if InputRouter.dispatch(wp, mods, msg, lp) then
            return true
        end
        if priorInput then
            return priorInput(msg, wp, lp)
        end
        return false
    end)

    return handler
end

return TabbedShell
