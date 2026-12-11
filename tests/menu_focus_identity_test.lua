-- BaseMenu focus identity across setItems rebuilds: a focusKey on an item
-- keeps the cursor on that item (and at the same drill depth) when the list
-- is rebuilt; a vanished key lands on the nearest surviving neighbour and
-- speaks it; a controlName stands in for a missing focusKey; items with
-- neither keep their offset from the nearest identified row.
local T = require("support")
local Setup = require("menu_test_setup")
local M = {}

local speaks = Setup.speaks
local clearArr = Setup.clearArr

local function setup()
    Setup.fresh()
    Setup.populateControls({})
end

local function row(label, key)
    return BaseMenuItems.Text({ labelText = label, focusKey = key })
end

local function rows(labels)
    local out = {}
    for _, l in ipairs(labels) do
        out[#out + 1] = row(l, l)
    end
    return out
end

local function group(label, key, children)
    return BaseMenuItems.Group({ labelText = label, focusKey = key, items = children })
end

local function focusedLabel(h)
    return h.currentItem().labelText
end

local function openMenu(items)
    local h = BaseMenu.create({ name = "T", displayName = "Screen", items = items })
    HandlerStack.push(h)
    clearArr(speaks)
    return h
end

function M.test_found_key_follows_item_when_row_inserted_above()
    setup()
    local h = openMenu(rows({ "Archer", "Warrior", "Settler" }))
    h.setIndex(2)
    h.setItems(rows({ "Scout", "Archer", "Warrior", "Settler" }))
    T.eq(h._indices[1], 3, "cursor followed Warrior to its new index")
    T.eq(focusedLabel(h), "Warrior")
    T.eq(#speaks, 0, "surviving focus is silent")
end

function M.test_gone_key_lands_on_following_neighbour_and_speaks()
    setup()
    local h = openMenu(rows({ "Archer", "Warrior", "Settler" }))
    h.setIndex(2)
    h.setItems(rows({ "Archer", "Settler" }))
    T.eq(focusedLabel(h), "Settler", "next old sibling wins the distance tie")
    T.eq(#speaks, 1)
    T.eq(speaks[1].text, "Settler")
    T.falsy(speaks[1].interrupt, "moved focus queues behind any confirmation")
end

function M.test_gone_key_falls_back_to_preceding_neighbour_at_end()
    setup()
    local h = openMenu(rows({ "Archer", "Warrior", "Settler" }))
    h.setIndex(3)
    h.setItems(rows({ "Archer", "Warrior" }))
    T.eq(focusedLabel(h), "Warrior")
    T.eq(speaks[1].text, "Warrior")
end

function M.test_gone_key_with_no_survivor_clamps_to_last()
    setup()
    local h = openMenu(rows({ "Archer", "Warrior", "Settler" }))
    h.setIndex(3)
    h.setItems(rows({ "Galley", "Trireme" }))
    T.eq(focusedLabel(h), "Trireme", "past-end position lands on the last row")
end

function M.test_nested_group_path_survives_reorder()
    setup()
    local function build(order)
        local byName = {
            Rome = group("Rome", "city:1", rows({ "Granary", "Library", "Walls" })),
            Antium = group("Antium", "city:2", rows({ "Monument", "Shrine" })),
        }
        local out = {}
        for _, n in ipairs(order) do
            out[#out + 1] = byName[n]
        end
        return out
    end
    local h = openMenu(build({ "Antium", "Rome" }))
    h._indices = { 2, 2 }
    h._level = 2
    T.eq(focusedLabel(h), "Library")
    h.setItems(build({ "Rome", "Antium" }))
    T.eq(h._level, 2, "drill depth kept")
    T.eq(h._indices[1], 1, "parent group re-found by key")
    T.eq(focusedLabel(h), "Library")
    T.eq(#speaks, 0)
end

function M.test_nested_gone_child_lands_on_sibling_inside_group()
    setup()
    local h = openMenu({ group("Rome", "city:1", rows({ "Granary", "Library", "Walls" })) })
    h._indices = { 1, 2 }
    h._level = 2
    h.setItems({ group("Rome", "city:1", rows({ "Granary", "Walls" })) })
    T.eq(h._level, 2, "stays inside the group")
    T.eq(focusedLabel(h), "Walls")
    T.eq(speaks[1].text, "Walls")
end

function M.test_nested_gone_group_drops_to_neighbour_at_level_one()
    setup()
    local h = openMenu({
        group("Rome", "city:1", rows({ "Granary" })),
        group("Antium", "city:2", rows({ "Shrine" })),
    })
    h._indices = { 1, 1 }
    h._level = 2
    h.setItems({ group("Antium", "city:2", rows({ "Shrine" })) })
    T.eq(h._level, 1, "depth below a lost level is dropped")
    T.eq(focusedLabel(h), "Antium")
end

function M.test_keyless_items_keep_position_and_reset_depth()
    setup()
    local function g()
        return BaseMenuItems.Group({ labelText = "G", items = { row("x"), row("y") } })
    end
    local h = openMenu({ row("a"), g() })
    h._indices = { 2, 2 }
    h._level = 2
    h.setItems({ row("b"), g(), row("c") })
    T.eq(h._level, 1, "keyless path resets to level 1")
    T.eq(h._indices[1], 2, "same position kept")
    T.eq(#speaks, 0, "keyless rebuild is silent")
end

function M.test_moved_focus_silent_when_menu_not_on_top()
    setup()
    local h = openMenu(rows({ "Archer", "Warrior", "Settler" }))
    h.setIndex(2)
    HandlerStack.push({ name = "cover", bindings = {}, helpEntries = {} })
    clearArr(speaks)
    h.setItems(rows({ "Archer", "Settler" }))
    T.eq(focusedLabel(h), "Settler", "cursor still moves")
    T.eq(#speaks, 0, "covered menu does not speak")
end

function M.test_fresh_option_lands_on_first_item_silently()
    setup()
    local h = openMenu(rows({ "Archer", "Warrior", "Settler" }))
    h.setIndex(3)
    h.setItems({
        BaseMenuItems.Text({
            labelText = "hidden",
            visibilityControl = {
                IsHidden = function()
                    return true
                end,
            },
        }),
        row("Gold", "gold"),
        row("Unit", "unit"),
    }, nil, { fresh = true })
    T.eq(focusedLabel(h), "Gold", "first navigable item")
    T.eq(#speaks, 0)
end

function M.test_silent_option_suppresses_moved_focus_speech()
    setup()
    local h = openMenu(rows({ "Archer", "Warrior", "Settler" }))
    h.setIndex(2)
    h.setItems(rows({ "Archer", "Settler" }), nil, { silent = true })
    T.eq(focusedLabel(h), "Settler", "focus still moves to the neighbour")
    T.eq(#speaks, 0)
end

-- A fixed control below keyed rows (Load Game's Autosaves checkbox under the
-- save list) is identified by its controlName: toggling it changes how many
-- rows sit above it, and focus must stay on it.
function M.test_control_name_identifies_keyless_control_item()
    setup()
    local auto = Polyfill.makeCheckBox()
    Setup.populateControls({ AutoCheck = auto })
    local function build(saves)
        local items = rows(saves)
        items[#items + 1] = BaseMenuItems.Checkbox({ controlName = "AutoCheck", labelText = "Autosaves" })
        return items
    end
    local h = openMenu(build({ "Rome", "Athens" }))
    h.setIndex(3)
    h.setItems(build({ "Rome", "AutoSave_1", "AutoSave_2", "Athens" }))
    T.eq(focusedLabel(h), "Autosaves")
    T.eq(#speaks, 0)
end

-- A row with no identity at all keeps its offset from the nearest identified
-- row above it, not its absolute index.
function M.test_keyless_item_keeps_offset_from_keyed_anchor()
    setup()
    local function build(names)
        local items = rows(names)
        items[#items + 1] = row("Footer")
        items[#items + 1] = row("Tail")
        return items
    end
    local h = openMenu(build({ "Archer", "Warrior" }))
    h.setIndex(4)
    h.setItems(build({ "Scout", "Archer", "Warrior" }))
    T.eq(focusedLabel(h), "Tail", "moved down with the rows above it")
    T.eq(#speaks, 0, "keyless placement stays silent")
end

-- A row labelled by a fixed textKey follows that key; a textKey shared by
-- two rows is no identity at all, so neither can claim the other's place.
function M.test_textKey_identity_only_when_unique()
    setup()
    local function fixed(key)
        return BaseMenuItems.Text({ textKey = key })
    end
    local h = openMenu({ row("Rome", "Rome"), fixed("TXT_KEY_DELETE") })
    h.setIndex(2)
    h.setItems({ row("Rome", "Rome"), row("Athens", "Athens"), fixed("TXT_KEY_DELETE") })
    T.eq(h.currentItem().textKey, "TXT_KEY_DELETE", "unique textKey followed")

    -- Focus on the second "empty" row; a label match would grab the first.
    h = openMenu({ fixed("TXT_KEY_EMPTY"), row("Rome", "Rome"), fixed("TXT_KEY_EMPTY") })
    h.setIndex(3)
    h.setItems({ fixed("TXT_KEY_EMPTY"), row("Scout", "Scout"), row("Rome", "Rome"), fixed("TXT_KEY_EMPTY") })
    T.eq(h._indices[1], 4, "duplicate textKey placed by offset from Rome")
end

-- Deleting a save from its details tab returns to the picker on the deleted
-- save's neighbour, spoken after the deletion message.
function M.test_delete_returns_to_picker_on_neighbour()
    setup()
    dofile("src/dlc/UI/Shared/CivVAccess_SavedGameShared.lua")
    local function entry(name)
        return BaseMenuItems.Text({ labelText = name, focusKey = SavedGameShared.fileKey(name) })
    end
    local function picker(names)
        local items = { BaseMenuItems.Text({ labelText = "Save name" }) }
        for _, n in ipairs(names) do
            items[#items + 1] = entry(n)
        end
        return items
    end
    local h = BaseMenu.create({
        name = "Save",
        displayName = "Save",
        tabs = {
            { name = "TAB_SAVES", items = picker({ "Alpha", "DevTest1", "Gustavus" }) },
            { name = "TAB_DETAILS", items = { row("DevTest1 details") } },
        },
    })
    HandlerStack.push(h)
    h.switchToTab(2)
    local subName = "Save/DeleteConfirm"
    HandlerStack.push(BaseMenu.create({ name = subName, displayName = "Delete?", items = { row("Yes") } }))
    clearArr(speaks)
    SavedGameShared.deleteAndReturnToPicker(h, subName, "DevTest1", function()
        h.setItems(picker({ "Alpha", "Gustavus" }), 1)
    end, { deletedTextKey = "TXT_KEY_CIVVACCESS_SAVE_DELETED" })
    -- The picker's re-read is held a couple of frames.
    TickPump.tick()
    TickPump.tick()
    T.eq(h._tabIndex, 1, "back on the picker")
    T.eq(focusedLabel(h), "Gustavus", "deleted save's following neighbour")
    T.eq(speaks[#speaks].text, "Gustavus")
    T.falsy(speaks[#speaks].interrupt, "neighbour follows the deletion message")
end

-- A group whose children are re-read live (uncached itemsFn) can lose the
-- focused row before the rebuild captures the cursor: opening a policy
-- branch drops its "open" row as soon as the game applies it. The row the
-- player last heard still counts as lost, and the rebuild speaks the row
-- that slid into its place.
function M.test_live_group_row_gone_before_rebuild_is_spoken()
    setup()
    local opened = false
    local function build()
        return {
            BaseMenuItems.Group({
                labelText = "Tradition",
                focusKey = "tradition",
                cached = false,
                itemsFn = function()
                    local kids = {}
                    if not opened then
                        kids[#kids + 1] = row("Open Tradition", "open")
                    end
                    kids[#kids + 1] = row("Aristocracy", "aristocracy")
                    kids[#kids + 1] = row("Legalism", "legalism")
                    return kids
                end,
            }),
        }
    end
    local h = openMenu(build())
    InputRouter.dispatch(Keys.VK_RIGHT, 0, 256)
    T.eq(focusedLabel(h), "Open Tradition")
    clearArr(speaks)
    opened = true
    h.setItems(build())
    T.eq(h._level, 2)
    T.eq(focusedLabel(h), "Aristocracy")
    T.eq(speaks[#speaks].text, "Aristocracy")
end

-- An edit commit whose rebuild removes the edited row (a trade amount set to
-- 0): the committed value is spoken first, then the row focus landed on,
-- queued behind it.
function M.test_edit_commit_speaks_value_before_landing()
    setup()
    local now = 0
    SpeechPipeline._timeSource = function()
        return now
    end
    local eb = Polyfill.makeEditBox({ text = "5" })
    Setup.populateControls({ Amount = eb })
    local h
    local function build(withAmount)
        local items = {}
        if withAmount then
            items[#items + 1] = BaseMenuItems.Textfield({
                controlName = "Amount",
                labelText = "Gold",
                focusKey = "gold",
                priorCallback = function(text)
                    if text == "0" then
                        h.setItems(build(false))
                    end
                end,
            })
        end
        items[#items + 1] = row("Embassy", "embassy")
        return items
    end
    h = openMenu(build(true))
    InputRouter.dispatch(Keys.VK_RETURN, 0, 256)
    eb:SetText("0")
    now = now + 1
    clearArr(speaks)
    InputRouter.dispatch(Keys.VK_RETURN, 0, 256)
    -- The re-exposed menu's landing is held a couple of frames.
    TickPump.tick()
    TickPump.tick()
    T.eq(focusedLabel(h), "Embassy")
    T.eq(speaks[1].text, "0", "committed value first")
    T.truthy(speaks[1].interrupt)
    T.eq(speaks[#speaks].text, "Embassy", "landing last")
    T.falsy(speaks[#speaks].interrupt, "landing queues behind the value")
end

-- Edit mode hides the box for a tick when an edit ends, to drop the engine's
-- keyboard focus. The menu re-exposed at that moment must land back on the
-- field, not step past the hidden box onto the next row.
local function editMenu(eb, prior, hideWhileIdle)
    Setup.populateControls({ NameBox = eb })
    return openMenu({
        BaseMenuItems.Textfield({
            controlName = "NameBox",
            labelText = "Save name",
            priorCallback = prior,
            hideWhileIdle = hideWhileIdle,
        }),
        row("Save", "save"),
    })
end

function M.test_edit_commit_lands_back_on_the_field()
    setup()
    local eb = Polyfill.makeEditBox({ text = "a" })
    local h = editMenu(eb, function() end)
    InputRouter.dispatch(Keys.VK_RETURN, 0, 256)
    eb:SetText("x")
    InputRouter.dispatch(Keys.VK_RETURN, 0, 256)
    T.eq(h.currentItem().controlName, "NameBox", "still on the field while its box is hidden")
    TickPump.tick()
    T.falsy(eb:IsHidden(), "box shown again a tick later")
    T.eq(h.currentItem().controlName, "NameBox")
end

-- Esc restores the text a tick later; rewriting it can give the box focus
-- back, so the focus release runs again after the restore, and the screen's
-- validator hears the restored value (enter flag false).
function M.test_edit_escape_releases_focus_after_restore()
    setup()
    local eb = Polyfill.makeEditBox({ text = "x" })
    local log = {}
    local setHide, setText = eb.SetHide, eb.SetText
    function eb:SetHide(v)
        log[#log + 1] = v and "hide" or "show"
        setHide(self, v)
    end
    function eb:SetText(t)
        log[#log + 1] = "text:" .. tostring(t)
        setText(self, t)
    end
    local heard = {}
    local h = editMenu(eb, function(text, _, isEnter)
        heard[#heard + 1] = { text = text, isEnter = isEnter }
    end)
    InputRouter.dispatch(Keys.VK_RETURN, 0, 256)
    eb:SetText("zz")
    for k in pairs(log) do
        log[k] = nil
    end
    InputRouter.dispatch(Keys.VK_ESCAPE, 0, 256)
    T.eq(h.currentItem().controlName, "NameBox")
    TickPump.tick()
    T.eq(eb:GetText(), "x", "text restored")
    T.truthy(eb:IsHidden(), "box hidden again after the restore")
    T.eq(log[#log], "hide", "the restore is followed by a focus release")
    T.eq(heard[#heard].text, "x", "validator hears the restored text")
    T.falsy(heard[#heard].isEnter)
    TickPump.tick()
    T.falsy(eb:IsHidden(), "shown once the last release has had its tick")
    T.eq(h.currentItem().controlName, "NameBox")
end

-- After Esc the field is read again once the restore has run, so the last
-- thing said is the restored value, not the text typed before Esc.
function M.test_edit_escape_reads_the_restored_value_last()
    setup()
    local now = 0
    SpeechPipeline._timeSource = function()
        return now
    end
    local eb = Polyfill.makeEditBox({ text = "x" })
    editMenu(eb, function() end)
    InputRouter.dispatch(Keys.VK_RETURN, 0, 256)
    eb:SetText("zz")
    now = now + 1
    clearArr(speaks)
    InputRouter.dispatch(Keys.VK_ESCAPE, 0, 256)
    TickPump.tick()
    TickPump.tick()
    TickPump.tick()
    T.truthy(speaks[#speaks].text:find("x$"), "last line reads the restored text: " .. speaks[#speaks].text)
    for _, sp in ipairs(speaks) do
        T.falsy(sp.text:find("zz"), "the pre-restore text is never spoken: " .. sp.text)
    end
end

-- A hideWhileIdle box is shown only while edit mode owns it, and the field
-- stays reachable while its box is hidden.
function M.test_hide_while_idle_box_shown_only_while_editing()
    setup()
    local eb = Polyfill.makeEditBox({ text = "x" })
    local h = editMenu(eb, function() end, true)
    InputRouter.dispatch(Keys.VK_RETURN, 0, 256)
    TickPump.tick()
    T.falsy(eb:IsHidden(), "shown for the edit")
    InputRouter.dispatch(Keys.VK_ESCAPE, 0, 256)
    for _ = 1, 4 do
        TickPump.tick()
    end
    T.truthy(eb:IsHidden(), "stays hidden after the edit")
    T.eq(h.currentItem().controlName, "NameBox")
    InputRouter.dispatch(Keys.VK_DOWN, 0, 256)
    InputRouter.dispatch(Keys.VK_UP, 0, 256)
    T.eq(h.currentItem().controlName, "NameBox", "field still reachable while hidden")
end

return M
