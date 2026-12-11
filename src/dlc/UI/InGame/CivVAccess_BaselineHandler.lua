-- Routes the in-game cursor keys (Q/A/Z/E/D/C movement, S unit-at-tile,
-- W economy, X combat, Shift+S coordinates) to the Cursor module, plus
-- the Shift-letter surveyor cluster to SurveyorCore. Sits at the bottom
-- of the
-- HandlerStack so any popup / overlay above it that sets capturesAllInput
-- will pre-empt both clusters without us having to coordinate.
--
-- capturesAllInput = true: Baseline eats every unbound key on the map.
-- The mod reimplements every map-mode action we expose to the user, so
-- letting the engine's huge mission / build / automate key set fire under
-- us would be noise (keys that pick up different meanings depending on
-- the selected unit are impossible to speak consistently). passthroughKeys
-- carves out the minimum set we explicitly want the engine to still
-- handle: F1-F12 (advisor screens, strategic view, quick save/load,
-- Ctrl+F10 select capital, Ctrl+F11 quick load all hang off F-row
-- keycodes) and Escape (opens the pause menu, which our GameMenuAccess
-- then layers over). Popups above Baseline set their own capturesAllInput
-- without a passthrough list, so F-keys and Escape are correctly
-- swallowed while any dialog or menu is up.
--
-- F10 is both passed through AND bound: the plain-F10 binding wins at the
-- bindings-loop stage (InputRouter matches key + mods) and fires the
-- advisor counsel popup, overriding the engine's strategic-view toggle
-- which is useless to blind players. Ctrl+F10 has no mods=2 binding here
-- so it falls through the bindings loop, hits the passthrough check on
-- keycode alone, and reaches the engine's select-capital binding intact.
-- Rebinding F10 is the accessibility path because the engine's native
-- hotkey for advisor counsel is KB_V, which Baseline swallows as an
-- unbound letter.
--
-- ? help is one unified map-mode list, generated from the bindings in their
-- order, so the bindings array is laid out in help sections: tile info
-- (cursor cluster), game info (T/R/G/H/F/P/I empire-status keys), unit
-- control, turn lifecycle, surveyor, scanner, bookmarks, beacons, message
-- buffer, squads, then the screen keys (launch bar, the engine's F1-F9, our
-- F10 rebind and the screen chords). Scanner is always on the stack
-- alongside Baseline in-game, so a HandlerStack.helpSlot("Scanner") row
-- lists its keys in their section rather than at the top. The F1-F9 rows
-- describe engine behavior reached via passthroughKeys; they have no
-- Baseline binding, so they are HandlerStack.helpOnly rows.

BaselineHandler = {}

local MOD_NONE = 0
local MOD_SHIFT = 1
local MOD_CTRL = 2

local VK_OEM_5 = 220 -- backslash

local speak = SpeechPipeline.speak

local bind = HandlerStack.bind

-- Each cursor binding wraps the cursor call so the HandlerStack table only
-- ever sees a no-arg function. Direction is hard-coded per binding because
-- there are six -- a single dispatch table would cost more than the six
-- explicit closures and lose grep-ability.
local function moveDir(dir)
    return function()
        speak(Cursor.move(dir))
    end
end

-- ? help lines for the bindings below. Several bindings share a line to
-- merge a chord family into one row (the six cursor-move keys are "MOVE").
local HELP = {
    MOVE = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_MOVE",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_MOVE",
    },
    NUMPAD = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_NUMPAD",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_NUMPAD",
    },
    UNIT_INFO = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_UNIT_INFO",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_UNIT_INFO",
    },
    ECONOMY = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_ECONOMY",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_ECONOMY",
    },
    COMBAT = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_COMBAT",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_COMBAT",
    },
    PATH_PREVIEW = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_PATH_PREVIEW",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_PATH_PREVIEW",
    },
    CITY_ID = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_ID",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_ID",
    },
    CITY_DEV = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_DEV",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_DEV",
    },
    CITY_REL = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_REL",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_REL",
    },
    CITY_DIPLO = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_CITY_DIPLO",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_CITY_DIPLO",
    },
    ACTIVATE = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_ACTIVATE",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_ACTIVATE",
    },
    COORDINATES = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_COORDINATES",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_COORDINATES",
    },
    JUMP_CAPITAL = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_JUMP_CAPITAL",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_JUMP_CAPITAL",
    },
    PEDIA = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_PEDIA",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_PEDIA",
    },
    MASS_NAME = {
        keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_MASS_NAME",
        description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_MASS_NAME",
    },
    LAUNCH_BAR = {
        keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_SHIFT_TAB",
        description = "TXT_KEY_CIVVACCESS_LAUNCH_BAR_HELP_DESC",
    },
    ADVISOR_COUNSEL = {
        keyLabel = "TXT_KEY_CIVVACCESS_ADVISOR_COUNSEL_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_ADVISOR_COUNSEL_HELP_DESC",
    },
    CULTURE = {
        keyLabel = "TXT_KEY_CIVVACCESS_CO_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_CO_HOTKEY_HELP_DESC",
    },
    TRADE_ROUTES = {
        keyLabel = "TXT_KEY_CIVVACCESS_TRO_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_TRO_HOTKEY_HELP_DESC",
    },
    LEAGUE = {
        keyLabel = "TXT_KEY_CIVVACCESS_LEAGUE_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_LEAGUE_HOTKEY_HELP_DESC",
    },
    RELIGION = {
        keyLabel = "TXT_KEY_CIVVACCESS_RELIGION_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_RELIGION_HOTKEY_HELP_DESC",
    },
    ESPIONAGE = {
        keyLabel = "TXT_KEY_CIVVACCESS_ESPIONAGE_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_ESPIONAGE_HOTKEY_HELP_DESC",
    },
    CHAT = {
        keyLabel = "TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_CHAT_HOTKEY_HELP_DESC",
    },
    MAP_SETTINGS = {
        keyLabel = "TXT_KEY_CIVVACCESS_MAP_SETTINGS_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_MAP_SETTINGS_HOTKEY_HELP_DESC",
    },
    EVENTS = {
        keyLabel = "TXT_KEY_CIVVACCESS_EVENTS_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_EVENTS_HOTKEY_HELP_DESC",
    },
    VASSALAGE = {
        keyLabel = "TXT_KEY_CIVVACCESS_VASSALAGE_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_VASSALAGE_HOTKEY_HELP_DESC",
    },
    CORPORATIONS = {
        keyLabel = "TXT_KEY_CIVVACCESS_CORPORATIONS_HOTKEY_HELP_KEY",
        description = "TXT_KEY_CIVVACCESS_CORPORATIONS_HOTKEY_HELP_DESC",
    },
}

-- Engine F1-F9 passthroughs. These aren't Baseline bindings -- the
-- passthroughKeys table lets the keycode reach the engine's own
-- advisor-screen / civilopedia / tech-tree / victory / info-screen
-- actions. Listed so the map-mode help documents what a user gets "for
-- free" from the engine.
local ENGINE_FKEY_HELP = {
    { keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F1", description = "TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F1" },
    { keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F2", description = "TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F2" },
    { keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F3", description = "TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F3" },
    { keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F4", description = "TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F4" },
    { keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F5", description = "TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F5" },
    { keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F6", description = "TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F6" },
    { keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F7", description = "TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F7" },
    { keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F8", description = "TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F8" },
    { keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F9", description = "TXT_KEY_CIVVACCESS_FKEY_HELP_DESC_F9" },
}

local function appendAll(dst, src)
    if type(src) ~= "table" then
        return
    end
    for _, e in ipairs(src) do
        dst[#dst + 1] = e
    end
end

function BaselineHandler.create()
    -- In Civ V's Keys enum, printable ASCII keys (letters and top-row
    -- digits) are registered under their literal character. Letters are
    -- valid Lua identifiers so `Keys.Q` works; digits aren't, so the
    -- top-row number keys require bracket form: `Keys["1"]`. Only the
    -- non-printable / special keys use the VK_ prefix (VK_ESCAPE, VK_LEFT,
    -- VK_NUMPAD1, etc.).
    --
    -- Tile info: the cursor cluster, unmodified keys first (move, S/W/X tile
    -- queries, Space path preview, 1-4 city queries, Enter activate), then
    -- the Shift+S coordinates, Ctrl+S capital, Ctrl+I pedia and Ctrl+N
    -- naming modifier variants.
    local bindings = {
        bind(Keys.Q, MOD_NONE, moveDir(DirectionTypes.DIRECTION_NORTHWEST), HELP.MOVE),
        bind(Keys.E, MOD_NONE, moveDir(DirectionTypes.DIRECTION_NORTHEAST), HELP.MOVE),
        bind(Keys.A, MOD_NONE, moveDir(DirectionTypes.DIRECTION_WEST), HELP.MOVE),
        bind(Keys.D, MOD_NONE, moveDir(DirectionTypes.DIRECTION_EAST), HELP.MOVE),
        bind(Keys.Z, MOD_NONE, moveDir(DirectionTypes.DIRECTION_SOUTHWEST), HELP.MOVE),
        bind(Keys.C, MOD_NONE, moveDir(DirectionTypes.DIRECTION_SOUTHEAST), HELP.MOVE),
        -- Numpad mirror for the entire QWE/ASD/ZXC cluster (S=5 anchors the
        -- center). Documented as one row next to the cluster so the user
        -- hears the alias once rather than seeing every cursor / surveyor /
        -- unit-action chord doubled in the help list. Implemented at the
        -- InputRouter, not via per-handler bindings.
        HandlerStack.helpOnly(HELP.NUMPAD),
        bind(Keys.S, MOD_NONE, function()
            speak(Cursor.unitAtTile())
        end, HELP.UNIT_INFO),
        bind(Keys.W, MOD_NONE, function()
            speak(Cursor.economy())
        end, HELP.ECONOMY),
        bind(Keys.X, MOD_NONE, function()
            speak(Cursor.combat())
        end, HELP.COMBAT),
        -- Space: move-path preview for the selected unit against the
        -- cursor tile, shared with target mode's Space binding (both
        -- route through UnitTargetMode.movePreview). Read-only; commits
        -- nothing. Engine's plain Space is the unit Skip-turn mission,
        -- swallowed by Baseline's capturesAllInput and re-exposed on
        -- Alt+X, so the key is free. Silent with no unit selected,
        -- matching Alt+QAZEDC directMove.
        bind(Keys.VK_SPACE, MOD_NONE, function()
            local unit = UI.GetHeadSelectedUnit()
            if unit == nil then
                return
            end
            local cx, cy = Cursor.position()
            if cx == nil then
                return
            end
            speak(UnitTargetMode.movePreview(unit, Map.GetPlot(cx, cy)))
        end, HELP.PATH_PREVIEW),
        bind(Keys["1"], MOD_NONE, function()
            speak(Cursor.cityIdentity())
        end, HELP.CITY_ID),
        bind(Keys["2"], MOD_NONE, function()
            speak(Cursor.cityDevelopment())
        end, HELP.CITY_DEV),
        bind(Keys["3"], MOD_NONE, function()
            speak(Cursor.cityReligion())
        end, HELP.CITY_REL),
        bind(Keys["4"], MOD_NONE, function()
            speak(Cursor.cityDiplomatic())
        end, HELP.CITY_DIPLO),
        bind(Keys.VK_RETURN, MOD_NONE, function()
            Cursor.activate()
        end, HELP.ACTIVATE),
        bind(Keys.S, MOD_SHIFT, function()
            speak(Cursor.coordinates())
        end, HELP.COORDINATES),
        -- Jump cursor to capital. Bookmarks owns the jump so it shares
        -- ScannerNav.jumpCursorTo with the digit-slot jumps. Engine's Ctrl+S
        -- is Save game, already swallowed by Baseline's capturesAllInput
        -- barrier (passthroughKeys covers only F1-F11 + Escape). Filling a
        -- dead key, not displacing engine behaviour; Save remains reachable
        -- via Esc menu.
        bind(Keys.S, MOD_CTRL, function()
            speak(Bookmarks.jumpToCapital())
        end, HELP.JUMP_CAPITAL),
        bind(Keys.I, MOD_CTRL, function()
            Cursor.pedia()
        end, HELP.PEDIA),
        -- Name the landmass / ocean under the cursor (MassNames). Engine's
        -- plain N is Mine (worker build) and Nuke (interface mode); no
        -- engine XML binds Ctrl+N, and Baseline's letter wall swallows the
        -- chord regardless. Sits next to Alt+N (rename unit) so the two
        -- rename chords share a mnemonic. openRename speaks the refusal
        -- itself (unexplored tile, lake) or pushes the typed-input handler
        -- and returns the prompt.
        bind(Keys.N, MOD_CTRL, function()
            speak(MassNames.openRename())
        end, HELP.MASS_NAME),
    }

    -- Sibling modules' bindings, each module's in its own help section.
    -- Game info (empire status, task list, scenario briefing) sits right
    -- after tile info because both clusters answer "tell me about X" in one
    -- keystroke: tile info reads the cursor's hex, game info the empire.
    -- Bookmarks follow the scanner because they share its "go somewhere
    -- fast" purpose.
    appendAll(bindings, EmpireStatus.getBindings().bindings)
    appendAll(bindings, TaskList.getBindings().bindings)
    appendAll(bindings, ScenarioBriefing.getBindings().bindings)
    appendAll(bindings, UnitControl.getBindings().bindings)
    appendAll(bindings, Turn.getBindings().bindings)
    appendAll(bindings, SurveyorCore.getBindings().bindings)
    bindings[#bindings + 1] = HandlerStack.helpSlot("Scanner")
    appendAll(bindings, Bookmarks.getBindings().bindings)
    appendAll(bindings, Beacons.getBindings().bindings)
    appendAll(bindings, MessageBuffer.getBindings().bindings)
    -- Squad map bindings (Up/Down/Left/Right, Alt-arrows, F11). Registered
    -- only on a CP-DLL deploy with squads enabled; squadsAvailable() is false
    -- on vanilla and LekMod, so the arrow keys keep their prior (swallowed)
    -- behavior there and plain F11 stays a quick-save passthrough. Plain F11
    -- here wins at the bindings loop over the F11 passthrough the way plain
    -- F10 wins over Ctrl+F10, so the menu opens while Ctrl+F11 quick-load
    -- still reaches the engine.
    if EngineData.squadsAvailable() then
        appendAll(bindings, SquadMapMode.getBindings().bindings)
    end

    -- Screen keys. Launch bar first: it lists every screen the rows below
    -- open. Tab is the unit action menu; Shift+Tab is bound by no engine XML
    -- and nothing else at the map layer.
    bindings[#bindings + 1] = bind(Keys.VK_TAB, MOD_SHIFT, function()
        LaunchBar.open()
    end, HELP.LAUNCH_BAR)
    for _, line in ipairs(ENGINE_FKEY_HELP) do
        bindings[#bindings + 1] = HandlerStack.helpOnly(line)
    end
    -- Screen chords. Each opens a GameScreens entry, which owns the popup
    -- call and speaks the entry's disabled line when this game has the
    -- screen switched off; the comments here record why each key was free
    -- to take.
    appendAll(bindings, {
        -- Engine's native hotkey for advisor counsel is KB_V, which
        -- Baseline swallows as an unbound letter; F10 (strategic view) is
        -- repurposed since blind players have no use for the visual toggle.
        -- Grouped with the F-row passthroughs so the user sees the full
        -- function-row vocabulary in one place.
        bind(Keys.VK_F10, MOD_NONE, GameScreens.opener("advisorCounsel"), HELP.ADVISOR_COUNSEL),
        -- Culture Overview has no engine hotkey at all (the screen opens
        -- only via the top-bar tourism icon and DiploCorner button), so
        -- without a chord, blind players cannot reach it. C alone is the
        -- cursor SE binding; Ctrl+C is distinct under (key, mods)
        -- dispatch. Engine's native Ctrl+C (CONTROL_SELECT_OF_TYPE,
        -- "select units of same type on plot") and Ctrl+C as Citadel
        -- build for Great Generals are both already swallowed by
        -- Baseline's letter capture, so the chord is free for us.
        bind(Keys.C, MOD_CTRL, GameScreens.opener("culture"), HELP.CULTURE),
        -- Trade Route Overview. No engine hotkey at all (sighted players
        -- reach it via the trade-unit panel and DiploCorner). Plain T is
        -- empire-status turn / date / supply readout; Ctrl+T is distinct
        -- under (key, mods) dispatch and unbound by every CIV5 XML
        -- (Controls / Commands / Missions / Automates / Builds / Interface-
        -- Modes), so the chord is free.
        bind(Keys.T, MOD_CTRL, GameScreens.opener("tradeRoutes"), HELP.TRADE_ROUTES),
        -- League Overview (World Congress / United Nations). Engine's
        -- native Ctrl+L is "Load game in-game"; Baseline's
        -- capturesAllInput barrier already swallowed it. In-game load
        -- remains reachable via Esc menu.
        bind(Keys.L, MOD_CTRL, GameScreens.opener("league"), HELP.LEAGUE),
        -- Religion Overview. Engine's Ctrl+R toggles the resource-icon
        -- overlay (visual-only, no value to a blind player). Engine has a
        -- native Ctrl+P binding for the same screen, but Ctrl+P collides
        -- with worker BUILD_REPAIR (the engine disambiguates by context);
        -- Ctrl+R is mnemonic and conflict-free across CIV5Controls /
        -- Builds / Missions / Interface-Modes (bare R is BUILD_ROAD,
        -- Alt+R is RAILROAD/REBASE, Ctrl+Alt+R is REMOVE_ROUTE,
        -- Ctrl+Shift+R is ROUTE_TO -- none of which dispatch on Ctrl+R
        -- alone).
        bind(Keys.R, MOD_CTRL, GameScreens.opener("religion"), HELP.RELIGION),
        -- Espionage Overview (BNW only). Engine's native Ctrl+E was added in
        -- G&K and kept in BNW for this same popup; Baseline's
        -- capturesAllInput barrier already swallows it, so we re-fire the
        -- engine event here.
        bind(Keys.E, MOD_CTRL, GameScreens.opener("espionage"), HELP.ESPIONAGE),
        -- Multiplayer chat. Backslash is unbound in every Civ V XML so the
        -- chord is free across base / G&K / BNW. Single player speaks a
        -- no-chat marker.
        bind(VK_OEM_5, MOD_NONE, GameScreens.opener("chat"), HELP.CHAT),
        -- Map display settings (Ctrl+M): the accessible Map Options menu
        -- (grid, yields, resources, trade, recommendations, strategic view,
        -- plus strategic-view sub-settings). Engine's native Ctrl+M (move
        -- same-type units on plot) is contextual / mouse-first and already
        -- swallowed by Baseline's letter wall, so the chord is free.
        bind(Keys.M, MOD_CTRL, GameScreens.opener("mapSettings"), HELP.MAP_SETTINGS),
    })

    -- Events Overview (Vox Populi only). The screen is a Community Patch
    -- UI addin opened via BUTTONPOPUP_MODDER_6; registration is gated on
    -- the CP-DLL capability probe because the vanilla DLL also registers
    -- the MODDER_* popup enums, so the enum table is not a discriminator.
    -- Ctrl+E is the Espionage Overview; Shift joins the two E chords.
    if Game.IsCustomModOption ~= nil then
        bindings[#bindings + 1] = bind(Keys.E, MOD_CTRL + MOD_SHIFT, GameScreens.opener("events"), HELP.EVENTS)

        -- The Vassal and Corporations overviews ship their UI addins with
        -- Vox Populi only (registered in VP's modinfo, not Community
        -- Patch's), so a CP-only install has no screen to open and firing
        -- the popup would do nothing. Gate both chords on VP balance -- the
        -- same discriminator the vendor UIs use -- so they are simply absent
        -- under CP-only rather than dead. The vassalage MECHANIC exists on
        -- CP-only (it is a CP-DLL game option), but its overview screen does
        -- not, so the chord follows the screen.
        if Game.IsCustomModOption("BALANCE_VP") then
            -- Vassal Overview, opened via BUTTONPOPUP_MODDER_11. Bare V is
            -- the engine's Advisor Counsel binding (already swallowed by
            -- Baseline's letter wall) and no CIV5 XML binds Ctrl+V, so the
            -- chord is free.
            bindings[#bindings + 1] = bind(Keys.V, MOD_CTRL, GameScreens.opener("vassals"), HELP.VASSALAGE)

            -- Corporations Overview, opened via BUTTONPOPUP_MODDER_5. Ctrl+C
            -- is the Culture Overview; Shift joins the two C chords the way
            -- Shift joined the two E chords. No CIV5 XML binds Ctrl+Shift+C,
            -- so the chord is free.
            bindings[#bindings + 1] =
                bind(Keys.C, MOD_CTRL + MOD_SHIFT, GameScreens.opener("corporations"), HELP.CORPORATIONS)
        end
    end

    -- F12 is intentionally absent: InputRouter's pre-walk hook claims it
    -- for the mod-wide Settings overlay. Letting it fall through here would
    -- be dead weight (the engine has no F12 binding) and would falsely
    -- advertise the chord as engine-handled.
    local passthroughKeys = {
        [Keys.VK_F1] = true,
        [Keys.VK_F2] = true,
        [Keys.VK_F3] = true,
        [Keys.VK_F4] = true,
        [Keys.VK_F5] = true,
        [Keys.VK_F6] = true,
        [Keys.VK_F7] = true,
        [Keys.VK_F8] = true,
        [Keys.VK_F9] = true,
        [Keys.VK_F10] = true,
        [Keys.VK_F11] = true,
        [Keys.VK_ESCAPE] = true,
    }
    return {
        name = "Baseline",
        capturesAllInput = true,
        -- Same dead-env probe as Scanner. Baseline is the floor of the
        -- in-game stack and nothing pops it when the player exits to the
        -- main menu; without the probe it would outlive WorldView's env as
        -- a capturesAllInput barrier under every front-end screen.
        _envProbe = function()
            return SpeechPipeline ~= nil
        end,
        passthroughKeys = passthroughKeys,
        bindings = bindings,
    }
end
