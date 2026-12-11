-- Scanner handler. Sits directly above Baseline on the HandlerStack;
-- capturesAllInput=false so unbound keys (Q/A/S/W/X/... cursor cluster)
-- fall through to Baseline unchanged. Every binding here is an engine-
-- overriding choice documented in docs/hotkey-reference.md and listed
-- in the design doc section 6 rationale column.
--
-- Axis cycles are authored outer-to-inner in the four-level hierarchy:
-- Ctrl (category) above Shift (subcategory) above unmodified (item) above
-- Alt (instance). The binding list, and so the ? help list, follows the
-- same progression so the user learns one modifier ladder.
--
-- Scanner is always stacked above Baseline in-game (Boot.lua pushes both at
-- LoadScreenClose). BaselineHandler holds a HandlerStack.helpSlot("Scanner")
-- row, so ? help lists these keys in the middle of Baseline's map-mode list
-- (after the surveyor section) rather than at the top, which is where a
-- plain top-down HandlerStack.collectHelpEntries walk would put them.

ScannerHandler = {}

local MOD_NONE = 0
local MOD_SHIFT = 1
local MOD_CTRL = 2
local MOD_ALT = 4

local speak = SpeechPipeline.speak

local bind = HandlerStack.bind

local function cycle(entryPoint, dir)
    return function()
        speak(entryPoint(dir))
    end
end

local function call(entryPoint)
    return function()
        speak(entryPoint())
    end
end

local function customFlat(slot, dir)
    return function()
        speak(ScannerNav.cycleCustomFlat(slot, dir))
    end
end

local HELP = {
    CATEGORY = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_CATEGORY",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_CATEGORY",
    },
    SUB = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_SUB",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_SUB",
    },
    ITEM = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_ITEM",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_ITEM",
    },
    INSTANCE = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_INSTANCE",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_INSTANCE",
    },
    CUSTOM_FLAT = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_CUSTOM_FLAT",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_CUSTOM_FLAT",
    },
    JUMP = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_JUMP",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_JUMP",
    },
    DISTANCE = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_DISTANCE",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_DISTANCE",
    },
    SEARCH = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_SEARCH",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_SEARCH",
    },
    RETURN = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_RETURN",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_RETURN",
    },
    -- Listed only while the directional scope is enabled in F12 Settings.
    -- collectHelpEntries evaluates `when` at open time, so the row appears
    -- and disappears with the toggle instead of going stale until the next
    -- game -- advertising a key that does nothing is worse than omitting it.
    DIRECTION = {
        keyLabel = "TXT_KEY_CIVVACCESS_SCANNER_HELP_KEY_DIRECTION",
        description = "TXT_KEY_CIVVACCESS_SCANNER_HELP_DESC_DIRECTION",
        when = function()
            return civvaccess_shared.scannerDirectionScope == true
        end,
    },
}

function ScannerHandler.create()
    local h = {
        name = "Scanner",
        capturesAllInput = false,
        -- HandlerStack.purgeDeadEnv / invoke probe this to detect a wiped
        -- owning-Context env. SpeechPipeline reads nil once WorldView's env
        -- is cleared on a return to the front-end (or load-from-game), so
        -- onActivate's queued speech is skipped instead of throwing when a
        -- front-end pop re-exposes this stranded floor handler.
        _envProbe = function()
            return SpeechPipeline ~= nil
        end,
        -- Scanner is the top of the hex-viewer stack on the map. Speaking
        -- "map mode" on activation gives the user an audible landmark when
        -- a popup / sub-handler closes and the map cursor becomes live
        -- again. A plain line: it answers the key that closed the screen
        -- (Esc) and queues when the game closed it. mapModeKind overrides
        -- the kind for the next activation only; Boot sets it to MORE so
        -- the first "map mode" follows the in-game boot line.
        --
        -- Beacons audio start / stop is driven from HandlerStack.onMutated
        -- (Beacons.refresh) rather than this hook, so a removeByName with
        -- reactivate=false -- which several targeting-mode exits use to
        -- suppress this "map mode" speech -- still re-evaluates the
        -- audibility policy and resumes beacons.
        onActivate = function(self)
            local kind = self.mapModeKind
            self.mapModeKind = nil
            SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_SCREEN_MAP_MODE"), kind)
            -- Screens pull the camera off the cursor; pull it back now that
            -- the map is live again. Defers a tick and bows out mid-follow so
            -- the notification / advisor / quest camera jumps still land.
            Cursor.recenterAfterScreen()
        end,
        bindings = {
            -- Category axis (triggers rebuild). Outermost hierarchy level,
            -- so top of the modifier ladder.
            bind(Keys.VK_NEXT, MOD_CTRL, cycle(ScannerNav.cycleCategory, 1), HELP.CATEGORY),
            bind(Keys.VK_PRIOR, MOD_CTRL, cycle(ScannerNav.cycleCategory, -1), HELP.CATEGORY),
            -- Subcategory axis.
            bind(Keys.VK_NEXT, MOD_SHIFT, cycle(ScannerNav.cycleSubcategory, 1), HELP.SUB),
            bind(Keys.VK_PRIOR, MOD_SHIFT, cycle(ScannerNav.cycleSubcategory, -1), HELP.SUB),
            -- Item axis (no modifier). Overrides the base game's
            -- world-camera zoom, which has no value to blind players.
            bind(Keys.VK_NEXT, MOD_NONE, cycle(ScannerNav.cycleItem, 1), HELP.ITEM),
            bind(Keys.VK_PRIOR, MOD_NONE, cycle(ScannerNav.cycleItem, -1), HELP.ITEM),
            -- Instance axis (innermost hierarchy level).
            bind(Keys.VK_NEXT, MOD_ALT, cycle(ScannerNav.cycleInstance, 1), HELP.INSTANCE),
            bind(Keys.VK_PRIOR, MOD_ALT, cycle(ScannerNav.cycleInstance, -1), HELP.INSTANCE),
            -- One-key flattened cycle through the first / second / third
            -- custom category (Shift reverses). Engine K (embark mode /
            -- Kasbah build) and L (build hotkeys) never fire in map mode
            -- because Baseline's capturesAllInput wall sits below this
            -- handler; J is unbound in every engine XML.
            bind(Keys.J, MOD_NONE, customFlat(1, 1), HELP.CUSTOM_FLAT),
            bind(Keys.J, MOD_SHIFT, customFlat(1, -1), HELP.CUSTOM_FLAT),
            bind(Keys.K, MOD_NONE, customFlat(2, 1), HELP.CUSTOM_FLAT),
            bind(Keys.K, MOD_SHIFT, customFlat(2, -1), HELP.CUSTOM_FLAT),
            bind(Keys.L, MOD_NONE, customFlat(3, 1), HELP.CUSTOM_FLAT),
            bind(Keys.L, MOD_SHIFT, customFlat(3, -1), HELP.CUSTOM_FLAT),
            -- Single-purpose keys. M mirrors Home so the jump sits on the
            -- home row next to the J/K/L custom cycle; engine M (Move mode,
            -- Manufactory build) never fires in map mode behind Baseline's
            -- wall, and the mod's Ctrl+M / Alt+M live on other chords.
            bind(Keys.VK_HOME, MOD_NONE, call(ScannerNav.jumpToEntry), HELP.JUMP),
            bind(Keys.M, MOD_NONE, call(ScannerNav.jumpToEntry), HELP.JUMP),
            bind(Keys.VK_END, MOD_NONE, call(ScannerNav.distanceFromCursor), HELP.DISTANCE),
            bind(Keys.F, MOD_CTRL, call(ScannerNav.openSearch), HELP.SEARCH),
            bind(Keys.VK_BACK, MOD_NONE, call(ScannerNav.returnToPreJump), HELP.RETURN),
            -- Directional scope, opt-in via F12 Settings. Ctrl+arrow
            -- constrains the scanner to a 90-degree arc fanning out from the
            -- cursor; pressing the active direction again clears it. Base game
            -- uses bare arrows for camera pan (no value to a blind player);
            -- Ctrl+arrows are free. The keys stay bound with the feature off --
            -- ScannerNav.setDirection reads the toggle live and returns nil,
            -- which speak() drops -- because Baseline's capturesAllInput wall
            -- below swallows Ctrl+arrows either way, so gating registration
            -- would buy nothing and cost a mid-session toggle its effect.
            bind(Keys.VK_UP, MOD_CTRL, cycle(ScannerNav.setDirection, "N"), HELP.DIRECTION),
            bind(Keys.VK_DOWN, MOD_CTRL, cycle(ScannerNav.setDirection, "S"), HELP.DIRECTION),
            bind(Keys.VK_LEFT, MOD_CTRL, cycle(ScannerNav.setDirection, "W"), HELP.DIRECTION),
            bind(Keys.VK_RIGHT, MOD_CTRL, cycle(ScannerNav.setDirection, "E"), HELP.DIRECTION),
        },
    }
    return h
end
