include("CivVAccess_Polyfill")
include("CivVAccess_Log")
-- EngineData before any module that reads engine-sensitive values or fork
-- bindings (WaypointsCore, CursorCore, UnitSpeech, PathDiagnostic, ...).
-- It is the capability source the fork probe below logs from.
include("CivVAccess_EngineData")
include("CivVAccess_UserPrefs")
include("CivVAccess_AudioCueMode")
include("CivVAccess_Verbosity")
include("CivVAccess_TextFilter")
-- StringsLoader before the en_US strings so loadOverlay is callable as
-- soon as the baseline finishes populating CivVAccess_Strings.
include("CivVAccess_StringsLoader")
include("CivVAccess_InGameStrings_en_US")
StringsLoader.loadOverlay("CivVAccess_InGameStrings")
include("CivVAccess_PluralRules")
include("CivVAccess_Text")
include("CivVAccess_Icons")
include("CivVAccess_SpeechEngine")
include("CivVAccess_SpeechPipeline")
include("CivVAccess_HandlerStack")
include("CivVAccess_InputRouter")
include("CivVAccess_TickPump")
-- Dispatches the hooks the fork queues instead of raising on the game-core
-- thread. After TickPump (it subscribes the drain) and EngineData (it probes
-- the drain binding through the seam); before any consumer that registers a
-- deferred hook.
include("CivVAccess_EngineEvents")
include("CivVAccess_Nav")
-- Recommendations Core defines the Recommendations.* helpers that the
-- PlotSections.recommendation Read function invokes, so load it before
-- PlotSectionsCore. The scanner backend further down also uses it.
include("CivVAccess_RecommendationsCore")
-- WaypointsCore feeds PlotSections.waypoint and the waypoints scanner
-- backend; same load-ordering rationale as RecommendationsCore.
include("CivVAccess_WaypointsCore")
include("CivVAccess_PlotSectionsCore")
include("CivVAccess_PlotSectionUnits")
include("CivVAccess_PlotSectionRiver")
include("CivVAccess_PlotComposers")
include("CivVAccess_HexGeom")
include("CivVAccess_PlotAudio")
-- BeaconRange / BeaconVolume before Beacons so updateBeaconParams's
-- live BeaconRange.get() and BeaconVolume.get() calls resolve. Both
-- back F12 Settings sliders shaping the beacon falloff curve.
include("CivVAccess_BeaconRange")
include("CivVAccess_BeaconVolume")
-- Beacons before CursorCore so setCursor's onCursorMove dispatch can
-- resolve the global at call time (Lua closures capture the env, not
-- a snapshot, so the global only needs to exist by the time setCursor
-- runs -- which is post-LoadScreenClose, well after every include here).
include("CivVAccess_Beacons")
-- MapHighlight before CursorCore so setCursor's MapHighlight.setCursor
-- dispatch resolves the global at call time, and before ScannerNav so its
-- scanner-ring calls resolve too. No listeners to register, so it stays out
-- of onInGameBoot; the next cursor move after Cursor.init redraws the ring.
include("CivVAccess_MapHighlight")
include("CivVAccess_CursorCore")
-- Surveyor strings before the core so Text.key lookups during module load
-- resolve. BaselineHandler pulls SurveyorCore.getBindings() at create time
-- so the core must be loaded before BaselineHandler is included.
include("CivVAccess_SurveyorStrings_en_US")
StringsLoader.loadOverlay("CivVAccess_SurveyorStrings")
include("CivVAccess_SurveyorCore")
-- BaseMenu family, in the canonical Items / TypeAheadSearch / Help / Tabs
-- / Core / Install / EditMode order used by the other menu-backed Contexts
-- (GameMenuAccess, CivilopediaAccess, SaveMenuAccess, GenericPopupAccess).
-- UnitActionMenu drives a modal via BaseMenu.create; TypeAheadSearch also
-- serves ScannerSearch further down.
include("CivVAccess_BaseMenuItems")
include("CivVAccess_TypeAheadSearch")
include("CivVAccess_BaseMenuHelp")
include("CivVAccess_BaseMenuTabs")
include("CivVAccess_BaseMenuCore")
include("CivVAccess_BaseMenuInstall")
include("CivVAccess_BaseMenuEditMode")
include("CivVAccess_EditCapture")
include("CivVAccess_Help")
include("CivVAccess_VolumeControl")
include("CivVAccess_Settings")
-- Unit-control modules. UnitSpeech (pure formatters) first so the menu
-- and target-mode modules can reference it; UnitControl last because it
-- ties the others into the listener / bindings surface.
include("CivVAccess_UnitSpeech")
-- CitySpeech's development line reaches ProductionHelpText for live
-- international-project status, so the shared module must load first.
include("CivVAccess_ProductionHelpText")
include("CivVAccess_CitySpeech")
-- Vox Populi's group aircraft commands, which the action menu offers; inert
-- unless the VP WorldView body that defines them is the one loaded.
include("CivVAccess_AirGroupActions")
-- Vox Populi's move-and-act orders for the move picker's Ctrl+Enter; inert
-- on the other engines' WorldView bodies, like the air commands.
include("CivVAccess_MoveAndAct")
include("CivVAccess_UnitActionMenu")
include("CivVAccess_CursorActivate")
include("CivVAccess_CursorPedia")
-- PathDiagnostic loads before UnitTargetMode (which uses it for target
-- preview + commit failure messages). Depends on HexGeom (already loaded
-- above) plus engine globals; no Context state.
include("CivVAccess_PathDiagnostic")
-- Valid-target lists for the pickers below and the scanner's targets
-- category. Its UnitControl reference is call-time only, so it can sit
-- ahead of UnitControlCore.
include("CivVAccess_TargetPlots")
include("CivVAccess_UnitTargetMode")
include("CivVAccess_CityRangeStrikeMode")
include("CivVAccess_GiftMode")
include("CivVAccess_UnitControlCore")
-- Turn and EmpireStatus must load before BaselineHandler so their
-- getBindings() are available when BaselineHandler.create concatenates the
-- binding surface.
include("CivVAccess_Turn")
include("CivVAccess_EmpireStatus")
-- Squad layer (Community Patch / Vox Populi only; inert on vanilla / LekMod
-- because squadsAvailable() is false there). Loaded before BaselineHandler
-- so BaselineHandler.create can pull SquadMapMode.getBindings(). Strings
-- first so the runtime Text lookups resolve; the modules cross-reference each
-- other only through call-time closures, so their relative order is free.
include("CivVAccess_SquadStrings_en_US")
StringsLoader.loadOverlay("CivVAccess_SquadStrings")
include("CivVAccess_SquadRoster")
include("CivVAccess_SquadSpeech")
include("CivVAccess_SquadFocusCore")
include("CivVAccess_SquadMoveMode")
include("CivVAccess_SquadMenuCore")
include("CivVAccess_SquadMapMode")
include("CivVAccess_HotseatCursorRestore")
include("CivVAccess_TaskList")
-- Supported-scenario registry (shared with the front-end Scenarios list) and
-- the briefing reader it feeds. Before GameScreens and BaselineHandler, whose
-- briefing row and Shift+B chord call into them.
include("CivVAccess_ScenarioRegistry")
include("CivVAccess_ScenarioBriefing")
-- Screen registry and the Shift+Tab launch bar over it. Before
-- BaselineHandler, whose screen chords open GameScreens entries; after
-- Turn (blocker text), SquadMapMode, and Settings, which entries call.
include("CivVAccess_GameScreens")
include("CivVAccess_LaunchBar")
include("CivVAccess_BaselineHandler")
-- Scanner modules. Strings first so Text.key lookups by Nav / Handler
-- find mod-authored keys. Core registers the backend registry that
-- every ScannerBackend* module self-registers into at load time.
include("CivVAccess_ScannerStrings_en_US")
StringsLoader.loadOverlay("CivVAccess_ScannerStrings")
include("CivVAccess_ScannerCore")
-- Custom-category model + F12 settings UI. After Core (reads the taxonomy)
-- and before Nav (feeds customCategoryDefs into every snapshot rebuild).
include("CivVAccess_ScannerFavorites")
include("CivVAccess_ScannerBackendCities")
include("CivVAccess_ScannerBackendUnits")
include("CivVAccess_ScannerBackendResources")
include("CivVAccess_ScannerBackendImprovements")
include("CivVAccess_ScannerBackendWorkedTiles")
include("CivVAccess_ScannerBackendYields")
include("CivVAccess_ScannerBackendSpecial")
include("CivVAccess_ScannerBackendTerrain")
include("CivVAccess_ScannerBackendGeography")
include("CivVAccess_ScannerBackendRecommendations")
include("CivVAccess_ScannerBackendWaypoints")
include("CivVAccess_ScannerBackendTargets")
include("CivVAccess_ScannerSnap")
include("CivVAccess_ScannerSearch")
include("CivVAccess_ScannerInput")
include("CivVAccess_ScannerNav")
include("CivVAccess_ScannerHandler")
-- Scanner directional beep: shares the proxy audio bank with Beacons /
-- PlotAudio. Loaded after ScannerNav because ScannerNav.formatInstance is
-- where the per-cycle beep call sits.
include("CivVAccess_ScannerBeep")
-- Bookmarks loads after the scanner: jumpTo calls ScannerNav.markPreJump
-- so backspace returns work. BaselineHandler.create pulls the bindings
-- at LoadScreenClose, which fires after every include here completes.
include("CivVAccess_Bookmarks")
-- MessageBuffer must load before the producers below so their append
-- callsites resolve to the live module. Cleared on every onInGameBoot
-- so a load-from-game session starts with an empty review buffer.
include("CivVAccess_MessageBuffer")
-- HotseatMessageBuffer manipulates civvaccess_shared.messageBuffer on
-- every active-player change, so it loads after MessageBuffer (whose
-- installListeners initializes that slot to nil at boot).
include("CivVAccess_HotseatMessageBufferRestore")
include("CivVAccess_NotificationAnnounce")
-- LekModAlertAnnounce speaks LekMod custom-civ ability feedback, re-raised at
-- its push site on LuaEvents.CivVAccessLekModAlert by the vendored per-civ
-- Lekmod_<civ>.lua shadows (NOT a listener on Events.GameplayAlertMessage,
-- which the engine floods with already-announced combat / diplo floats). The
-- Community Patch Worker Planner notices and FireTuner refusal arrive the same
-- way on LuaEvents.CivVAccessVendorAlert. Inert on vanilla. Loads after
-- MessageBuffer (it appends) and NotificationAnnounce (sibling announcer).
include("CivVAccess_LekModAlertAnnounce")
-- ShadowedTextPopupAnnounce opens a dismiss menu for text popups shadowed by a
-- mod's own TextPopup.lua (the restyled Firaxis scenarios), staying out of the
-- way while TextPopupAccess owns the popup. Loads after MessageBuffer (it
-- appends) and after RewardReview, which reviews the menu's message.
include("CivVAccess_RewardReview")
include("CivVAccess_ShadowedTextPopupAnnounce")
-- MP-only fallback: networked multiplayer suppresses three reward popups
-- engine-side, so the standard *PopupAccess wrappers don't fire. This
-- module routes those three events to speech via engine fork hooks
-- (goody hut, barb camp) and Events.NaturalWonderRevealed. No-op in SP
-- and hot seat, where the popup path covers it.
include("CivVAccess_MultiplayerRewards")
include("CivVAccess_MultiplayerTurnEnd")
-- Simultaneous-turns MP: alerts when the engine quietly pulls your submitted
-- turn back while the game is waiting on you alone. Polls via a TickPump
-- subscriber so it keeps watching while you are off in a screen.
include("CivVAccess_MPEndTurnReminder")
include("CivVAccess_ForeignUnitSnapshot")
include("CivVAccess_RevealAnnounce")
-- MassNames (player-named landmasses / oceans) rides the same fork reveal
-- hook as RevealAnnounce and appends merge lines to MessageBuffer, so it
-- loads after both. CursorCore and the geography backend reach it at
-- speech time via the global.
include("CivVAccess_MassNames")
include("CivVAccess_ForeignUnitWatch")
include("CivVAccess_ForeignClearWatch")
include("CivVAccess_CombatLog")
include("CivVAccess_UnitMoveLog")
include("CivVAccess_CameraTracker")
-- ChatBuffer ingests Events.GameMessageChat from WorldView's env so the
-- listener survives load-from-game regardless of DiploCorner child-Context
-- re-init behavior. ChatAccess (in DiploCorner's env) handles the panel
-- UI; both share state via civvaccess_shared._inGameChatLog.
include("CivVAccess_ChatBuffer")
-- MCP bridge: answers file-RPC queries from the external MCP server via a
-- TickPump subscriber. Read-only; inert unless a request file appears.
include("CivVAccess_Rpc")
-- Debug-only dev server (docs/llm-docs/dev-server.md); returns at its first
-- line unless the proxy enabled it. Registers WorldView as an eval target and
-- the in-game request server.
include("CivVAccess_DevServer")

-- Track the WorldView Context include count across the session. The first
-- include happens during pre-game setup (before LoadScreenClose); subsequent
-- includes are triggered by load-game-from-game, which clears every
-- in-game Context's env and re-initializes a few of them, including
-- WorldView. The counter is a session-wide breadcrumb that distinguishes
-- "first install" from "re-init #N" in Lua.log -- helpful when a contributor
-- is diagnosing why a feature stopped working after a load-from-game.
civvaccess_shared.bootCount = (civvaccess_shared.bootCount or 0) + 1
-- True from LoadScreenClose until the next WorldView include (a new game's
-- setup or a load-from-game). In-game Contexts boot, and some show, during
-- the pre-game setup flow; screens that must not announce then gate on it.
civvaccess_shared.gameLive = false
-- This include's generation, captured as an upvalue for the onInGameBoot
-- guard below. A later WorldView re-create bumps the shared counter past it,
-- marking this Context's deferred listener stale. Upvalue, not a global, so it
-- survives the env kill a load-from-game inflicts on the prior generation.
local myGeneration = civvaccess_shared.bootCount
local bootSuffix
if civvaccess_shared.bootCount == 1 then
    bootSuffix = "(install)"
else
    bootSuffix = "(re-init #" .. civvaccess_shared.bootCount .. ")"
end

-- Engine fork probe. Several mod features call fork-added Lua bindings
-- bare (no pcall, no feature gate): UnitTargetMode does GeneratePath /
-- GetPath / GetBestBuildRoute / HasLineOfSight; UnitControlMovement does
-- GeneratePath; UnitControlSelection does Game.GetCycleUnits; etc. On a
-- vanilla DLL deploy (e.g. ./deploy.ps1 -SkipEngine on a fresh install,
-- or a sighted MP partner machine that hasn't been deployed against)
-- those calls raise method-not-found errors that the engine's per-
-- listener catch swallows -- the user gets no speech with no log line
-- unless LoggingEnabled=1. This probe runs once per WorldView Context
-- include and emits one line so a contributor reading Lua.log sees the
-- missing-fork case immediately. Game methods are the canary: if they're
-- present, the fork is deployed and the Unit / Plot bindings resolve too.
if EngineData.forkPresent() then
    Log.info("CivVAccess_Boot: engine fork bindings present " .. bootSuffix)
else
    Log.warn(
        "CivVAccess_Boot: engine fork DLL not deployed "
            .. bootSuffix
            .. " -- move-target preview, build-route preview, ranged-strike "
            .. "LoS, unit cycler, and path-failure diagnostic will silently fail. "
            .. "Run ./deploy.ps1 (without -SkipEngine) to install."
    )
end

-- Publish mod modules to other in-game Contexts. Civ V sandboxes Lua
-- globals per Context, so the modules loaded above are invisible in
-- CityView / popup / sub-screen Contexts even though they share a
-- lua_State. civvaccess_shared is the engine-wide bridge (proxy-injected
-- into every Context's globals); storing the module tables on it gives
-- other Contexts the same singleton handles rather than forcing them to
-- re-include and fragment state (Cursor._x, ScannerNav._snapshot, etc.).
-- Consumers capture refs into locals at file-scope and nil-guard the
-- value in case Boot hasn't completed (edge: pre-game setup Context).
civvaccess_shared.modules = civvaccess_shared.modules or {}
civvaccess_shared.modules.EngineData = EngineData
civvaccess_shared.modules.Waypoints = Waypoints
civvaccess_shared.modules.Cursor = Cursor
civvaccess_shared.modules.ScannerNav = ScannerNav
civvaccess_shared.modules.ScannerHandler = ScannerHandler
civvaccess_shared.modules.SurveyorCore = SurveyorCore
civvaccess_shared.modules.PlotComposers = PlotComposers
civvaccess_shared.modules.HexGeom = HexGeom
civvaccess_shared.modules.CityRangeStrikeMode = CityRangeStrikeMode
civvaccess_shared.modules.GiftMode = GiftMode
civvaccess_shared.modules.UnitControl = UnitControl

-- Boot fires any time the WorldView Context loads (our override of
-- WorldView.lua includes this file). That happens on fresh-game load,
-- on load-game-from-game (WorldView is one of the Contexts the engine
-- reliably re-initializes in that flow, unlike TaskList), and also
-- during the pre-game setup flow. Civ V runs the entire session on one
-- lua_State, so there's no state-level discriminator.
-- Events.LoadScreenClose is the reliable "we are actually in a game now"
-- signal; defer the in-game boot actions to it.
local function onInGameBoot()
    -- A single load can create the WorldView Context more than once (the
    -- engine occasionally re-creates it mid-load -- see "re-init #N" in the
    -- breadcrumb above). Each creation registers its own live LoadScreenClose
    -- listener, so without this guard onInGameBoot runs once per creation and
    -- every installListeners call below stacks a duplicate live listener --
    -- the intermittent double-speech (a unit selection, a turn change, etc.
    -- spoken twice for the rest of the session). Only the newest creation
    -- proceeds: a later include bumped the shared counter past myGeneration.
    -- Load-from-game still re-runs fully -- the fresh Context bumps the
    -- counter and its own listener matches.
    if civvaccess_shared.bootCount ~= myGeneration then
        Log.debug("in-game boot superseded by a newer WorldView Context, skipping")
        return
    end
    Log.info("in-game boot")
    civvaccess_shared.gameLive = true
    -- Defensive: clear scoped-cursor hooks in case a prior session (same
    -- lua_State, different game via main-menu exit / reload) left them set
    -- through an aborted sub-handler push. A dangling mapScope would reject
    -- every Cursor.move with "edge of range" until this Context reloads.
    civvaccess_shared.mapScope = nil
    civvaccess_shared.mapAnnouncer = nil
    -- Clear any directional scanner scope from a prior game in this
    -- lua_State so it doesn't silently filter a fresh game's scanner.
    civvaccess_shared.scannerDirection = nil
    -- Menu cue bank seats first: PlotAudio / Beacons / ScannerBeep below
    -- collectively claim ~31 of the proxy's 48 slots, and BaseMenu's cues
    -- (menu_wrap, drillable) otherwise lazy-load on first wrap / first
    -- Group landing. A user who navigates the front-end menus before this
    -- point seats menu_wrap then; drillable typically isn't touched until
    -- in-game, and on a saturated bank audio.load returns nil and the cue
    -- is silent for the session.
    BaseMenu.preloadCues()
    PlotAudio.loadAll()
    -- Beacons share the proxy's audio bank; load_voice allocations are
    -- session-scoped (kept across games) but activation state must reset
    -- per game / per hot-seat player so a stale active flag doesn't point
    -- a beacon at a previous bookmark cell.
    Beacons.loadAll()
    Beacons.resetForNewGame()
    ScannerBeep.loadAll()
    -- Re-apply persisted master volume and beacon master volume. The
    -- front-end boot pushes these once per session so menu sounds play
    -- at the user-configured level from the main menu onward; this
    -- second push covers load-from-game (in-game Contexts re-init with
    -- fresh envs and a fresh civvaccess_shared was not affected, but
    -- pushing again is cheap and makes this Context's contract local).
    -- The two faders drive independent mixer groups in the proxy, so
    -- they restore in either order.
    VolumeControl.restore()
    BeaconVolume.restore()
    TaskList.resetForNewGame()
    -- Bookmarks persist via Modding.OpenUserData scoped by map seed and
    -- active player. Hydrate before any binding can fire so Shift+digit
    -- jumps and Alt+digit directions resolve against the saved cells.
    -- A different map's seed yields an empty hydrate; same map round-
    -- trips its slots from disk.
    Bookmarks.hydrateForCurrentGame()
    -- Start every game (and load-from-game) in map-bookmark mode. The mode
    -- flag lives on civvaccess_shared, which survives the env kill, so
    -- without this reset a prior session's unit mode would silently carry
    -- over with no visible cue.
    Bookmarks.resetMode()
    -- Squad layer (CP/VP only). Hydrate the owner-local roster for this game
    -- and reset the map-mode focus, then reconcile the roster against the
    -- live engine squad numbers: a save whose membership survived but whose
    -- OpenUserData store was lost still surfaces its squads. Gated on
    -- squadsAvailable() so the whole block is a no-op on vanilla / LekMod.
    if EngineData.squadsAvailable() then
        SquadRoster.hydrateForCurrentGame()
        SquadFocusCore.reset()
        local player = Players[Game.GetActivePlayer()]
        if player ~= nil then
            local seen, nums = {}, {}
            for unit in player:Units() do
                local n = EngineData.squadNumber(unit)
                if n >= 0 and not seen[n] then
                    seen[n] = true
                    nums[#nums + 1] = n
                end
            end
            SquadRoster.reconcile(nums)
        end
    end
    -- Baseline and Scanner are the floor of the in-game stack: Baseline
    -- owns map / unit / turn keys and is the capturesAllInput barrier;
    -- Scanner sits one above for category cycling. They are not modal
    -- pushes, so they go in at positions 1 and 2 rather than on top.
    -- This matters when a popup pushed itself before LoadScreenClose
    -- fired: hotseat's PlayerChange shows during the load-screen-to-game
    -- transition and is on the stack by the time this listener runs.
    -- push would bury PlayerChange (Scanner becomes active and its
    -- bindings reach InputRouter first; PlayerChange's Esc / Enter / item
    -- bindings never fire). insertAt at the bottom keeps PlayerChange on
    -- top where it belongs. removeByName first clears the prior game's
    -- dead-env Baseline / Scanner closures on a load-from-game transition.
    -- purgeDeadEnv covers the harder case: pre-game-to-in-game can leave
    -- a front-end handler (WaitingForPlayers, LoadScreen) at the top of
    -- the stack with its owning Context's env wiped. Without eviction,
    -- that handler's capturesAllInput=true and its dead-env bindings
    -- swallow every key the user presses on the map.
    HandlerStack.purgeDeadEnv()
    HandlerStack.removeByName("Baseline")
    HandlerStack.removeByName("Scanner")
    -- The boot line goes first: it answers Begin on the load screen, so it
    -- interrupts the load screen's speech. Scanner's "map mode" follows it
    -- instead of cutting it off; the turn-start lines (selected unit,
    -- reveals) queue behind both.
    SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_BOOT_INGAME"))
    local scanner = ScannerHandler.create()
    scanner.mapModeKind = SpeechPipeline.MORE
    HandlerStack.insertAt(BaselineHandler.create(), 1)
    HandlerStack.insertAt(scanner, 2)
    -- Only the boot activation follows the boot line. When a popup already
    -- sits on top (hotseat PlayerChange) Scanner was not activated here, and
    -- its later re-exposure speaks as usual.
    scanner.mapModeKind = nil
    TickPump.install(ContextPtr)
    Cursor.init()
    -- Ahead of every consumer: it clears the deferred-hook handler table that
    -- RevealAnnounce / MassNames / UnitMoveLog register into below, and arms
    -- the drain that feeds them.
    EngineEvents.installListeners()
    UnitControl.installListeners()
    Turn.installListeners()
    HotseatCursor.installListeners()
    Bookmarks.installListeners()
    Beacons.installListeners()
    MessageBuffer.installListeners()
    HotseatMessageBuffer.installListeners()
    NotificationAnnounce.install()
    LekModAlertAnnounce.install()
    ShadowedTextPopupAnnounce.install()
    MultiplayerRewards.installListeners()
    MultiplayerTurnEnd.installListeners()
    MPEndTurnReminder.installListeners()
    RevealAnnounce.installListeners()
    -- Hydrates this game's names and rebuilds the mass membership map from
    -- the revealed set -- every load boundary invalidates the prior map
    -- (an earlier save has fewer tiles revealed, another game a different
    -- map), so this must run fresh here rather than trust survived state.
    MassNames.installListeners()
    ForeignUnitWatch.installListeners()
    ForeignClearWatch.installListeners()
    CombatLog.installListeners()
    UnitMoveLog.installListeners()
    CameraTracker.install()
    ChatBuffer.installListeners()
    Rpc.installListeners()
end

-- Register a fresh LoadScreenClose listener on every Boot include. WHY
-- not install-once: Civ V clears the env table of every Context on
-- load-game-from-game (every global, including engine builtins like
-- `UI`, becomes nil to closures still holding that env). A listener
-- registered in a prior game is stranded with a dead env and silently
-- throws on its first global access. The civvaccess_shared flag
-- protecting it would stay true (civvaccess_shared itself is a shared
-- table that survives), so an install-once guard would block the new
-- Context from ever registering a live listener. Dead listeners
-- accumulate (Events.X.Remove is unverified), but the engine catches
-- per-listener throws so the live one still runs.
if
    Log.installEvent(
        Events,
        "LoadScreenClose",
        Log.safeListener("CivVAccess_Boot.onInGameBoot", onInGameBoot),
        "CivVAccess_Boot",
        "in-game boot will not fire"
    )
then
    Log.info("CivVAccess_Boot: registered LoadScreenClose listener " .. bootSuffix)
end
