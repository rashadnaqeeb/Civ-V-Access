-- Help overlay. Opens a navigable list of the help lines reachable from the
-- current handler stack, generated from each handler's bindings via
-- HandlerStack.collectHelpEntries. Dedupe by keyLabel means stacked
-- handlers with overlapping chords surface only the topmost handler's
-- meaning -- which matches what the chord actually does in that context.
--
-- The help handler is itself a BaseMenu-created handler: Up/Down navigate,
-- Home/End jump, type-ahead search works, ?/Esc close. Each entry is a
-- non-activatable Button whose label is "keyLabel: description".

Help = {}

-- External links surfaced under the "More Help" group. Plain string data,
-- not spoken text, so they live as constants rather than TXT_KEY lookups;
-- the spoken labels are the group's button text keys.
local README_URL = "https://github.com/rashadnaqeeb/Civ-V-Access/blob/main/README.md"
local DISCORD_URL = "https://discord.gg/JQQh5j7pFb"

local function resolveEntryLabel(entry)
    -- Key labels are authored for QWERTY. resolveKeyLabel picks the layout
    -- variant for OEM keys whose keycap name changes (slash, brackets, ...);
    -- swapLabel then handles the single-letter cluster keys. The two are
    -- disjoint, so order doesn't matter.
    local keyLabel = KeyLayout.swapLabel(Text.key(KeyLayout.resolveKeyLabel(entry.keyLabel)))
    local description = Text.key(entry.description)
    return Text.format("TXT_KEY_CIVVACCESS_HELP_ENTRY", keyLabel, description)
end

-- Open url in the system browser via the proxy's browser binding. Both
-- failure modes -- the binding absent on a stale proxy, or ShellExecute
-- refusing the launch -- raise, so the Text item's activate pcall logs
-- them and withholds the click ack. A blind user must not hear the success
-- cue when nothing opened.
local function openURL(url)
    Log.check(
        type(browser) == "table" and type(browser.open) == "function",
        "Help.openURL: proxy browser binding missing"
    )
    if not browser.open(url) then
        error("Help.openURL: browser.open refused " .. url)
    end
end

-- Always-present group at the bottom of the help list linking to the mod's
-- documentation and community. Reachable from every Context the help
-- overlay opens in, so it assumes no in-game state.
local function moreHelpGroup()
    return BaseMenuItems.Group({
        textKey = "TXT_KEY_CIVVACCESS_HELP_GROUP_MORE",
        items = {
            BaseMenuItems.Text({
                textKey = "TXT_KEY_CIVVACCESS_HELP_OPEN_README",
                onActivate = function()
                    openURL(README_URL)
                end,
            }),
            BaseMenuItems.Text({
                textKey = "TXT_KEY_CIVVACCESS_HELP_OPEN_DISCORD",
                onActivate = function()
                    openURL(DISCORD_URL)
                end,
            }),
        },
    })
end

local function buildItems(entries)
    local items = {}
    for _, e in ipairs(entries) do
        items[#items + 1] = BaseMenuItems.Text({
            labelText = resolveEntryLabel(e),
        })
    end
    items[#items + 1] = moreHelpGroup()
    return items
end

-- Open the help overlay. Collects entries from the current stack before
-- pushing, so the Help handler itself doesn't mask the list it's about to
-- render. Idempotent-adjacent: the ? hotkey in InputRouter skips re-entry
-- when Help is already on top, so callers don't need to guard.
function Help.open()
    local entries = HandlerStack.collectHelpEntries()
    local handler = BaseMenu.create({
        name = "Help",
        displayName = Text.key("TXT_KEY_CIVVACCESS_SCREEN_HELP"),
        items = buildItems(entries),
        capturesAllInput = true,
        escapePops = true,
    })

    -- Help's own keys are about navigating the help list, not about the
    -- BaseMenu chord menu, so its rows are a short curated set: search,
    -- Up/Down, Home/End and the two close keys. The other BaseMenu bindings
    -- still work but are left out of help.
    local listed = {
        [BaseMenuHelp.NAV_ITEMS] = true,
        [BaseMenuHelp.JUMP_FIRST_LAST] = true,
        [BaseMenuHelp.SEARCH] = true,
    }
    for _, b in ipairs(handler.bindings) do
        if b.key == Keys.VK_ESCAPE then
            b.help = BaseMenuHelp.CLOSE
        elseif b.help and not listed[b.help] then
            b.help = false
        end
    end

    -- ? while Help is on top closes help. InputRouter's pre-walk ? check
    -- bails when top.name == "Help" so this binding gets a chance to fire.
    -- The VK that means '?' is layout-dependent, so ask KeyLayout rather than
    -- hardcoding the US '/?' key; mods bit 1 is Shift (see InputRouter).
    handler.bindings[#handler.bindings + 1] = HandlerStack.bind(KeyLayout.questionKey(), 1, function()
        HandlerStack.removeByName("Help", true)
    end, {
        keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_QUESTION",
        description = "TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE",
    })

    HandlerStack.push(handler)
end
