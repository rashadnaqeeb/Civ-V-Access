-- Every binding names its ? help line or opts out with help = false.
-- Builds handlers through their production factories (no hand-built
-- stand-ins) and asserts HandlerStack.bindingsMissingHelp finds nothing,
-- so a key added without a help decision fails here rather than going
-- silently missing from the help overlay.

local T = require("support")
local M = {}

local function loadShared()
    dofile("src/dlc/UI/Shared/CivVAccess_HandlerStack.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_TickPump.lua")
    TickPump._reset()
    dofile("src/dlc/UI/Shared/CivVAccess_TextFilter.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_SpeechPipeline.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_Text.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_TypeAheadSearch.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_BaseMenuItems.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_BaseMenuHelp.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_BaseMenuTabs.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_BaseMenuCore.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_BaseMenuEditMode.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_BaseMenuNumberEntry.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_BaseTableCore.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_TabbedShell.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_EditCapture.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_Help.lua")
    HandlerStack._reset()
end

local function describe(b)
    return "key=" .. tostring(b.key) .. " mods=" .. tostring(b.mods)
end

local function assertAllHaveHelp(handler, what)
    T.truthy(type(handler.bindings) == "table" and #handler.bindings > 0, what .. " has bindings")
    for _, b in ipairs(HandlerStack.bindingsMissingHelp(handler)) do
        T.truthy(false, what .. ": binding " .. describe(b) .. " has no help line and no help = false")
    end
end

-- Within one handler the first binding for a chord wins and later ones are
-- dead, so a duplicate means a shadowed key (and, since the bindings order is
-- the help order, an order change that silently moved dispatch).
local function assertNoDuplicateChords(handler, what)
    local seen = {}
    for _, b in ipairs(handler.bindings) do
        if b.key ~= nil then
            local id = tostring(b.key) .. "/" .. tostring(b.mods or 0)
            T.falsy(seen[id], what .. ": chord bound twice, " .. describe(b))
            seen[id] = true
        end
    end
end

local function textItem()
    return BaseMenuItems.Text({ labelText = "x" })
end

function M.test_basemenu_bindings_all_carry_help()
    loadShared()
    local plain = BaseMenu.create({ name = "Plain", displayName = "Plain", items = { textItem() } })
    assertAllHaveHelp(plain, "BaseMenu")
    assertNoDuplicateChords(plain, "BaseMenu")
    local full = BaseMenu.create({
        name = "Full",
        displayName = "Full",
        tabs = {
            { name = "TXT_KEY_A", items = { textItem() } },
            { name = "TXT_KEY_B", items = { textItem() } },
        },
        escapePops = true,
    })
    assertAllHaveHelp(full, "BaseMenu with tabs and escapePops")
    assertNoDuplicateChords(full, "BaseMenu with tabs and escapePops")
end

function M.test_basetable_bindings_all_carry_help()
    loadShared()
    local tbl = BaseTable.create({
        tabName = "TXT_KEY_T",
        columns = {
            {
                name = "TXT_KEY_C",
                getCell = function()
                    return "v"
                end,
                pediaName = function()
                    return "p"
                end,
            },
        },
        rebuildRows = function()
            return { {} }
        end,
        rowLabel = function()
            return "r"
        end,
    })
    assertAllHaveHelp(tbl, "BaseTable")
    assertNoDuplicateChords(tbl, "BaseTable")
end

function M.test_tabbed_shell_bindings_all_carry_help()
    loadShared()
    local shell = TabbedShell.create({
        name = "Shell",
        displayName = "Shell",
        tabs = {
            TabbedShell.menuTab({ tabName = "TXT_KEY_A", menuSpec = { items = { textItem() } } }),
        },
    })
    assertAllHaveHelp(shell, "TabbedShell")
end

function M.test_help_overlay_bindings_all_carry_help()
    loadShared()
    Help.open()
    local help = HandlerStack.active()
    T.eq(help.name, "Help")
    assertAllHaveHelp(help, "Help")
end

function M.test_number_entry_bindings_all_carry_help()
    loadShared()
    BaseMenuNumberEntry.push({ promptLabel = "n", onCommit = function() end })
    assertAllHaveHelp(HandlerStack.active(), "NumberEntry")
end

function M.test_edit_capture_bindings_all_carry_help()
    loadShared()
    local control = {
        ClearString = function() end,
        SetText = function() end,
        GetText = function()
            return ""
        end,
        SetHide = function() end,
        TakeFocus = function() end,
        RegisterCallback = function() end,
    }
    EditCapture.open({ name = "Capture", control = control, onCommit = function() end })
    assertAllHaveHelp(HandlerStack.active(), "EditCapture")
end

return M
