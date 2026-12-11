-- Polymorphic menu container. Navigates a nested list of items that implement
-- the BaseMenuItems interface (isNavigable / isActivatable / announce /
-- activate / adjust / children), with optional tabbed grouping.
--
-- Nested navigation:
--   Items can be Groups (see BaseMenuItems.Group) whose children are another
--   list of items. Navigation tracks a 1-based level (_level) and a cursor at
--   each level (_indices[level]). Right drills into a group; Left at level > 1
--   goes back up a level. Esc never drills out — it bypasses to the screen's
--   priorInput at any level (so 5 Esc presses aren't needed to close a menu
--   drilled 5 levels deep). At level > 1 Up/Down crosses to sibling groups
--   on past-end, announcing the new group before the first child on a real
--   boundary crossing.
--
-- Wrap regions:
--   Sibling-group navigation respects "wrap regions" -- maximal contiguous
--   runs of navigable groups at the parent level. A visible non-Group item
--   (a Button, Text, Checkbox leaf) breaks the region; non-navigable items
--   (hidden groups / leaves) are transparent. Cross-sibling Up/Down at
--   level > 1 and Ctrl+Up/Down at level 1 stay inside the cursor's region
--   and wrap at its edges rather than continuing across leaf boundaries.
--   When the cursor sits on a leaf at level 1, Ctrl+Up/Down can step onto
--   one immediately-adjacent group but never crosses another leaf.
--   menu_wrap fires on every wrap (region edge or full level-1 list);
--   "drillable" fires whenever the cursor lands on a Group item.
--
-- Key bindings:
--   Up / Down             previous / next within current level (wraps at
--                         level 1; at level > 1 crosses to sibling groups)
--   Home / End            first / last navigable item within current level
--   Enter / Space         drill if current item is a group; else activate
--   Left                  on a slider adjust; else at level > 1 go back
--   Right                 on a slider adjust; on a group drill
--   Shift+Left / Right    slider big-step adjust
--   Ctrl+Up / Ctrl+Down   prev / next sibling group at the parent level
--   Tab / Shift+Tab       cycle tabs (when spec has tabs)
--   F1                    re-speak displayName + preamble (re-reads the
--                         live value of a function preamble)
--   A-Z / 0-9 / Space     type-ahead search (filters current level's items
--                         by tiered match; see TypeAheadSearch). Up/Down/
--                         Home/End navigate matches while active, Enter
--                         activates, Backspace rewinds, Esc clears.
--   Esc                   while a search is active: clear the search;
--                         otherwise bypass to the screen's priorInput at
--                         any drill level (Esc never drills out — use
--                         Left to step back up a level)
--
-- Tabs are owned by BaseMenuTabs (validation, switch / cycle, per-tab hooks).
-- ContextPtr-level wiring (ShowHide chaining, deferred push, onEscape,
-- input dispatch) lives in BaseMenuInstall; this file stops at
-- BaseMenu.create which produces just the handler object. Help, Pulldown
-- sub-menus, and Options popups consume create() directly without install.
--
-- Spec:
--   name              (string, required) stack identity.
--   displayName       (string, required) spoken on screen activation.
--   items   OR  tabs  array of item tables (see BaseMenuItems), or per-tab
--                     array (see BaseMenuTabs.normalize for tab-entry
--                     fields).
--   preamble          string | fn() -> string, spoken after displayName.
--                     A function preamble is re-readable via refresh() so
--                     dynamic status text (FrontEndPopup body, JoiningRoom
--                     status) can speak the latest on change.
--   escapePops        when true, adds an Esc binding that pops this menu
--                     by name. Used by Pulldown's child menus so Esc cancels
--                     the sub without bypassing to the screen's priorInput.
--   escapeAnnounce    optional string spoken (interrupt) when escapePops
--                     fires, so the user hears confirmation that the menu
--                     closed rather than silence.
--   capturesAllInput  default true; the modal barrier for InputRouter.
--   initialIndex      optional 1-based cursor at level 1 to land on at
--                     first onActivate. Used by Pulldown to open its child
--                     sub-menu pre-positioned on the current selection.
--   silentFirstOpen   when true, the first-open announce speaks only
--                     displayName and skips preamble / tab-name / first-
--                     item. For screens that overlap with external
--                     narration (tutorial advisor voice clips, civ
--                     leader intro) where reading the same content
--                     through Tolk would double-narrate. Preamble stays
--                     reachable via F1 / readHeader. May also be a
--                     function returning a boolean, evaluated at first-
--                     open time, for screens whose narration depends on
--                     per-instance data (e.g. great-work popup only
--                     narrates writings).
--   onAltLeft /       optional fn(handler) bound to Alt+Left / Alt+Right
--   onAltRight        on tab-less screens. Tabs still win when the active
--                     tab defines its own onAltLeft / onAltRight hook.
--                     Used by AdvisorInfoPopup for concept-history back/
--                     forward. The chord's help line is opt-in via
--                     spec.helpExtras (same pattern Civilopedia uses).
--   helpExtras        optional array of help lines ({keyLabel, description})
--                     listed first in ? help, for keys this screen handles
--                     without a binding of its own: a spec hook (onAltLeft,
--                     onTab) run by a base binding, or a base key whose
--                     meaning the screen specializes. A key the screen binds
--                     itself carries its line on the binding instead (see
--                     BaseMenuHelp.addScreenBinding).
--   onTab /           optional fn(handler) bound to Tab / Shift+Tab on
--   onShiftTab        tab-less screens. Internal tab cycling wins when
--                     spec.tabs is set; these hooks are silently ignored
--                     in that case. Errors under pcall are logged. Used
--                     by DiploOverview's per-panel wrappers to route Tab
--                     to sibling-panel switching.

BaseMenu = {}

-- Test seam for the type-ahead open-delay clock. Production reads os.clock;
-- tests swap this to a controllable source.
BaseMenu._timeSource = os.clock

local MOD_SHIFT = 1
local MOD_CTRL = 2
local MOD_ALT = 4

-- Civilopedia --------------------------------------------------------------

-- Where the Main Menu's own Civilopedia button lives (OtherMenu.xml embeds it).
local FRONTEND_PEDIA_PATH = "/FrontEnd/MainMenu/Other/Civilopedia"

-- The front-end pedia Context to open, or nil. LekMod's lobby embeds its own
-- copy (Controls.Civilopedia in that Context, the one its lobby button opens);
-- everywhere else it is the Other menu's. Looked up on each press rather than
-- cached: front-end Contexts are rebuilt on a DLC / mod swap, so a held
-- control could outlive its Context.
local function frontEndPedia()
    if Controls ~= nil and Controls.Civilopedia ~= nil then
        return Controls.Civilopedia
    end
    if ContextPtr == nil then
        return nil
    end
    local ok, ctrl = pcall(function()
        return ContextPtr:LookUpControl(FRONTEND_PEDIA_PATH)
    end)
    if ok then
        return ctrl
    end
    return nil
end

-- Open the Civilopedia on the article titled `name` (localized). Returns
-- true when a pedia was asked to open.
--
-- Either way the pedia-transit flag is armed first: the pedia's show hides
-- the screen underneath synchronously, and the flag tells that screen's hide
-- it is being covered rather than closed, so its cursor survives (see
-- BaseMenu.install). CivilopediaAccess clears it once the pedia is up.
--
-- In game the in-game pedia listens for Events.SearchForPediaEntry and shows
-- itself. In the front end every pedia is a DeferLoad Context that does not
-- exist until first shown, so the event would reach nothing. There we hand
-- the name to one pedia through civvaccess_shared.frontEndPediaSearch and
-- queue it; its onShow resolves the name and lands on the article. Targeting
-- one copy also keeps LekMod's lobby from showing two pedias at once, which
-- the broadcast does when both copies have been loaded.
function BaseMenu.openPedia(name)
    if name == nil or name == "" then
        return false
    end
    if Game ~= nil then
        civvaccess_shared.pediaTransitArmed = true
        Events.SearchForPediaEntry(name)
        return true
    end
    local pedia = frontEndPedia()
    if pedia == nil then
        Log.warn("BaseMenu.openPedia: no front-end Civilopedia reachable for '" .. tostring(name) .. "'")
        return false
    end
    civvaccess_shared.pediaTransitArmed = true
    civvaccess_shared.frontEndPediaSearch = name
    UIManager:QueuePopup(pedia, PopupPriority.eUtmost)
    return true
end

-- Forward declarations: landingSpeak (under "Sound cues" below) needs to
-- compute the verbose position-within-list, which requires currentItems
-- defined further down. The level walker is the cleanest source of truth
-- for the cursor's items/index, so we hoist the names here and assign
-- their bodies later.
local currentItems
local currentIndex
local recordHeard

-- Sound cues --------------------------------------------------------------
--
-- Two short navigation sounds: "menu_wrap" fires when the cursor wraps
-- around (Up/Down past the end of a wrap region) so the user hears that
-- they're back at the top instead of having to listen to the announced
-- label and reason about it; "drillable" fires when the cursor lands on
-- a Group item so the user knows Right/Enter will descend.
--
-- Lazy-loaded: the proxy's audio engine spins up on first audio.load and
-- not every Context that includes BaseMenuCore plays cues (FrontEnd
-- splash screens often go untouched). civvaccess_shared.menuSoundHandles
-- caches the bank slots across Contexts; the proxy's bank also dedups by
-- name, so a fresh-Context first call after a load-from-game env wipe
-- re-resolves to the same slot.
--
-- civvaccess_shared.muted is the master mute (the speech mute toggle also
-- mutes audio cues). AudioCueMode is intentionally not consulted: it
-- governs per-hex plot cues, but menu sounds are UI feedback that the user
-- relies on regardless of the speech-vs-cue tradeoff for the map.

local function menuSoundHandle(name)
    if audio == nil then
        return nil
    end
    local cache = civvaccess_shared.menuSoundHandles
    if cache == nil then
        cache = {}
        civvaccess_shared.menuSoundHandles = cache
    end
    local h = cache[name]
    if h ~= nil then
        return h
    end
    h = audio.load(name)
    if h == nil then
        Log.warn("BaseMenuCore: failed to load menu sound '" .. name .. "'")
        return nil
    end
    cache[name] = h
    return h
end

local function playMenuSound(name)
    if civvaccess_shared.muted then
        return
    end
    local h = menuSoundHandle(name)
    if h == nil then
        return
    end
    audio.play(h)
end

local function playWrap()
    playMenuSound("menu_wrap")
end

local function playDrillableIfGroup(item)
    if item ~= nil and item.kind == "group" then
        playMenuSound("drillable")
    end
end

BaseMenu._playWrap = playWrap
BaseMenu._playDrillableIfGroup = playDrillableIfGroup

-- Force allocation of both menu-cue bank slots up-front. Without this,
-- menuSoundHandle lazy-loads on first wrap / first Group landing, which can
-- happen after PlotAudio.loadAll / Beacons.loadAll / ScannerBeep.loadAll
-- have saturated the proxy's 48-slot bank -- in that case audio.load
-- returns nil and the cue stays silent for the rest of the session.
-- Boot calls this before the per-hex audio loaders so the menu cues are
-- guaranteed seats.
function BaseMenu.preloadCues()
    menuSoundHandle("menu_wrap")
    menuSoundHandle("drillable")
end

-- Walk the cursor's level once, counting navigable siblings and the
-- cursor's 1-based rank among them. Recomputed on every nav move because
-- visibility can change between moves (e.g. a hidden group becomes
-- navigable when its visibility control flips). Returns nil when the
-- cursor isn't on a navigable item, which suppresses the position tag
-- rather than emitting a misleading "0 of N".
local function navPosition(menu)
    local items = currentItems(menu)
    local cursor = currentIndex(menu)
    local total = 0
    local pos = nil
    for i, it in ipairs(items) do
        if it:isNavigable() then
            total = total + 1
            if i == cursor then
                pos = total
            end
        end
    end
    if pos == nil then
        return nil
    end
    return pos, total
end

-- Speak the announce text for an item the cursor just landed on, and play
-- the drillable cue when the landing target is a Group. Centralizes the
-- "moved cursor onto an item" path so every nav site (Up/Down, Home/End,
-- drill in/out, cross-sibling jump, search hit) gets the cue without each
-- caller remembering it.
local function landingSpeak(menu, item, queued)
    local kind = queued and SpeechPipeline.MORE or nil
    local text, sections = item:announce(menu)
    -- Stash the item's content sections for Alt+Up/Down review and reset the
    -- section cursor. Item kinds that don't return sections (open-dropdown
    -- entries) fall back to the whole filtered utterance as one section, so
    -- the chord still does something coherent. The verbose position tag
    -- appended below is review noise and deliberately stays out of sections.
    if sections == nil or #sections == 0 then
        local f = TextFilter.filter(text)
        sections = (f ~= nil and f ~= "") and { f } or {}
    end
    BaseMenuItems.SectionReview.set(menu, sections)
    if Verbosity.isOn() then
        local pos, total = navPosition(menu)
        if pos ~= nil then
            local positionText = Text.format("TXT_KEY_CIVVACCESS_VERBOSE_POSITION", pos, total)
            if text == nil or text == "" then
                text = positionText
            else
                text = text .. ", " .. positionText
            end
        end
    end
    SpeechPipeline.speak(text, kind)
    playDrillableIfGroup(item)
    recordHeard(menu)
end

-- Walk helpers ------------------------------------------------------------

local function nextValidIndex(items, start, step)
    return Nav.next(items, start, step, function(it)
        return it:isNavigable()
    end)
end

-- Non-wrapping walk in `step` direction. Returns nil at the list boundary.
-- Used at level > 1 where Up/Down cross into sibling groups on past-end
-- rather than wrapping within the current group's children.
local function stepValid(items, start, step)
    local n = #items
    local i = start
    while true do
        i = i + step
        if i < 1 or i > n then
            return nil
        end
        if items[i]:isNavigable() then
            return i
        end
    end
end

local function isNavGroup(it)
    return it ~= nil and it.kind == "group" and it:isNavigable()
end

-- Compute the [start, end] index range of the maximal contiguous run of
-- navigable groups that contains idx. Non-navigable items (hidden groups,
-- hidden leaves) are transparent and do not break the run -- they're
-- invisible to the user and skipping them keeps regions stable as
-- visibility flags toggle. Visible non-Group items (buttons, text, etc.)
-- are region boundaries: wrap stops there. Returns nil when items[idx]
-- is not a navigable group.
local function regionOfNavGroup(items, idx)
    if not isNavGroup(items[idx]) then
        return nil
    end
    local function transparent(j)
        local it = items[j]
        if it == nil then
            return false
        end
        if not it:isNavigable() then
            return true
        end
        return it.kind == "group"
    end
    local s = idx
    while s > 1 and transparent(s - 1) do
        s = s - 1
    end
    while s <= idx and not isNavGroup(items[s]) do
        s = s + 1
    end
    local e = idx
    while e < #items and transparent(e + 1) do
        e = e + 1
    end
    while e >= idx and not isNavGroup(items[e]) do
        e = e - 1
    end
    return s, e
end

-- Step within the region of navigable groups containing idx, wrapping at
-- the region's edges. Returns (newIdx, wrapped). `wrapped` is true when
-- the step crossed the region edge (including the single-group region's
-- self-wrap). Returns nil when idx is not in any region (e.g., on a
-- non-Group leaf).
local function nextGroupInRegion(items, idx, step)
    local rStart, rEnd = regionOfNavGroup(items, idx)
    if rStart == nil then
        return nil
    end
    local i = idx
    local wrapped = false
    for _ = 1, rEnd - rStart + 1 do
        i = i + step
        if i < rStart then
            i = rEnd
            wrapped = true
        elseif i > rEnd then
            i = rStart
            wrapped = true
        end
        if isNavGroup(items[i]) then
            return i, wrapped
        end
    end
    return nil
end

local function topLevelItems(self)
    if self.tabs then
        local t = self.tabs[self._tabIndex]
        return t and t._items or {}
    end
    return self._items or {}
end

-- Resolve items at a specific level by walking the parent path via
-- _indices[1..level-1]. Each intermediate parent must be a group (has a
-- children method). Returns empty list if the path breaks.
local function itemsAtLevel(self, level)
    local items = topLevelItems(self)
    for l = 1, level - 1 do
        local parent = items[self._indices[l]]
        if parent == nil or type(parent.children) ~= "function" then
            return {}
        end
        items = parent:children()
    end
    return items
end

function currentItems(self)
    return itemsAtLevel(self, self._level)
end

function currentIndex(self)
    return self._indices[self._level] or 1
end

-- Walk one step in `step` direction from idx, skipping non-navigable items,
-- and return the first navigable item iff it's a Group. Stops the moment
-- it hits a navigable non-Group (a leaf is a region boundary). Used by
-- Ctrl+Up/Down at level 1 when the cursor sits on a leaf so the chord can
-- enter an adjacent group region but not jump past another leaf.
local function adjacentGroup(items, idx, step)
    local n = #items
    local i = idx
    for _ = 1, n do
        i = i + step
        if i < 1 or i > n then
            return nil
        end
        local it = items[i]
        if it ~= nil and it:isNavigable() then
            if it.kind == "group" then
                return i
            end
            return nil
        end
    end
    return nil
end

-- Preamble ----------------------------------------------------------------

local function resolvePreamble(self)
    local p = self.preamble
    if p == nil then
        return nil
    end
    if type(p) == "function" then
        local ok, result = pcall(p)
        if not ok then
            Log.error("BaseMenu '" .. self.name .. "' preamble fn failed: " .. tostring(result))
            return nil
        end
        return result
    end
    return p
end

-- Level-change boundary: the item list we were searching over just went
-- away (drill in/out, tab switch, explicit setItems replacement), so drop
-- the search state before any arrow-key or char event fires against stale
-- result indices.
local function resetSearch(self)
    if self._search ~= nil then
        self._search:clear()
    end
end

-- Focus identity ----------------------------------------------------------
--
-- setItems swaps in a freshly built list, so a list position no longer
-- names the row the player was on once a row above it came or went. Items
-- carry an optional focusKey (see BaseMenuItems copyCommonFields): a value
-- taken from the game object the row stands for, stable across rebuilds.
-- setItems records the key at each level of the cursor path before the swap
-- and re-finds it level by level afterwards, so focus follows the thing.
--
-- An item without a focusKey has an implicit identity when it names a static
-- XML control (controlName: Controls.X persists across rebuilds, unlike the
-- InstanceManager rows passed as `control`) or, failing that, when its label
-- is a fixed textKey. Implicit identities only count while unique in the
-- list, so two rows with the same label never trade places. A fixed
-- checkbox, button or footer mixed in with keyed rows thereby follows itself
-- too. Only a lost focusKey counts
-- as focus moving away; a control that is gone falls back like a keyless
-- item, silently, so screens with no focusKeys behave as they always have
-- apart from following their controls.
--
-- A keyed item that is gone (or no longer navigable) hands focus to its
-- nearest old sibling that survived, by distance in the old list, following
-- sibling first on a tie; failing that, to the old position clamped into the
-- new list. Depth below a lost level is dropped.
--
-- An item with no identity at all is placed relative to its nearest old
-- sibling that has one and survived (same offset from it), so a fixed row
-- below a list of keyed rows stays put when that list grows or shrinks. With
-- no such anchor it keeps the plain positional behaviour: same index, else
-- the next navigable one. Either way it is silent and, at level 1, drops any
-- drill depth, exactly as before keys existed.

-- Returns (key, implicit).
local function rawIdentity(item)
    if item.focusKey ~= nil then
        return item.focusKey, false
    end
    if item.controlName ~= nil then
        return "ctl:" .. item.controlName, true
    end
    if item.textKey ~= nil and item.labelText == nil and item.labelFn == nil then
        return "txt:" .. item.textKey, true
    end
    return nil
end

-- One pass over a list: keys[i] is item i's identity (nil when it has none
-- or its implicit identity is shared within the list); pos[key] is the
-- first navigable index carrying that key.
local function indexIdentities(items)
    local keys, implicitCount, pos = {}, {}, {}
    for i = 1, #items do
        local key, implicit = rawIdentity(items[i])
        keys[i] = key
        if key ~= nil and implicit then
            implicitCount[key] = (implicitCount[key] or 0) + 1
        end
    end
    for i = 1, #items do
        local key = keys[i]
        if key ~= nil and (implicitCount[key] or 0) > 1 then
            keys[i] = nil
        elseif key ~= nil and pos[key] == nil and items[i]:isNavigable() then
            pos[key] = i
        end
    end
    return { keys = keys, pos = pos }
end

-- Same index if still navigable, else the next navigable one (wrapping, as
-- setItems always has for keyless lists). `stopAtEnd` instead lands past-end
-- positions on the last navigable item: the lost-key fallback, where the
-- removed row was at the bottom and its neighbour is above it.
local function clampIndex(items, idx, stopAtEnd)
    local item = items[idx]
    if item ~= nil and item:isNavigable() then
        return idx
    end
    if stopAtEnd and idx > #items then
        return nextValidIndex(items, #items + 1, -1)
    end
    return nextValidIndex(items, idx - 1, 1)
end

-- Nearest old sibling with an identity that is still in the new list, by
-- distance, `firstStep` side first on a tie. Returns (newIndex, oldIndex).
local function nearestSurvivor(oldIds, oldIndex, newIds, firstStep)
    local n = #oldIds.keys
    for d = 1, math.max(oldIndex, n - oldIndex + 1) do
        for _, j in ipairs({ oldIndex + d * firstStep, oldIndex - d * firstStep }) do
            local key = oldIds.keys[j]
            if key ~= nil and newIds.pos[key] ~= nil then
                return newIds.pos[key], j
            end
        end
    end
    return nil
end

-- Keyless item: same offset from the nearest surviving identified sibling
-- (preceding first: rows above the cursor are what shifts it), else the
-- plain positional clamp.
local function anchoredIndex(oldIds, oldIndex, newItems, newIds)
    local anchorNew, anchorOld = nearestSurvivor(oldIds, oldIndex, newIds, -1)
    if anchorNew ~= nil then
        local target = anchorNew + (oldIndex - anchorOld)
        if target >= 1 then
            return clampIndex(newItems, target)
        end
    end
    return clampIndex(newItems, oldIndex)
end

-- What the cursor path held when the player last heard it: the raw
-- identity at each level, with the tab and indices it was recorded at.
-- Groups built by an uncached itemsFn re-read the game on every access, so
-- by the time a rebuild captures the cursor its list may already have
-- shifted under it (opening a policy branch drops the branch's "open" row
-- before the dirty event rebuilds). While the cursor has not moved since,
-- this is the item the player is on.
recordHeard = function(menu)
    local heard = { tab = menu._tabIndex, level = menu._level, indices = {}, keys = {}, explicit = {} }
    local items = topLevelItems(menu)
    for l = 1, menu._level do
        local idx = menu._indices[l]
        local item = idx and items[idx]
        if item == nil then
            break
        end
        heard.indices[l] = idx
        heard.keys[l] = rawIdentity(item)
        heard.explicit[l] = item.focusKey ~= nil
        if l == menu._level or type(item.children) ~= "function" then
            break
        end
        items = item:children()
    end
    menu._heard = heard
end

-- The recorded path, if the cursor is still exactly where it was recorded.
local function heardStillAt(self)
    local h = self._heard
    if h == nil or h.tab ~= self._tabIndex or h.level ~= self._level then
        return nil
    end
    for l = 1, self._level do
        if h.indices[l] ~= self._indices[l] then
            return nil
        end
    end
    return h
end

-- Snapshot of the cursor path: per level, the focused item's identity, its
-- index, and the old list's identities (for the neighbour search after the
-- swap). Where the list shifted under an unmoved cursor since the player
-- heard it, the heard item wins: found elsewhere in the list, the path
-- follows it there; gone already, the level is marked `slid` and the
-- rebuild lands on the row that slid into its place.
local function captureFocusPath(self)
    local path = {}
    local heard = heardStillAt(self)
    local items = topLevelItems(self)
    for l = 1, self._level do
        local idx = self._indices[l]
        local item = idx and items[idx]
        if item == nil then
            break
        end
        local ids = indexIdentities(items)
        local key = ids.keys[idx]
        local heardKey = heard ~= nil and heard.explicit[l] and heard.keys[l] or nil
        if heardKey ~= nil and heardKey ~= key then
            local at = ids.pos[heardKey]
            if at == nil then
                path[l] = { key = heardKey, explicit = true, index = idx, ids = ids, slid = true }
                break
            end
            idx, item, key = at, items[at], heardKey
        end
        path[l] = { key = key, explicit = item.focusKey ~= nil, index = idx, ids = ids }
        if l == self._level or type(item.children) ~= "function" then
            break
        end
        items = item:children()
    end
    return path
end

-- Re-seat _level / _indices on the new list from a captured path. Returns
-- true when a keyed item on the path was lost and focus moved elsewhere.
local function restoreFocusPath(self, path)
    local items = topLevelItems(self)
    local indices = {}
    local lost = false
    for l, rec in ipairs(path) do
        local idx
        local ids = indexIdentities(items)
        local found = rec.key ~= nil and ids.pos[rec.key] or nil
        if found ~= nil then
            idx = found
        elseif rec.slid then
            lost = true
            local slidKey = rec.ids.keys[rec.index]
            idx = (slidKey ~= nil and ids.pos[slidKey])
                or nearestSurvivor(rec.ids, rec.index, ids, 1)
                or clampIndex(items, rec.index, true)
        elseif rec.explicit then
            lost = true
            idx = nearestSurvivor(rec.ids, rec.index, ids, 1) or clampIndex(items, rec.index, true)
        else
            idx = anchoredIndex(rec.ids, rec.index, items, ids)
        end
        if idx == nil then
            -- Nothing navigable at this level. Below level 1 that means the
            -- drilled group emptied; focus falls back to the group itself.
            if l > 1 then
                lost = true
            end
            break
        end
        indices[l] = idx
        if lost or found == nil or path[l + 1] == nil then
            break
        end
        local item = items[idx]
        if item.kind ~= "group" then
            break
        end
        items = item:children()
    end
    if #indices == 0 then
        indices[1] = nextValidIndex(topLevelItems(self), 0, 1) or 1
    end
    self._indices = indices
    self._level = #indices
    return lost
end

-- Whether this menu is what the player is on right now: the top handler, or
-- the active tab of the TabbedShell on top. A rebuild of a covered or hidden
-- menu moves its cursor silently.
local function isLiveFocus(self)
    if not self._initialized or self._settling or self._chainSpeech then
        return false
    end
    local top = HandlerStack.active()
    if top == self then
        return true
    end
    if top ~= nil and type(top.activeTab) == "function" then
        local tab = top.activeTab()
        return tab ~= nil and type(tab.menu) == "function" and tab.menu() == self
    end
    return false
end

-- Navigation helpers BaseMenuTabs needs to call back into. Built once at
-- module load time after all five upvalues are defined (Lua local function
-- declarations bind early, so the table captures stable references).
local nav = {
    nextValidIndex = nextValidIndex,
    currentItems = currentItems,
    currentIndex = currentIndex,
    resetSearch = resetSearch,
    playDrillableIfGroup = playDrillableIfGroup,
}

-- Navigation / activation -------------------------------------------------

local function moveToIndex(self, newIndex)
    if newIndex == nil or newIndex == currentIndex(self) then
        return
    end
    self._indices[self._level] = newIndex
    local item = currentItems(self)[newIndex]
    if item == nil then
        return
    end
    landingSpeak(self, item)
end

-- Enter a group at the current cursor. If the group is empty or has no
-- navigable children the level is left unchanged and the group label is
-- re-announced (user gets feedback that nothing happened).
local function drillInto(self)
    local items = currentItems(self)
    local group = items[currentIndex(self)]
    if group == nil or group.kind ~= "group" then
        return
    end
    local children = group:children()
    local first = nextValidIndex(children, 0, 1)
    if first == nil then
        SpeechPipeline.speak(group:announce(self))
        return
    end
    self._level = self._level + 1
    self._indices[self._level] = first
    resetSearch(self)
    landingSpeak(self, children[first])
end

local function goBackLevel(self)
    if self._level <= 1 then
        return
    end
    self._indices[self._level] = nil
    self._level = self._level - 1
    resetSearch(self)
    local item = currentItems(self)[currentIndex(self)]
    if item == nil then
        return
    end
    landingSpeak(self, item)
end

-- Cross-parent jump at the parent level (self._level - 1). Lands on the
-- first / last valid child of the new group and announces "<group label>,
-- <child>" when the parent actually changed; on same-group wrap (single-
-- group region wrapping back to itself) speaks just the child. Plays
-- menu_wrap when the step crossed the region's edge -- including the
-- single-group self-wrap, where the parent index doesn't change but the
-- user has logically wrapped.
local function jumpSiblingGroup(self, step, landOnLast)
    if self._level <= 1 then
        return
    end
    local parentLevel = self._level - 1
    local parents = itemsAtLevel(self, parentLevel)
    local startParent = self._indices[parentLevel]
    local newParent, wrapped = nextGroupInRegion(parents, startParent, step)
    if newParent == nil then
        return
    end
    self._indices[parentLevel] = newParent
    local newItems = currentItems(self)
    local target
    if landOnLast then
        target = nextValidIndex(newItems, #newItems + 1, -1)
    else
        target = nextValidIndex(newItems, 0, 1)
    end
    if target == nil then
        self._indices[parentLevel] = startParent
        return
    end
    self._indices[self._level] = target
    if wrapped then
        playWrap()
    end
    local crossed = (newParent ~= startParent)
    if crossed then
        SpeechPipeline.speak(parents[newParent]:announce(self))
        landingSpeak(self, newItems[target], true)
    else
        landingSpeak(self, newItems[target])
    end
end

local function onUp(self)
    if self._search ~= nil and self._search:isSearchActive() then
        self._search:navigateResults(-1)
        return
    end
    local items = currentItems(self)
    if self._level == 1 then
        local cur = currentIndex(self)
        local newIdx = nextValidIndex(items, cur, -1)
        if newIdx ~= nil and newIdx > cur then
            playWrap()
        end
        moveToIndex(self, newIdx)
        return
    end
    local prev = stepValid(items, currentIndex(self), -1)
    if prev ~= nil then
        moveToIndex(self, prev)
    else
        jumpSiblingGroup(self, -1, true)
    end
end

local function onDown(self)
    if self._search ~= nil and self._search:isSearchActive() then
        self._search:navigateResults(1)
        return
    end
    local items = currentItems(self)
    if self._level == 1 then
        local cur = currentIndex(self)
        local newIdx = nextValidIndex(items, cur, 1)
        if newIdx ~= nil and newIdx < cur then
            playWrap()
        end
        moveToIndex(self, newIdx)
        return
    end
    local next = stepValid(items, currentIndex(self), 1)
    if next ~= nil then
        moveToIndex(self, next)
    else
        jumpSiblingGroup(self, 1, false)
    end
end

local function onHome(self)
    if self._search ~= nil and self._search:isSearchActive() then
        self._search:jumpToFirstResult()
        return
    end
    moveToIndex(self, nextValidIndex(currentItems(self), 0, 1))
end

local function onEnd(self)
    if self._search ~= nil and self._search:isSearchActive() then
        self._search:jumpToLastResult()
        return
    end
    local items = currentItems(self)
    moveToIndex(self, nextValidIndex(items, #items + 1, -1))
end

local function onEnter(self)
    local items = currentItems(self)
    if #items == 0 then
        return
    end
    local item = items[currentIndex(self)]
    if item == nil or not item:isNavigable() then
        Log.warn("BaseMenu '" .. self.name .. "': Enter on invalid item")
        return
    end
    if item.kind == "group" then
        drillInto(self)
        return
    end
    if not item:isActivatable() then
        SpeechPipeline.speak(item:announce(self))
        return
    end
    item:activate(self)
    -- Post-activate revalidation: if the just-activated item is now hidden
    -- (MultiplayerSelect's Standard/Pitboss toggle), advance and speak the
    -- next valid item so the user gets feedback on the state change.
    if not item:isNavigable() then
        local next = nextValidIndex(currentItems(self), currentIndex(self), 1)
        if next ~= nil then
            self._indices[self._level] = next
            landingSpeak(self, currentItems(self)[next], true)
        end
    end
end

-- Left/Right semantics:
--   Slider -> adjust (handler-bound, same as before)
--   Group  -> Right drills; Left falls through to level-back
--   Others -> level > 1 Left goes back a level; Right is a no-op
local function onLeft(self, big)
    local item = currentItems(self)[currentIndex(self)]
    if item == nil then
        return
    end
    if item.kind == "slider" then
        if item.adjust then
            item:adjust(self, -1, big)
        end
        return
    end
    if self._level > 1 then
        goBackLevel(self)
    end
end

local function onRight(self, big)
    local item = currentItems(self)[currentIndex(self)]
    if item == nil then
        return
    end
    if item.kind == "slider" then
        if item.adjust then
            item:adjust(self, 1, big)
        end
        return
    end
    if item.kind == "group" then
        drillInto(self)
    end
end

-- Ctrl+Up/Down at level 1 walks among top-level groups, but stays inside
-- the wrap region of the cursor's group (a maximal contiguous run of
-- navigable groups). When the cursor sits on a leaf, the chord can step
-- one slot in `step` direction onto an adjacent group, but never across
-- another leaf -- "stops at leaf boundaries" per the design. At level > 1
-- the same region rule applies via jumpSiblingGroup.
-- A tab can override either direction via tab.onCtrlUp / onCtrlDown (pedia
-- reader uses these to move across articles).
local function ctrlStepLevel1(self, step)
    local items = currentItems(self)
    local cur = currentIndex(self)
    if isNavGroup(items[cur]) then
        local target, wrapped = nextGroupInRegion(items, cur, step)
        if target == nil then
            return
        end
        if wrapped then
            playWrap()
        end
        moveToIndex(self, target)
        return
    end
    local target = adjacentGroup(items, cur, step)
    if target ~= nil then
        moveToIndex(self, target)
    end
end

local function onCtrlUp(self)
    local hook = BaseMenuTabs.hook(self, "onCtrlUp")
    if hook ~= nil then
        local ok, err = pcall(hook, self)
        if not ok then
            Log.error("BaseMenu '" .. self.name .. "' onCtrlUp hook: " .. tostring(err))
        end
        return
    end
    if self._level == 1 then
        ctrlStepLevel1(self, -1)
        return
    end
    jumpSiblingGroup(self, -1, false)
end

local function onCtrlDown(self)
    local hook = BaseMenuTabs.hook(self, "onCtrlDown")
    if hook ~= nil then
        local ok, err = pcall(hook, self)
        if not ok then
            Log.error("BaseMenu '" .. self.name .. "' onCtrlDown hook: " .. tostring(err))
        end
        return
    end
    if self._level == 1 then
        ctrlStepLevel1(self, 1)
        return
    end
    jumpSiblingGroup(self, 1, false)
end

-- Alt+Left/Right dispatch order: active-tab hook first (Civilopedia's reader
-- tab uses these for article-history back/forward), falling through to the
-- spec-level hook (self._onAltLeft / self._onAltRight) for tab-less screens
-- that want the same chord (AdvisorInfoPopup's concept-history back/forward).
-- Unhooked screens silently no-op so the chord stays free.
local function onAltLeft(self)
    local hook = BaseMenuTabs.hook(self, "onAltLeft") or self._onAltLeft
    if hook == nil then
        return
    end
    local ok, err = pcall(hook, self)
    if not ok then
        Log.error("BaseMenu '" .. self.name .. "' onAltLeft hook: " .. tostring(err))
    end
end

local function onAltRight(self)
    local hook = BaseMenuTabs.hook(self, "onAltRight") or self._onAltRight
    if hook == nil then
        return
    end
    local ok, err = pcall(hook, self)
    if not ok then
        Log.error("BaseMenu '" .. self.name .. "' onAltRight hook: " .. tostring(err))
    end
end

-- Section review (Alt+Up / Alt+Down, Alt+Home / Alt+End). VP tooltips can
-- make a single item's announcement a long, hard-to-parse blob; this walks
-- the focused item's content sections (control parts, then deduped tooltip
-- sentences -- see BaseMenuItems.buildSections) one at a time, with the Home
-- / End pair jumping straight to either end. landingSpeak refreshes the
-- section list on every move via the shared navigator, so the reviewer
-- always targets the item the cursor is on.
local function onAltDown(self)
    BaseMenuItems.SectionReview.next(self)
end

local function onAltUp(self)
    BaseMenuItems.SectionReview.prev(self)
end

local function onAltHome(self)
    BaseMenuItems.SectionReview.first(self)
end

local function onAltEnd(self)
    BaseMenuItems.SectionReview.last(self)
end

-- Search interface / input dispatch ---------------------------------------
--
-- Build a searchable view of the menu's current level for TypeAheadSearch.
-- getLabel returns nil for non-navigable items so results only land the
-- user on visible, active entries. moveTo is invoked by the search when it
-- picks / cycles a result: it rewrites the level cursor (_indices[level])
-- and announces the item via the existing composeSpeech path, exactly the
-- same announcement the user would hear from arrow-key nav.
local function defaultSearchable(self)
    return {
        itemCount = function()
            return #currentItems(self)
        end,
        getLabel = function(i)
            local item = currentItems(self)[i]
            if item == nil or not item:isNavigable() then
                return nil
            end
            local ok, text = pcall(function()
                return item:announce(self)
            end)
            if not ok or text == nil then
                return nil
            end
            return TextFilter.filter(text)
        end,
        moveTo = function(origIndex)
            self._indices[self._level] = origIndex
            local item = currentItems(self)[origIndex]
            if item == nil then
                return
            end
            landingSpeak(self, item)
        end,
    }
end

-- A tab may supply `buildSearchable = function(handler) return searchable end`
-- to replace the default current-level-scoped corpus with something else —
-- typically a flat cross-hierarchy view (Civilopedia's picker tab searching
-- all articles regardless of current drill level). The override's moveTo is
-- responsible for writing handler._level and handler._indices itself so the
-- cursor lands on the right path in the tree, and for announcing the match.
-- On any error, fall back to the default so search never gets stuck.
local function buildSearchable(self)
    local hook = BaseMenuTabs.hook(self, "buildSearchable")
    if hook == nil then
        return defaultSearchable(self)
    end
    local ok, result = pcall(hook, self)
    if not ok then
        Log.error("BaseMenu '" .. self.name .. "' buildSearchable hook: " .. tostring(result))
        return defaultSearchable(self)
    end
    if type(result) ~= "table" then
        Log.error("BaseMenu '" .. self.name .. "' buildSearchable hook returned non-table; using default")
        return defaultSearchable(self)
    end
    return result
end

-- Map a VK code / modifier mask to the character input layer. Returns true
-- if the search consumed the event. Letters (A-Z) are lower-cased; digits
-- (0-9) pass through as their char. Ctrl / Alt combinations do not feed
-- the search (those are hotkey territory). Shift is ignored — Shift+letter
-- is still "a letter" for search purposes.
function BaseMenu._handleSearchInput(handler, vk, mods)
    local hasCtrl = math.floor(mods / 2) % 2 == 1
    local hasAlt = math.floor(mods / 4) % 2 == 1
    if hasCtrl or hasAlt then
        return false
    end

    -- Type-ahead open-delay: AI-popped screens (DiploTrade, DiscussionDialog)
    -- can pop while the player is mid-cursor-motion on the map. The cursor
    -- cluster (Q/W/E/A/S/D/Z/X/C, plus their numpad mirrors) and digit row
    -- emit letter / digit keys that would otherwise feed type-ahead the
    -- moment the popup grabs input. Consume printable / digit / Backspace /
    -- Space silently for the configured grace window after first onActivate.
    -- Enter / arrows / Esc are NOT gated here -- those are handled by the
    -- standard binding walk and reflect intent by the time the user hears
    -- the popup announce, which has already started before the grace
    -- window is up.
    local delay = handler._typeAheadOpenDelay
    if delay and handler._typeAheadOpenedAt then
        local elapsed = BaseMenu._timeSource() - handler._typeAheadOpenedAt
        if elapsed < delay then
            local isLetter = vk >= 0x41 and vk <= 0x5A
            local isDigit = vk >= 0x30 and vk <= 0x39
            if isLetter or isDigit or vk == Keys.VK_BACK or vk == Keys.VK_SPACE then
                return true
            end
        end
    end

    local searchable = buildSearchable(handler)
    local search = handler._search

    if vk >= 0x41 and vk <= 0x5A then
        return search:handleChar(string.char(vk + 32), searchable)
    end
    if vk >= 0x30 and vk <= 0x39 then
        return search:handleChar(string.char(vk), searchable)
    end
    if vk == Keys.VK_SPACE and search:isSearchActive() then
        return search:handleKey(Keys.VK_SPACE, false, false, searchable)
    end
    if vk == Keys.VK_BACK then
        return search:handleKey(Keys.VK_BACK, false, false, searchable)
    end
    return false
end

-- Factory ------------------------------------------------------------------

function BaseMenu.create(spec)
    Log.check(type(spec) == "table", "BaseMenu.create requires a spec table")
    Log.check(type(spec.name) == "string" and spec.name ~= "", "spec.name required")
    Log.check(type(spec.displayName) == "string" and spec.displayName ~= "", "spec.displayName required")
    Log.check(spec.tabs == nil or spec.items == nil, "spec must have EITHER tabs OR items, not both")
    Log.check(
        spec.preamble == nil
            or (type(spec.preamble) == "string" and spec.preamble ~= "")
            or type(spec.preamble) == "function",
        "spec.preamble must be a non-empty string or a function if provided"
    )
    Log.check(
        spec.silentFirstOpen == nil
            or type(spec.silentFirstOpen) == "boolean"
            or type(spec.silentFirstOpen) == "function",
        "spec.silentFirstOpen must be a boolean or a function if provided"
    )
    Log.check(
        spec.silentDisplayName == nil or type(spec.silentDisplayName) == "boolean",
        "spec.silentDisplayName must be a boolean if provided"
    )
    Log.check(
        spec.initialTabIndex == nil or (type(spec.initialTabIndex) == "number" and spec.initialTabIndex >= 1),
        "spec.initialTabIndex must be a positive number if provided"
    )
    Log.check(
        spec.onAltLeft == nil or type(spec.onAltLeft) == "function",
        "spec.onAltLeft must be a function if provided"
    )
    Log.check(
        spec.onAltRight == nil or type(spec.onAltRight) == "function",
        "spec.onAltRight must be a function if provided"
    )
    Log.check(
        spec.typeAheadOpenDelay == nil or (type(spec.typeAheadOpenDelay) == "number" and spec.typeAheadOpenDelay >= 0),
        "spec.typeAheadOpenDelay must be a non-negative number if provided"
    )

    local self = {
        name = spec.name,
        displayName = spec.displayName,
        preamble = spec.preamble,
        capturesAllInput = spec.capturesAllInput ~= false,
        -- HandlerStack.purgeDeadEnv probes this to detect a wiped owning-
        -- Context env. The closure captures BaseMenu from its creation env;
        -- when the engine unloads the Context's skin (front-end skin on
        -- pre-game-to-in-game, in-game skin on load-game-from-game) the env
        -- table is cleared and BaseMenu reads as nil. Probing through a
        -- closure rather than checking BaseMenu inline at probe time matters
        -- because purgeDeadEnv may run from a different Context (Boot's
        -- WorldView, InputRouter's WorldView) where BaseMenu is alive in
        -- the caller's env regardless of this handler's env state.
        _envProbe = function()
            return BaseMenu ~= nil
        end,
        _level = 1,
        _indices = { 1 },
        _tabIndex = 1,
        -- Optional 1-based cursor at level 1 to land on at first onActivate.
        -- Used by Pulldown to open its child sub-menu pre-positioned on the
        -- current selection. Ignored if the target index is not navigable at
        -- open time; falls through to the first-valid default.
        _initialIndex = spec.initialIndex,
        -- Optional 1-based tab index the first onActivate lands on. Used by
        -- ChooseProductionPopup where Option2 on the popupInfo picks Purchase
        -- as the opening tab. Out-of-range values fall back to tab 1 in
        -- openInitial. Clears are done via setInitialTabIndex(nil).
        _initialTabIndex = spec.initialTabIndex,
        -- When truthy at first-open time, the first-open announce speaks
        -- only displayName and skips preamble / tab-name / first-item. For
        -- screens that overlap with an external narration (tutorial advisor
        -- voice clips, civ leader intro on the load screen) where reading
        -- the same content through Tolk would double-narrate. Preamble
        -- stays reachable via F1 / readHeader. Stored as boolean or
        -- function; when a function, called (no args) at the gate site so
        -- per-instance gating (great-work popup, only writings narrate)
        -- can read the latest captured popup info.
        _silentFirstOpen = (type(spec.silentFirstOpen) == "function" and spec.silentFirstOpen)
            or spec.silentFirstOpen == true,
        -- When true, the first-open announce skips the displayName line;
        -- preamble / tab / first-item speak as usual as a queued line, and
        -- F1 refresh still re-reads displayName on demand. Any in-flight
        -- speech at open time tails into the first queued item; the next
        -- user nav (arrow keys) fires an interrupting line which flushes it.
        -- For modal pickers whose first item is self-describing and a
        -- menu-name header would be redundant noise before it.
        _silentDisplayName = spec.silentDisplayName == true,
        -- Tab-less Alt+Left/Right hooks. Fall-through when no active tab hook
        -- claims the chord. Used by AdvisorInfoPopup for concept-history
        -- back/forward on a screen with no tabs.
        _onAltLeft = spec.onAltLeft,
        _onAltRight = spec.onAltRight,
        -- Tab / Shift+Tab hooks on tab-less screens. Default Tab binding
        -- no-ops when self.tabs is absent; these let a screen claim the
        -- chord for its own purpose (DiploOverview's per-panel wrappers
        -- route Tab to sibling-panel switching via civvaccess_shared).
        _onTab = spec.onTab,
        _onShiftTab = spec.onShiftTab,
        -- Type-ahead grace window in seconds after first onActivate. Used
        -- by AI-popped screens (DiploTrade, DiscussionDialog) where stray
        -- in-flight letter / digit keys from the hex cursor would otherwise
        -- feed type-ahead the moment the popup grabs input. _handleSearchInput
        -- silently consumes printable / digit / Backspace / Space for this
        -- many seconds after the open. nil = no grace.
        _typeAheadOpenDelay = spec.typeAheadOpenDelay,
        -- _initialized gates the first-open setup (reset cursor, speak
        -- displayName + preamble + tab + item). Re-activations from a sub
        -- pop preserve cursor and just re-announce the current item.
        _initialized = false,
        _search = TypeAheadSearch.new(),
    }

    if spec.tabs then
        self.tabs = BaseMenuTabs.normalize(spec.tabs)
    else
        Log.check(type(spec.items) == "table", "spec.items or spec.tabs required")
        self._items = spec.items
    end

    -- The bindings order is the ? help order: spec.helpExtras lead (with any
    -- BaseMenuHelp.addScreenBinding keys after them) so a screen's
    -- distinguishing chord reads before the universal navigation lines.
    local H = BaseMenuHelp
    local helpOnly = HandlerStack.helpOnly
    local bindings = {}
    if type(spec.helpExtras) == "table" then
        for _, line in ipairs(spec.helpExtras) do
            bindings[#bindings + 1] = helpOnly(line)
        end
    end
    self._screenKeyCount = #bindings
    local function add(key, mods, help, fn)
        bindings[#bindings + 1] = { key = key, mods = mods, help = help, fn = fn }
    end
    -- Type-ahead letters route through handleSearchInput, not a binding.
    bindings[#bindings + 1] = HandlerStack.typeAheadHelp(H.SEARCH)
    add(Keys.VK_UP, 0, H.NAV_ITEMS, function()
        onUp(self)
    end)
    add(Keys.VK_DOWN, 0, H.NAV_ITEMS, function()
        onDown(self)
    end)
    add(Keys.VK_UP, MOD_ALT, H.REVIEW_SECTIONS, function()
        onAltUp(self)
    end)
    add(Keys.VK_DOWN, MOD_ALT, H.REVIEW_SECTIONS, function()
        onAltDown(self)
    end)
    add(Keys.VK_HOME, MOD_ALT, H.REVIEW_FIRST_LAST, function()
        onAltHome(self)
    end)
    add(Keys.VK_END, MOD_ALT, H.REVIEW_FIRST_LAST, function()
        onAltEnd(self)
    end)
    add(Keys.VK_HOME, 0, H.JUMP_FIRST_LAST, function()
        onHome(self)
    end)
    add(Keys.VK_END, 0, H.JUMP_FIRST_LAST, function()
        onEnd(self)
    end)
    add(Keys.VK_RETURN, 0, H.ACTIVATE, function()
        onEnter(self)
    end)
    add(Keys.VK_SPACE, 0, H.ACTIVATE, function()
        onEnter(self)
    end)
    add(Keys.VK_LEFT, 0, H.ADJUST, function()
        onLeft(self, false)
    end)
    add(Keys.VK_RIGHT, 0, H.ADJUST, function()
        onRight(self, false)
    end)
    add(Keys.VK_LEFT, MOD_SHIFT, H.ADJUST_BIG, function()
        onLeft(self, true)
    end)
    add(Keys.VK_RIGHT, MOD_SHIFT, H.ADJUST_BIG, function()
        onRight(self, true)
    end)
    -- Alt+Left/Right only do something through a screen's or tab's
    -- onAltLeft / onAltRight hook, and what they do is the screen's; a screen
    -- with the hooks lists the chord through spec.helpExtras.
    add(Keys.VK_LEFT, MOD_ALT, false, function()
        onAltLeft(self)
    end)
    add(Keys.VK_RIGHT, MOD_ALT, false, function()
        onAltRight(self)
    end)
    add(Keys.VK_UP, MOD_CTRL, H.JUMP_GROUP, function()
        onCtrlUp(self)
    end)
    add(Keys.VK_DOWN, MOD_CTRL, H.JUMP_GROUP, function()
        onCtrlDown(self)
    end)
    -- Tab / Shift+Tab cycle tabs. On a tab-less screen they reach the
    -- screen's onTab / onShiftTab hook, if any, whose meaning is the
    -- screen's to describe (through spec.helpExtras).
    add(Keys.VK_TAB, 0, spec.tabs and H.NEXT_TAB or false, function()
        if self.tabs ~= nil then
            BaseMenuTabs.cycle(self, 1, nav)
        elseif self._onTab ~= nil then
            local ok, err = pcall(self._onTab, self)
            if not ok then
                Log.error("BaseMenu '" .. self.name .. "' onTab: " .. tostring(err))
            end
        end
    end)
    add(Keys.VK_TAB, MOD_SHIFT, spec.tabs and H.PREV_TAB or false, function()
        if self.tabs ~= nil then
            BaseMenuTabs.cycle(self, -1, nav)
        elseif self._onShiftTab ~= nil then
            local ok, err = pcall(self._onShiftTab, self)
            if not ok then
                Log.error("BaseMenu '" .. self.name .. "' onShiftTab: " .. tostring(err))
            end
        end
    end)
    add(Keys.VK_F1, 0, H.READ_HEADER, function()
        self.readHeader()
    end)
    -- Ctrl+I opens Civilopedia for the focused item when it carries a
    -- pediaName / pediaNameFn, in game and in the front end alike
    -- (BaseMenu.openPedia). Items without a pedia string silently no-op --
    -- per plan §4.1, Ctrl+I on a non-pediable item is ignored, no "no
    -- entry" feedback.
    add(Keys.I, MOD_CTRL, H.CIVILOPEDIA, function()
        local items = currentItems(self)
        local item = items[currentIndex(self)]
        if item == nil then
            return
        end
        local name = item.pediaName
        if name == nil and type(item.pediaNameFn) == "function" then
            local ok, result = pcall(item.pediaNameFn, item._control)
            if not ok then
                Log.error("BaseMenu '" .. tostring(self.name) .. "' pediaNameFn failed: " .. tostring(result))
                return
            end
            name = result
        end
        BaseMenu.openPedia(name)
    end)
    if spec.escapePops then
        local announce = spec.escapeAnnounce
        add(Keys.VK_ESCAPE, 0, H.CANCEL, function()
            if announce ~= nil and announce ~= "" then
                SpeechPipeline.speak(announce)
            end
            HandlerStack.removeByName(self.name, true)
        end)
    end
    self.bindings = bindings

    -- Search-input hook surfaced on the handler so InputRouter can route
    -- printable keys / Backspace / Space to type-ahead without needing a
    -- ContextPtr-level SetInputHandler to own the menu. Used by HelpHandler
    -- (pushed above an installed screen) and by every BaseMenu.install
    -- screen equivalently.
    function self.handleSearchInput(me, vk, mods)
        return BaseMenu._handleSearchInput(me, vk, mods)
    end

    -- Upvalue: refresh() and onActivate both touch this; meaningless for
    -- string preambles (they never change).
    local lastPreambleText = nil

    function self.onActivate()
        local items
        if not self._initialized then
            self._level = 1
            self._indices = { 1 }
            resetSearch(self)
            local tabNameText
            if self.tabs then
                -- openInitial owns the tab-1 cursor + lifecycle (showPanel,
                -- tab.onActivate, autoDrillToLevel). _initialIndex is a
                -- non-tabbed pulldown concept and isn't honored here; tab
                -- specs that need a specific opening cursor express it via
                -- tab.onActivate (which can mutate _level / _indices).
                tabNameText = BaseMenuTabs.openInitial(self, nav)
            else
                items = currentItems(self)
                local first = nextValidIndex(items, 0, 1)
                local startIndex = first or 1
                if self._initialIndex ~= nil then
                    local target = items[self._initialIndex]
                    if target ~= nil and target:isNavigable() then
                        startIndex = self._initialIndex
                    end
                end
                self._indices[1] = startIndex
            end
            self._initialized = true
            if self._typeAheadOpenDelay then
                self._typeAheadOpenedAt = BaseMenu._timeSource()
            end
            if not self._silentDisplayName then
                SpeechPipeline.speak(self.displayName, SpeechPipeline.SCREEN)
            end
            -- silentFirstOpen: defer preamble / tab / first-item speech to
            -- F1 (readHeader). State setup above still ran so arrow-key
            -- nav starts on the first navigable item. The Settings
            -- "Read Subtitles" toggle bypasses the suppression so the user
            -- hears the preamble alongside the engine's narration; read live
            -- so flipping the option affects subsequent opens immediately.
            -- Function form is evaluated at this site so per-instance gating
            -- (great-work popup: writings only) can read just-captured
            -- popup state.
            local silentFirstOpen = self._silentFirstOpen
            if type(silentFirstOpen) == "function" then
                local ok, result = pcall(silentFirstOpen)
                if not ok then
                    Log.error("BaseMenu '" .. tostring(self.name) .. "' silentFirstOpen: " .. tostring(result))
                    silentFirstOpen = false
                else
                    silentFirstOpen = result == true
                end
            end
            if silentFirstOpen and not (civvaccess_shared and civvaccess_shared.readSubtitles) then
                return
            end
            local preambleText = resolvePreamble(self)
            if preambleText ~= nil and preambleText ~= "" then
                SpeechPipeline.speak(preambleText, SpeechPipeline.MORE)
            end
            lastPreambleText = preambleText
            if tabNameText ~= nil and tabNameText ~= "" then
                SpeechPipeline.speak(tabNameText, SpeechPipeline.MORE)
            end
            -- Re-read after openInitial: tab.onActivate or autoDrillToLevel
            -- may have moved _level / _indices off the level-1 first item.
            items = currentItems(self)
            local cur = items[currentIndex(self)]
            if cur ~= nil then
                landingSpeak(self, cur, true)
            end
            return
        end
        -- Re-activation (sub pop, EditMode pop). Validate cursor at current
        -- level first: a pulldown selection or post-activate hide can flip
        -- visibility.
        items = currentItems(self)
        local idx = currentIndex(self)
        local item = items[idx]
        if item == nil or not item:isNavigable() then
            local next = nextValidIndex(items, (idx or 1) - 1, 1)
            if next == nil then
                return
            end
            self._indices[self._level] = next
            item = items[next]
        end
        -- TabbedShell sets _chainSpeech=true around its onActivate calls so
        -- the shell can interrupt with the tab name and have BaseMenu's
        -- re-activation content chain after it instead of clobbering. Stays
        -- nil for normal stack-pushed BaseMenus and for sub-pop re-exposure.
        landingSpeak(self, item, self._chainSpeech == true)
    end

    function self.onDeactivate() end

    -- Replace the item list used for navigation. Dynamic-item feature:
    -- screens whose widgets are built by InstanceManager (e.g. dependent
    -- pulldowns, GameOption checkboxes) rebuild their lists at runtime and
    -- call setItems with freshly constructed BaseMenuItems entries.
    --
    -- Focus follows each item's focusKey across the swap, at the same drill
    -- depth (see "Focus identity" above); keyless items keep their position
    -- and reset to level 1. Silent while the focused item survives. When a
    -- keyed item on the cursor path is gone and this menu is what the player
    -- is on, the new landing item is spoken so Enter never acts on a row the
    -- player has not heard (queued, so it trails any confirmation already
    -- speaking). Callers that want an announcement after any
    -- rebuild call refresh() (dynamic preambles) or announceCurrent().
    --
    -- opts (optional table):
    --   fresh   the new list is a different list, not a rebuild of this
    --           one (a drill into a sub-page): land on its first navigable
    --           item at level 1, silently.
    --   silent  never speak a moved focus; the caller speaks the landing
    --           itself (a rebuild run inside its own activation speech).
    function self.setItems(items, tabIndex, opts)
        Log.check(type(items) == "table", "setItems: items must be a table")
        opts = opts or {}
        local isCurrent = not self.tabs or (tabIndex or self._tabIndex) == self._tabIndex
        local path = isCurrent and captureFocusPath(self) or nil
        if self.tabs then
            tabIndex = tabIndex or self._tabIndex
            Log.check(self.tabs[tabIndex] ~= nil, "setItems: tab " .. tostring(tabIndex) .. " out of range")
            self.tabs[tabIndex]._items = items
        else
            self._items = items
        end
        if isCurrent and opts.fresh then
            self._level = 1
            self._indices = { nextValidIndex(items, 0, 1) or 1 }
            resetSearch(self)
        elseif isCurrent then
            local lost = restoreFocusPath(self, path)
            resetSearch(self)
            local item = currentItems(self)[currentIndex(self)]
            if lost and not opts.silent and isLiveFocus(self) and item ~= nil and item:isNavigable() then
                -- Queued: a rebuild that follows the player's own action
                -- (removing a row) lands after that action's confirmation
                -- rather than cutting it off.
                landingSpeak(self, item, true)
            else
                recordHeard(self)
            end
        end
    end

    -- Update the level-1 cursor position that onActivate lands on the next
    -- time _initialized is false. `_initialized` resets on every hide
    -- through install's ShowHide wrapper, so a caller that recomputes the
    -- index in onShow or priorShowHide will have it honored on the next
    -- open. Clears back to `nil` when passed nil. Invalid / out-of-range
    -- values fall through the same isNavigable check spec.initialIndex
    -- uses.
    function self.setInitialIndex(idx)
        self._initialIndex = idx
    end

    -- Update the tab index openInitial lands on at next first-open. Pass nil
    -- to clear back to the default (tab 1). Out-of-range values fall through
    -- to tab 1 at openInitial time.
    function self.setInitialTabIndex(idx)
        self._initialTabIndex = idx
    end

    -- Set the live level-1 cursor position. Does not announce (callers
    -- doing their own speech, e.g. folder drill-in, own the
    -- announcement). No-op on nil; silent when idx is out of range
    -- (setItems already clamps invalid slots on the next navigation key).
    -- Clears any active type-ahead search because a programmatic cursor
    -- jump invalidates results tied to the previous position.
    function self.setIndex(idx)
        if idx == nil then
            return
        end
        self._level = 1
        self._indices = { idx }
        resetSearch(self)
    end

    -- The leaf item the cursor is on at the current level, or nil. For
    -- callers that need to read the focused item's data (a pushed picker
    -- whose dismiss path acts on the highlighted row).
    function self.currentItem()
        return currentItems(self)[currentIndex(self)]
    end

    -- Re-speak the current cursor's item as if the user had just navigated
    -- onto it. Pairs with setItems (which is silent): a caller that rebuilds
    -- the list calls this to announce the new landing.
    -- Whether the player is on this menu right now (see isLiveFocus).
    function self.isLive()
        return isLiveFocus(self)
    end

    -- `more` speaks it as the continuation of the line before it (an
    -- action's confirmation) instead of as a fresh answer.
    function self.announceCurrent(more)
        local item = currentItems(self)[currentIndex(self)]
        if item ~= nil then
            landingSpeak(self, item, more)
        end
    end

    -- Re-speak the displayName + current preamble. Resolves a function
    -- preamble fresh so F1 reads live state, and syncs lastPreambleText so
    -- a later refresh() against an unchanged value stays a no-op.
    function self.readHeader()
        SpeechPipeline.speak(self.displayName)
        local preambleText = resolvePreamble(self)
        if preambleText ~= nil and preambleText ~= "" then
            SpeechPipeline.speak(preambleText, SpeechPipeline.MORE)
            lastPreambleText = preambleText
        end
    end

    -- Re-evaluate a function preamble; speak it if the result changed
    -- from what was last spoken. No-op for string preambles. Also no-op
    -- before first onActivate (and after a hide): _initialized is the
    -- "user is currently on this screen" flag, so a refresh fired against
    -- a hidden or pre-push handler has nothing useful to say -- and
    -- speaking the preamble before displayName would invert the open-
    -- speech order on a deferActivate screen whose AILeaderMessage
    -- listener fires between onShow and the deferred push.
    function self.refresh()
        if type(self.preamble) ~= "function" then
            return
        end
        if not self._initialized then
            return
        end
        local text = resolvePreamble(self)
        if text == nil or text == "" then
            return
        end
        if text == lastPreambleText then
            return
        end
        lastPreambleText = text
        SpeechPipeline.speak(text)
    end

    -- Exposed for callers that need to walk back up a level programmatically
    -- (AdvancedSetupAccess pops after a slot-remove activation).
    self._goBackLevel = function()
        goBackLevel(self)
    end

    -- Programmatic cross-tab jump. Unlike the Tab-key path, a same-tab call
    -- still fires the tab's onActivate + autoDrill + announcement so a
    -- PickerReader Entry activation can re-enter the reader tab on repeat
    -- picks without a no-op. Caller is responsible for staging any
    -- dependent state (setItems on the target tab, cursor hints via a
    -- tab.onActivate) before invoking this.
    function self.switchToTab(idx)
        BaseMenuTabs.switch(self, idx, true, nav)
    end

    return self
end

return BaseMenu
