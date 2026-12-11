-- Two-tab picker + reader pattern on top of BaseMenu. A picker tab hosts a
-- nested list of selectable Entries; Enter on an Entry rebuilds the reader
-- tab's items from the Entry's buildReader callback and switches tabs.
-- Shift+Tab (or Esc at reader level 1) returns to the picker, landing the
-- cursor on the just-opened Entry.
--
-- Modeled on ONI Access's CodexScreenHandler split (CategoriesTab + ContentTab),
-- but collapsed into one BaseMenu since our nested navigation natively handles
-- drill levels. Reusable across any "pick from a list, read details in another
-- panel" flow -- Civilopedia is the first consumer; the save-file LoadMenu is
-- a candidate second.
--
-- Usage:
--   local pr = PickerReader.create()
--   local pickerItems = buildMyPickerItems(pr.Entry)  -- pr.Entry is a factory
--   pr.install(ContextPtr, {
--       name = "MyScreen",
--       displayName = "...",
--       pickerTabName = "TXT_KEY_...",
--       readerTabName = "TXT_KEY_...",
--       emptyReaderText = "...",
--       pickerItems = pickerItems,
--       priorShowHide = ..., priorInput = ...,
--   })
--
-- Entry spec (PickerReader.Entry factory returned from create()):
--   id                opaque string identifier; used to restore the picker
--                     cursor on return from the reader tab, and passed to
--                     buildReader so it can source fresh data every call.
--   focusKey          optional identity for BaseMenu.setItems focus
--                     tracking; defaults to id. Override when id is not
--                     stable across a rebuild of the picker.
--   textKey / labelText / labelFn   label source (one required)
--   tooltipKey / tooltipText / tooltipFn   optional tooltip
--   visibilityControl / visibilityControlName   optional gate
--   buildReader       fn(handler, id) -> { items = {...}, autoDrillToLevel = N }
--                     Called on every activation; must not cache. Returning nil
--                     or an empty items list shows the emptyReaderText.

PickerReader = {}

-- Walk picker items (which may include nested Groups) and invoke visit
-- at every Entry leaf, passing the 1-based path of indices from the top
-- level down to the leaf. Returns immediately if visit returns true.
local function forEachEntry(items, path, visit)
    for i, item in ipairs(items) do
        path[#path + 1] = i
        if item.kind == "entry" then
            if visit(item, path) then
                path[#path] = nil
                return true
            end
        elseif item.kind == "group" then
            local children = item:children()
            if forEachEntry(children, path, visit) then
                path[#path] = nil
                return true
            end
        end
        path[#path] = nil
    end
    return false
end

-- Restore picker cursor to the Entry whose id matches state.selectedId.
-- Called from the picker tab's onActivate when returning from the reader.
-- Silent on miss (Entry may have become hidden; the tab's default first-
-- valid cursor stays). Walks via forEachEntry so nested categories work.
local function restorePickerCursor(handler, state, pickerTabIdx)
    if state.selectedId == nil then
        return
    end
    local tab = handler.tabs[pickerTabIdx]
    if tab == nil or tab._items == nil then
        return
    end
    local found = false
    local foundPath
    forEachEntry(tab._items, {}, function(entry, path)
        if entry.id == state.selectedId then
            foundPath = {}
            for k, v in ipairs(path) do
                foundPath[k] = v
            end
            found = true
            return true
        end
        return false
    end)
    if not found then
        return
    end
    handler._level = #foundPath
    handler._indices = {}
    for l, idx in ipairs(foundPath) do
        handler._indices[l] = idx
    end
end

-- Shared navigability / activability for Entry leaves. Mirrors BaseMenuItems'
-- Choice behavior: no _control, so navigability is gated only by an optional
-- visibility control. Activatable implies navigable.
local function entryIsNavigable(self)
    if self._visibilityControl ~= nil and self._visibilityControl:IsHidden() then
        return false
    end
    return true
end

local function entryIsActivatable(self)
    return self:isNavigable()
end

-- Wrap an engine global that mutates picker-source state (e.g.
-- SetupFileButtonList, SortAndDisplayListings, RefreshMods, RefreshDLC) so
-- our installed handler's items are rebuilt on every invocation. Each
-- caller passes the captured original function, a getHandler closure that
-- yields the live handler reference (or nil before the install call has
-- returned), a rebuilder that produces the fresh picker items, and the
-- 1-based tabIndex to write into (nil for non-tabbed handlers). The
-- handler-nil guard covers the pre-install invocation that several base
-- ShowHide paths trigger.
function PickerReader.wrapRebuild(baseFn, getHandler, rebuilder, tabIndex)
    return function(...)
        baseFn(...)
        local h = getHandler()
        if h == nil then
            return
        end
        h.setItems(rebuilder(), tabIndex)
    end
end

-- Create a PickerReader session. Returns a table with two fields:
--   Entry(spec) - factory for leaf items that drive cross-tab moves
--   install(ContextPtr, config) - wraps BaseMenu.install with a two-tab spec
-- Call Entry() to build picker items; then hand the items to install via
-- config.pickerItems. The session closes over its own state (selectedId,
-- tab indices) so Entry closures written before install know which session
-- they belong to.
function PickerReader.create()
    local state = {
        selectedId = nil,
        pickerTabIdx = 1,
        readerTabIdx = 2,
        -- Wired by install() so Entry:activate can call handler methods.
        handler = nil,
    }
    local session = {}

    -- Shared entry-activation path. Enter on a picker Entry and Ctrl+Up/Down
    -- on the reader tab both go through here. They differ only in whether an
    -- activation sound plays: Enter is a deliberate pick, Ctrl+arrows are
    -- navigation within an open article. On success, switchToTab(force=true)
    -- re-enters the reader tab, firing the reader tab's nameFn (article
    -- title) + first-item announcement.
    local function activateEntry(entry, menu, playSound)
        if playSound then
            Events.AudioPlay2DSound("AS2D_IF_SELECT")
        end
        state.selectedId = entry.id
        local ok, result = pcall(entry._buildReader, menu, entry.id)
        if not ok then
            Log.error(
                "PickerReader '"
                    .. tostring(menu.name)
                    .. "' buildReader for id '"
                    .. tostring(entry.id)
                    .. "' failed: "
                    .. tostring(result)
            )
            return false
        end
        local readerItems = result and result.items
        local drillLevel = result and result.autoDrillToLevel
        if type(readerItems) ~= "table" or #readerItems == 0 then
            SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_PICKER_READER_EMPTY"))
            return false
        end
        menu.setItems(readerItems, state.readerTabIdx)
        menu.tabs[state.readerTabIdx].autoDrillToLevel = drillLevel or 1
        menu.switchToTab(state.readerTabIdx)
        return true
    end

    -- Walk the picker tree into a flat list of Entry refs in display order.
    -- Used by reader-tab Ctrl+Up/Down to find the adjacent article. Built on
    -- demand (not cached) because category Groups carry cached=false and may
    -- rebuild child entries between invocations — the ids stay stable but
    -- the table refs don't, so a cached flat list would go stale.
    local function flattenEntries(pickerItems)
        local flat = {}
        forEachEntry(pickerItems, {}, function(entry)
            flat[#flat + 1] = entry
            return false
        end)
        return flat
    end

    -- Resolve the label for a given selectedId by walking the picker. Used
    -- by the reader tab's nameFn to announce the article title in place of
    -- the static "Content" tab name. Returns empty string on miss so switchTab
    -- speaks nothing for the tab name.
    local function labelForId(id)
        if id == nil then
            return ""
        end
        local handler = state.handler
        if handler == nil or handler.tabs == nil then
            return ""
        end
        local pickerTab = handler.tabs[state.pickerTabIdx]
        if pickerTab == nil or pickerTab._items == nil then
            return ""
        end
        local found = ""
        forEachEntry(pickerTab._items, {}, function(entry)
            if entry.id == id then
                found = BaseMenuItems.labelOf(entry) or ""
                return true
            end
            return false
        end)
        return found
    end

    -- Navigate to the Entry adjacent to the currently-selected article in
    -- the picker's flat display order. Step is -1 (prev) or +1 (next). At
    -- boundaries silently no-ops (no wrap, per spec). If no article is
    -- currently selected this is also a no-op.
    local function navigateAdjacent(menu, step)
        local handler = state.handler
        if handler == nil or handler.tabs == nil then
            return
        end
        local pickerTab = handler.tabs[state.pickerTabIdx]
        if pickerTab == nil or pickerTab._items == nil then
            return
        end
        local flat = flattenEntries(pickerTab._items)
        local currentIdx
        for i, entry in ipairs(flat) do
            if entry.id == state.selectedId then
                currentIdx = i
                break
            end
        end
        if currentIdx == nil then
            return
        end
        local targetIdx = currentIdx + step
        if targetIdx < 1 or targetIdx > #flat then
            return
        end
        activateEntry(flat[targetIdx], menu, false)
    end

    function session.Entry(spec)
        Log.check(type(spec) == "table", "PickerReader.Entry requires a spec table")
        Log.check(type(spec.id) == "string" and spec.id ~= "", "PickerReader.Entry.id required (non-empty string)")
        Log.check(
            type(spec.textKey) == "string" or type(spec.labelText) == "string" or type(spec.labelFn) == "function",
            "PickerReader.Entry needs textKey, labelText, or labelFn"
        )
        Log.check(
            spec.tooltipFn == nil or type(spec.tooltipFn) == "function",
            "PickerReader.Entry.tooltipFn must be a function if provided"
        )
        Log.check(type(spec.buildReader) == "function", "PickerReader.Entry.buildReader required (fn(handler, id))")
        local item = {
            kind = "entry",
            id = spec.id,
            focusKey = spec.focusKey or spec.id,
            textKey = spec.textKey,
            labelText = spec.labelText,
            labelFn = spec.labelFn,
            tooltipKey = spec.tooltipKey,
            tooltipText = spec.tooltipText,
            tooltipFn = spec.tooltipFn,
            -- Optional explicit Alt+Up/Down section list, same contract as a
            -- BaseMenu item's sectionsFn: a multi-fragment picker row (the
            -- Vassalage civ entry) hands the reviewer its discrete pieces so
            -- the joined label isn't one atomic section. The picker tab is a
            -- BaseMenu, so landingSpeak seats whatever announce returns.
            sectionsFn = spec.sectionsFn,
            _buildReader = spec.buildReader,
        }
        if spec.visibilityControl ~= nil then
            item._visibilityControl = spec.visibilityControl
        elseif spec.visibilityControlName ~= nil then
            item.visibilityControlName = spec.visibilityControlName
            item._visibilityControl = Controls[spec.visibilityControlName]
            if item._visibilityControl == nil then
                Log.warn("PickerReader.Entry: missing visibility control '" .. spec.visibilityControlName .. "'")
            end
        end
        item.isNavigable = entryIsNavigable
        item.isActivatable = entryIsActivatable
        function item:announce(menu)
            local label = BaseMenuItems.labelOf(self)
            local tooltip = BaseMenuItems.tooltipOf(self)
            local text = BaseMenuItems.appendTooltip(label, tooltip)
            local sections
            if self.sectionsFn ~= nil then
                local ok, s = pcall(self.sectionsFn)
                if ok and type(s) == "table" then
                    sections = s
                elseif not ok then
                    Log.error("PickerReader.Entry sectionsFn failed: " .. tostring(s))
                end
            end
            if sections == nil then
                sections = BaseMenuItems.buildSections({ label }, false, tooltip)
            end
            return text, sections
        end
        function item:activate(menu)
            activateEntry(self, menu, true)
        end
        function item:adjust(menu, dir, big) end
        return item
    end

    function session.install(ContextPtr, config)
        Log.check(type(config) == "table", "PickerReader.install requires a config table")
        Log.check(type(config.name) == "string" and config.name ~= "", "config.name required")
        Log.check(type(config.displayName) == "string" and config.displayName ~= "", "config.displayName required")
        Log.check(type(config.pickerTabName) == "string", "config.pickerTabName (TXT_KEY) required")
        Log.check(type(config.readerTabName) == "string", "config.readerTabName (TXT_KEY) required")
        Log.check(
            type(config.pickerItems) == "table" and #config.pickerItems > 0,
            "config.pickerItems required (non-empty array)"
        )

        local emptyReaderText = config.emptyReaderText
            or Text.format("TXT_KEY_CIVVACCESS_PICKER_READER_NO_SELECTION", Text.key(config.pickerTabName))

        -- Reader tab opens with a single informational Text item so first
        -- Tab-over before any selection reads something sensible rather
        -- than speaking into an empty list.
        local readerPlaceholder = {
            BaseMenuItems.Text({ labelText = emptyReaderText }),
        }

        local bmSpec = {
            name = config.name,
            displayName = config.displayName,
            preamble = config.preamble,
            priorShowHide = config.priorShowHide,
            priorInput = config.priorInput,
            deferActivate = config.deferActivate,
            shouldActivate = config.shouldActivate,
            onShow = config.onShow,
            helpExtras = config.helpExtras,
            tabs = {
                {
                    name = config.pickerTabName,
                    items = config.pickerItems,
                    onActivate = function(handler)
                        restorePickerCursor(handler, state, state.pickerTabIdx)
                    end,
                    -- Optional cross-hierarchy search corpus. When a caller
                    -- (Civilopedia) needs typing to search a flat view of
                    -- all leaf Entries rather than the current drill level,
                    -- they supply pickerBuildSearchable(handler) returning
                    -- a searchable. The override's moveTo is responsible
                    -- for teleporting handler._level / _indices to the
                    -- target's path in the picker tree and announcing.
                    buildSearchable = config.pickerBuildSearchable,
                },
                {
                    name = config.readerTabName,
                    items = readerPlaceholder,
                    -- Replace the static "Content" tab-name announcement
                    -- with the currently-selected article's label. Empty
                    -- on initial state so switchTab speaks only the
                    -- placeholder item and not a redundant tab name.
                    nameFn = function()
                        return labelForId(state.selectedId)
                    end,
                    -- Ctrl+Up / Ctrl+Down on the reader: move to the
                    -- prev/next Entry in the picker's flat display order
                    -- (no wrap). The shared activateEntry path re-enters
                    -- the reader tab and announces the new article title
                    -- (via nameFn) + first content element.
                    onCtrlUp = function(h)
                        navigateAdjacent(h, -1)
                    end,
                    onCtrlDown = function(h)
                        navigateAdjacent(h, 1)
                    end,
                    -- Alt+Left / Alt+Right: caller-provided. Used by
                    -- Civilopedia to walk the base pedia's article-history
                    -- list. Scoped to the reader tab only so the picker
                    -- tab's tree browsing isn't confused by back/forward
                    -- semantics that don't apply there.
                    onAltLeft = config.readerOnAltLeft,
                    onAltRight = config.readerOnAltRight,
                    -- Optional readerOnActivate hook: runs after the reader
                    -- cursor resets to the first item and before the
                    -- landing announcement, so a caller can seat the cursor
                    -- elsewhere (Civilopedia's history back / forward
                    -- restoring a remembered position).
                    onActivate = config.readerOnActivate,
                },
            },
            onEscape = function(handler)
                -- Esc on reader tab -> back to picker (landing on the
                -- selected entry). Esc on picker tab -> fall through, the
                -- screen closes.
                --
                -- Optional readerEscapeQuickClose hook: when defined and
                -- it returns true, Esc on the reader tab skips the bounce
                -- and falls through to priorInput so the screen closes
                -- outright. Civilopedia uses this to one-press-close when
                -- the user opened the pedia to a specific article (via
                -- Ctrl+I, cursor pedia, hyperlink, etc.) and has not yet
                -- switched tabs or navigated to a different article.
                if handler._tabIndex == state.readerTabIdx then
                    if type(config.readerEscapeQuickClose) == "function" then
                        local ok, quickClose = Log.tryCall(
                            "PickerReader '" .. handler.name .. "' readerEscapeQuickClose",
                            config.readerEscapeQuickClose,
                            handler
                        )
                        if ok and quickClose then
                            return false
                        end
                    end
                    handler.switchToTab(state.pickerTabIdx)
                    return true
                end
                -- Optional pickerEscape hook: consulted for Esc on the picker
                -- tab before the screen-close fallthrough. Return true to
                -- consume (screen stays open). Civilopedia uses this to clear
                -- an active search filter instead of closing the pedia.
                if type(config.pickerEscape) == "function" then
                    local ok, consumed =
                        Log.tryCall("PickerReader '" .. handler.name .. "' pickerEscape", config.pickerEscape, handler)
                    if ok and consumed then
                        return true
                    end
                end
                return false
            end,
        }

        local handler = BaseMenu.install(ContextPtr, bmSpec)
        state.handler = handler

        -- Exposed so in-reader navigations (Civilopedia's follow-link path)
        -- can update the stored selection without touching internal state.
        -- Shift+Tab back to the picker then lands on the just-navigated-to
        -- Entry rather than the one the user originally opened from.
        function handler.setPickerReaderSelection(id)
            if type(id) ~= "string" or id == "" then
                return
            end
            state.selectedId = id
        end

        -- Rebuild the reader tab in place from the current selection, so a
        -- write action performed behind an already-open article (enable /
        -- disable a mod, update, etc.) is reflected without the user
        -- bouncing back to the picker and re-opening the entry. No-op
        -- before any article has been opened or if its Entry has since
        -- vanished from the picker. When this handler is the one on screen
        -- with the reader tab showing, the cursor item is re-announced so
        -- the user hears the post-action state; when a confirmation sub
        -- sits on top, the announcement is left to the sub's own pop (the
        -- reactivated handler's onActivate re-speaks the refreshed cursor).
        function handler.refreshReader()
            if state.selectedId == nil then
                return
            end
            local pickerTab = handler.tabs[state.pickerTabIdx]
            if pickerTab == nil or pickerTab._items == nil then
                return
            end
            local entry
            forEachEntry(pickerTab._items, {}, function(e)
                if e.id == state.selectedId then
                    entry = e
                    return true
                end
                return false
            end)
            if entry == nil then
                return
            end
            local ok, result = pcall(entry._buildReader, handler, state.selectedId)
            if not ok then
                Log.error(
                    "PickerReader '"
                        .. tostring(handler.name)
                        .. "' refreshReader buildReader for id '"
                        .. tostring(state.selectedId)
                        .. "' failed: "
                        .. tostring(result)
                )
                return
            end
            local items = result and result.items
            -- Empty rebuild (row deleted under us) leaves the reader as-is;
            -- callers that want a "deleted" message set it themselves.
            if type(items) ~= "table" or #items == 0 then
                return
            end
            -- setItems keeps a keyed reader row focused (and speaks a moved
            -- landing itself); the re-speak below covers the in-place value
            -- change on the focused row. currentItem reads the full drill
            -- path, which setItems can now preserve.
            handler.setItems(items, state.readerTabIdx)
            if HandlerStack.active() == handler and handler._tabIndex == state.readerTabIdx then
                local current = handler.currentItem()
                if current ~= nil then
                    SpeechPipeline.speak(current:announce(handler))
                end
            end
        end

        return handler
    end

    return session
end

return PickerReader
