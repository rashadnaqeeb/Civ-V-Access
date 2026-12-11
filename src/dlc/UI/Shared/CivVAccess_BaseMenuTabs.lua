-- Tab subsystem for BaseMenu. Owns tab-spec validation, the per-tab show /
-- onActivate / nameFn dispatch, and the switch / cycle orchestration that
-- resets the level cursor and announces the new tab's first item.
--
-- BaseMenuCore loads this file and calls into it; tab-aware reads of
-- self.tabs / self._tabIndex (e.g., topLevelItems) stay in Core because they
-- are one-line conditionals on the data layout, not behavior.
--
-- Navigation helpers Core owns (currentItems, currentIndex, nextValidIndex,
-- resetSearch) are passed in as a `nav` table on every entry point that
-- needs them. They cannot be required as locals because they are module-
-- scoped to Core.

BaseMenuTabs = {}

-- Validate spec.tabs and return the array to assign to self.tabs. Caller
-- (BaseMenu.create) sets self._tabIndex = 1 separately so the rest of
-- create()'s state init reads in one place.
function BaseMenuTabs.normalize(specTabs)
    Log.check(type(specTabs) == "table" and #specTabs > 0, "spec.tabs must be a non-empty array")
    local tabs = {}
    for i, tab in ipairs(specTabs) do
        Log.check(type(tab.name) == "string", "tab " .. i .. ".name (TXT_KEY) required")
        Log.check(type(tab.items) == "table", "tab " .. i .. ".items required")
        Log.check(
            tab.onActivate == nil or type(tab.onActivate) == "function",
            "tab " .. i .. ".onActivate must be a function if provided"
        )
        Log.check(
            tab.autoDrillToLevel == nil or (type(tab.autoDrillToLevel) == "number" and tab.autoDrillToLevel >= 1),
            "tab " .. i .. ".autoDrillToLevel must be a positive number"
        )
        Log.check(
            tab.nameFn == nil or type(tab.nameFn) == "function",
            "tab " .. i .. ".nameFn must be a function if provided"
        )
        Log.check(
            tab.onCtrlUp == nil or type(tab.onCtrlUp) == "function",
            "tab " .. i .. ".onCtrlUp must be a function if provided"
        )
        Log.check(
            tab.onCtrlDown == nil or type(tab.onCtrlDown) == "function",
            "tab " .. i .. ".onCtrlDown must be a function if provided"
        )
        Log.check(
            tab.onAltLeft == nil or type(tab.onAltLeft) == "function",
            "tab " .. i .. ".onAltLeft must be a function if provided"
        )
        Log.check(
            tab.onAltRight == nil or type(tab.onAltRight) == "function",
            "tab " .. i .. ".onAltRight must be a function if provided"
        )
        Log.check(
            tab.buildSearchable == nil or type(tab.buildSearchable) == "function",
            "tab " .. i .. ".buildSearchable must be a function if provided"
        )
        tabs[i] = {
            name = tab.name,
            showPanel = tab.showPanel,
            onActivate = tab.onActivate,
            autoDrillToLevel = tab.autoDrillToLevel,
            nameFn = tab.nameFn,
            onCtrlUp = tab.onCtrlUp,
            onCtrlDown = tab.onCtrlDown,
            onAltLeft = tab.onAltLeft,
            onAltRight = tab.onAltRight,
            buildSearchable = tab.buildSearchable,
            _items = tab.items,
        }
    end
    return tabs
end

-- Per-tab hook dispatch. PickerReader's reader tab overrides Ctrl+Up/Down to
-- mean "prev/next article" (vs. the default "prev/next sibling group"), and
-- Civilopedia's reader tab adds Alt+Left/Right for history back/forward (the
-- Alt chord has no BaseMenu default; unhooked tabs leave it a silent no-op).
-- Returns nil on tabless menus and on tabs without the named hook.
function BaseMenuTabs.hook(self, name)
    if self.tabs == nil then
        return nil
    end
    local tab = self.tabs[self._tabIndex]
    if tab == nil then
        return nil
    end
    local fn = tab[name]
    if type(fn) == "function" then
        return fn
    end
    return nil
end

-- Resolve the spoken name for a tab: nameFn override, or Text.key(tab.name).
-- nameFn returning empty / nil is meaningful: caller speaks nothing for the
-- tab name (no fallback to tab.name). pcall failure logs and returns nil.
local function resolveNameText(self, tab)
    if type(tab.nameFn) == "function" then
        local ok, result = Log.tryCall(
            "BaseMenu '" .. self.name .. "' nameFn for tab '" .. tostring(tab.name) .. "'",
            tab.nameFn,
            self
        )
        if not ok then
            return nil
        end
        return result
    end
    return Text.key(tab.name)
end

-- Walk the first navigable group at each level until reaching targetLevel,
-- or until the next item isn't a group / has no navigable children. Silent
-- on boundary: caller is responsible for the speech that follows. Used by
-- switch() to honor a tab spec's autoDrillToLevel, letting a PickerReader
-- reader-tab open already inside the first section rather than on the
-- section's header leaf.
local function autoDrillTo(self, targetLevel, nav)
    while self._level < targetLevel do
        local items = nav.currentItems(self)
        local cur = items[nav.currentIndex(self)]
        if cur == nil or cur.kind ~= "group" then
            return
        end
        local children = cur:children()
        local first = nav.nextValidIndex(children, 0, 1)
        if first == nil then
            return
        end
        self._level = self._level + 1
        self._indices[self._level] = first
    end
end

-- Core tab-activation path. `force` (used by switchToTab for programmatic
-- cross-tab jumps) bypasses the same-tab no-op so a PickerReader Entry
-- activation can re-enter the reader tab and re-announce even when it is
-- already the active tab. The Tab/Shift+Tab binding path sets force=false
-- so a wraparound onto the current tab is a no-op.
function BaseMenuTabs.switch(self, newTabIndex, force, nav)
    if self.tabs == nil then
        return
    end
    local n = #self.tabs
    if n == 0 then
        return
    end
    if newTabIndex < 1 then
        newTabIndex = n
    end
    if newTabIndex > n then
        newTabIndex = 1
    end
    if newTabIndex == self._tabIndex and not force then
        return
    end
    -- Snapshot the outgoing cursor so the destination tab's onActivate can
    -- restore an equivalent position (ChooseProductionPopup keeps the player
    -- on the same group / item across a Produce/Purchase toggle). Captured
    -- from the current tab before _tabIndex flips; lives only for the span of
    -- this switch and is cleared once the hook has consumed it. Carries the
    -- focused item object (so a content-identity match can run) plus the full
    -- index path (so an identity-less list can preserve position by index).
    local fromIndices = {}
    for i = 1, self._level do
        fromIndices[i] = self._indices[i]
    end
    self._tabSwitchFrom = {
        level = self._level,
        indices = fromIndices,
        item = nav.currentItems(self)[nav.currentIndex(self)],
    }
    self._tabIndex = newTabIndex
    local tab = self.tabs[newTabIndex]
    if type(tab.showPanel) == "function" then
        Log.tryCall("BaseMenu '" .. self.name .. "' showPanel for tab '" .. tostring(tab.name) .. "'", tab.showPanel)
    end
    -- Reset nesting on tab switch: the new tab's items are a fresh list.
    self._level = 1
    local items = nav.currentItems(self)
    local first = nav.nextValidIndex(items, 0, 1)
    self._indices = { first or 1 }
    nav.resetSearch(self)
    -- onActivate fires between the reset and the announcement so callers
    -- (PickerReader's picker tab after a cross-tab return; reader tab on
    -- fresh selection) can swap items, restore a saved cursor, or set
    -- _level/_indices directly; the final announcement below speaks the
    -- item the callback landed on. _tabSwitchFrom is live for this call.
    if type(tab.onActivate) == "function" then
        -- _settling keeps a setItems inside the hook from speaking a moved
        -- focus; the tab announcement below speaks the final landing.
        self._settling = true
        Log.tryCall(
            "BaseMenu '" .. self.name .. "' onActivate for tab '" .. tostring(tab.name) .. "'",
            tab.onActivate,
            self
        )
        self._settling = nil
    end
    self._tabSwitchFrom = nil
    if type(tab.autoDrillToLevel) == "number" then
        autoDrillTo(self, tab.autoDrillToLevel, nav)
    end
    local nameText = resolveNameText(self, tab)
    if nameText ~= nil and nameText ~= "" then
        SpeechPipeline.speakInterrupt(nameText)
    end
    local finalItems = nav.currentItems(self)
    local finalItem = finalItems[nav.currentIndex(self)]
    if finalItem ~= nil then
        if nameText ~= nil and nameText ~= "" then
            SpeechPipeline.speakQueued(finalItem:announce(self))
        else
            SpeechPipeline.speakInterrupt(finalItem:announce(self))
        end
        nav.playDrillableIfGroup(finalItem)
    end
end

function BaseMenuTabs.cycle(self, step, nav)
    if self.tabs == nil then
        return
    end
    BaseMenuTabs.switch(self, self._tabIndex + step, false, nav)
end

-- First-open setup for tab 1. Mirrors switch's post-showPanel lifecycle
-- (cursor reset, tab.onActivate, autoDrillToLevel) so a tab whose
-- onActivate or autoDrillToLevel is meaningful sees the same behavior on
-- first open as on a subsequent Tab-key switch back. Returns the name
-- text the caller should speakQueued (or nil/"" to skip); caller handles
-- the displayName + preamble + first-item speech around it.
function BaseMenuTabs.openInitial(self, nav)
    local idx = self._initialTabIndex or 1
    if idx < 1 or idx > #self.tabs then
        idx = 1
    end
    self._tabIndex = idx
    -- A fresh open never restores a saved cursor; clear any residue a prior
    -- switch left so the restoring onActivate (if the tab has one) no-ops and
    -- lands on the first item.
    self._tabSwitchFrom = nil
    local tab = self.tabs[idx]
    if type(tab.showPanel) == "function" then
        Log.tryCall("BaseMenu '" .. self.name .. "' initial showPanel", tab.showPanel)
    end
    self._level = 1
    local items = nav.currentItems(self)
    local first = nav.nextValidIndex(items, 0, 1)
    self._indices = { first or 1 }
    if type(tab.onActivate) == "function" then
        -- _settling keeps a setItems inside the hook from speaking a moved
        -- focus; the tab announcement below speaks the final landing.
        self._settling = true
        Log.tryCall(
            "BaseMenu '" .. self.name .. "' onActivate for tab '" .. tostring(tab.name) .. "'",
            tab.onActivate,
            self
        )
        self._settling = nil
    end
    if type(tab.autoDrillToLevel) == "number" then
        autoDrillTo(self, tab.autoDrillToLevel, nav)
    end
    return resolveNameText(self, tab)
end

return BaseMenuTabs
