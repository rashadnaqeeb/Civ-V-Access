-- Shared help lines for the BaseMenu container and the screens built on it.
-- Each is a {keyLabel, description} TXT_KEY pair that BaseMenu.create (and
-- BaseTable, TabbedShell, the edit / number-entry subs) attaches to its
-- bindings; see the bindings field in CivVAccess_HandlerStack.lua's header.
-- Direction-paired bindings share one line ("Up/Down") so help lists the
-- pair once and HandlerStack.collectHelpEntries can drop equivalent lines
-- from stacked handlers.

BaseMenuHelp = {}

BaseMenuHelp.SEARCH =
    { keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_AZ09", description = "TXT_KEY_CIVVACCESS_HELP_DESC_SEARCH" }
BaseMenuHelp.NAV_ITEMS = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_UP_DOWN",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_NAV_ITEMS",
}
BaseMenuHelp.REVIEW_SECTIONS = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_ALT_UP_DOWN",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_REVIEW_SECTIONS",
}
BaseMenuHelp.REVIEW_FIRST_LAST = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_ALT_HOME_END",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_REVIEW_FIRST_LAST",
}
BaseMenuHelp.JUMP_FIRST_LAST = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_HOME_END",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_JUMP_FIRST_LAST",
}
BaseMenuHelp.ACTIVATE = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_ENTER_SPACE",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_ACTIVATE",
}
BaseMenuHelp.ADJUST = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_LEFT_RIGHT",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_ADJUST",
}
BaseMenuHelp.ADJUST_BIG = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_LEFT_RIGHT",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_ADJUST_BIG",
}
BaseMenuHelp.JUMP_GROUP = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_UP_DOWN",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_JUMP_GROUP",
}
BaseMenuHelp.NEXT_TAB =
    { keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_TAB", description = "TXT_KEY_CIVVACCESS_HELP_DESC_NEXT_TAB" }
BaseMenuHelp.PREV_TAB = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_TAB",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_PREV_TAB",
}
BaseMenuHelp.READ_HEADER = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_F1",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_READ_HEADER",
}
BaseMenuHelp.CIVILOPEDIA = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_CTRL_I",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_CIVILOPEDIA",
}
BaseMenuHelp.CANCEL = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_ESC",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_CANCEL",
}
BaseMenuHelp.CLOSE = {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_ESC",
    description = "TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE",
}

-- Add a screen-specific binding to a BaseMenu handler after create, placed
-- among the screen's own keys: after spec.helpExtras and any earlier screen
-- bindings, ahead of the base navigation bindings. The bindings order is the
-- help order, so the screen's distinguishing chord reads first. A screen key
-- must not reuse a base navigation chord: placed first, it would win that
-- chord. BaseMenu.create seeds handler._screenKeyCount with #spec.helpExtras.
function BaseMenuHelp.addScreenBinding(handler, binding)
    local idx = (handler._screenKeyCount or 0) + 1
    handler._screenKeyCount = idx
    table.insert(handler.bindings, idx, binding)
end

-- Give a base navigation binding the screen's own line for what the key does
-- here, moving it among the screen's keys (see addScreenBinding). line =
-- false keeps the key working but leaves it out of help, for a second key
-- that does the same as a retitled one.
function BaseMenuHelp.retitleBinding(handler, key, mods, line)
    for i, b in ipairs(handler.bindings) do
        if b.key == key and (b.mods or 0) == mods then
            if line then
                table.remove(handler.bindings, i)
                b.help = line
                BaseMenuHelp.addScreenBinding(handler, b)
            else
                b.help = false
            end
            return
        end
    end
    error("BaseMenuHelp.retitleBinding: '" .. tostring(handler.name) .. "' has no binding for key " .. tostring(key))
end

return BaseMenuHelp
