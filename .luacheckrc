-- luacheck config for Civ-V-Access.
-- Run from the repo root:  luacheck src tests
-- Civ V's embedded Lua is 5.1; keep std to that.

std          = "lua51"
codes        = true       -- include W-codes in output so warnings can be ignored precisely
max_line_length = false   -- Civ V UI Lua has long localized strings; line length isn't useful here
cache        = true       -- stash results under .luacheckcache

-- Global ignores:
--   212        unused argument. Civ V UI callbacks (ShowHideHandler(bIsHide,
--              bIsInit), widget callbacks (self,menu), RegisterCallback(void1,
--              void2)) have engine-fixed signatures; a no-op handler that
--              receives but ignores its args is the norm, not a bug. W211
--              (unused local variables and functions) stays active, which is
--              where the real dead-code signal is.
--   211/_.+   unused locals whose name starts with an underscore. Convention
--              for "intentionally discarded multi-return slot" (e.g.
--              `local plot, _x, _y = cursorPlot()` keeps only `plot`). Naked
--              `_` would collide on multiple discards in one assignment.
ignore = { "212", "211/_.+" }

-- Engine globals. The game injects these into every UI Lua context. They are
-- effectively read-only from mod code; assigning to them would replace the
-- engine table, so treat assignments as warnings.
read_globals = {
    -- Context + control tree
    "ContextPtr", "Controls",

    -- Event buses (both expose .Add / .Remove)
    "Events", "LuaEvents",

    -- Localization
    "Locale", "L",

    -- UI surface
    "UI", "UIManager", "InstanceManager",

    -- Input
    "Mouse", "Keys", "InputTypes",

    -- Game world
    "Game", "Map", "Players", "Teams",
    "GameInfo", "GameInfoTypes", "GameDefines", "PreGame",

    -- Enums
    "DirectionTypes", "PlotTypes", "FeatureTypes", "TerrainTypes",
    "ResourceTypes", "ResourceUsageTypes", "ImprovementTypes",
    "RouteTypes", "YieldTypes",
    "DomainTypes", "CombatPredictionTypes",
    "VictoryTypes", "PolicyBranchTypes", "GameOptionTypes",
    "ButtonPopupTypes", "ContentType", "SlotStatus", "ActivityTypes",
    "InterfaceModeTypes", "MissionTypes", "GameMessageTypes",
    "ActionSubTypes", "GameInfoActions", "EndTurnBlockingTypes",
    "TaskTypes", "InfluenceLevelTypes",
    "OrderTypes", "ReligionTypes", "CityUpdateTypes",
    "MinorCivPersonalityTypes",

    -- Platform / session / content
    "Modding", "Matchmaking", "Network", "Steam", "SaveFileList",
    "ContentManager", "OptionsManager", "Path", "DB", "Script",

    -- VFS include (stem-based; not the same as Lua require)
    "include",

    -- Tolk: proxy-injected. `tolk` is the canonical binding; `Tolk` is an
    -- occasional alias seen in the engine. Speech should still go through
    -- SpeechEngine, but the raw tables are globals.
    "tolk", "Tolk",

    -- miniaudio: proxy-injected binding for the per-hex audio cue layer.
    -- Read-only from mod code; tests/run.lua overrides it with a capture
    -- stub (see the tests-section globals entry for the write permission).
    "audio",

    -- System-browser binding: proxy-injected. browser.open(url) launches the
    -- OS default browser via ShellExecute; used by the Help overlay's More
    -- Help links. Read-only from mod code.
    "browser",

    -- MCP-bridge mailbox binding: proxy-injected. rpc.poll() / rpc.respond()
    -- move request / response files for the external MCP server; only
    -- CivVAccess_Rpc.lua should touch it. Read-only from mod code; the
    -- offline suite stubs it (see the tests-section entry).
    "rpc",

    -- Debug dev-server binding: proxy-injected only when the dev server is
    -- enabled (marker file / env var), absent otherwise. Only
    -- CivVAccess_DevServer.lua and the Log wrapper touch it; the offline
    -- suite stubs it (see the tests-section entry).
    "devserver",

    -- Proxy-injected modifier-key probe (GetAsyncKeyState-backed). Read-only
    -- from mod code; tests monkey-patch it (see the tests-section entry).
    "civvaccess_keys",

    -- Engine hex-geometry helpers injected by WorldView / camera code.
    -- CameraTracker uses them to convert grid coords to world coords;
    -- ToGridFromHex inverts ToHexFromGrid and is used by RevealAnnounce
    -- to map FOW hex coords back to plot coords.
    "HexToWorld", "ToHexFromGrid", "ToGridFromHex",

    -- Engine vector constructor. MapHighlight builds its ring colors with it
    -- (Vector4 doubles as an RGBA color); base WorldView / InGame use it the
    -- same way for hex-highlight colors.
    "Vector4",

    -- Gameplay-side event bus exposed by the engine fork. Distinct from
    -- the UI-side Events / LuaEvents buses; carries gameplay events
    -- (CivVAccessPlotRevealed, etc.) that fire from the C++ side.
    "GameEvents",

    -- Chat target enum used by Network.SendChat and the chat receive
    -- callback to discriminate team/player/all messages.
    "ChatTargetTypes",

    -- CityView tooltip helpers (InfoTooltipInclude pulls them in via the
    -- CityView Context's include chain). CityStats reads them at speech
    -- time to produce the per-yield breakdown lines.
    "GetProductionTooltip", "GetFoodTooltip", "GetGoldTooltip",
    "GetScienceTooltip", "GetCultureTooltip", "GetFaithTooltip",
    "GetTourismTooltip",
}

-- Mod-authored module globals. Each file defines one of these at top level;
-- other files read them after include(). Listing them here lets luacheck
-- warn on typos (e.g. `Scaner.foo`) while allowing the expected top-level
-- assignments and cross-file reads.
--
-- Base-game globals our wrappers interact with also go here rather than in
-- read_globals because the wrappers follow Civ V's chaining pattern (capture
-- the old InputHandler / ShowHideHandler / OnBack / ..., install a new one
-- that delegates to it). Both the read and the write are intentional, so a
-- read-only annotation would produce noise on every wrapper.
globals = {
    -- Proxy-injected cross-Context shared state table (mod-writable)
    "civvaccess_shared",

    -- Community Patch's InfoTooltipInclude adds a border-growth breakdown
    -- helper; CityStats feature-detects it (nil on vanilla) and the offline
    -- suite stubs it, so it needs write access, not read_globals.
    "GetBorderGrowthTooltip",

    -- LekMod's InfoTooltipInclude adds a golden-age-points breakdown helper;
    -- CityStats feature-detects it (nil on vanilla / VP), same shape as the
    -- border-growth helper above.
    "GetGoldenAgePointsTooltip",

    -- Shared modules (UI/Shared/)
    "HandlerStack", "InputRouter", "KeyLayout", "TickPump", "BaselineHandler",
    "SpeechEngine", "SpeechPipeline", "TextFilter", "Text", "PluralRules",
    "Log", "Help", "Nav", "Icons", "StringsLoader",
    "PickerReader", "PullDownProbe", "TypeAheadSearch",
    "BaseMenu", "BaseMenuItems", "BaseMenuTabs", "BaseMenuHelp", "BaseMenuEditMode",
    "BaseMenuNumberEntry", "EditCapture",
    "BaseTable", "TabbedShell", "RewardReview",
    "CityStats",
    "DealLabel",
    "LeaderDescription", "GreatWorkDescription", "NaturalWonderDescription",
    "VictoryDescription", "WonderDescription", "CongressDescription",
    "EraDescription",
    "MPGameSetupShared", "SavedGameShared",
    "InstalledPanel", "LoadMenu", "LoadReplayMenu", "Lobby", "SaveMenu",
    "CivDetails", "Civilopedia", "CivilopediaCategory", "PediaSearch",
    "AudioCueMode", "VolumeControl", "Settings", "Verbosity",
    "CameraTracker", "NavigableGraph", "MapGenProgress",

    -- InGame modules
    "EngineData", "EngineEvents",
    "Cursor", "CursorActivate", "CursorPedia", "HexGeom", "Pathfinder",
    "MapHighlight",
    "RoutePathfinder", "PathDiagnostic",
    "PlotComposers", "PlotSections", "PlotSectionRiver", "PlotSectionUnits",
    "PlotAudio",
    "EmpireStatus",
    "ScannerCore", "ScannerHandler", "ScannerInput", "ScannerNav",
    "ScannerSearch", "ScannerSnap", "ScannerBeep", "ScannerFavorites",
    -- Beacon and beacon-derived modules. Beacons owns the looping bookmark
    -- voices; ScannerBeep shares its pan/pitch/volume math and reads the
    -- two slider modules' values live to stay in sync with user tuning.
    "Beacons", "BeaconRange", "BeaconVolume",
    "ScannerBackendCities", "ScannerBackendImprovements",
    "ScannerBackendGeography",
    "ScannerBackendRecommendations",
    "ScannerBackendResources", "ScannerBackendSpecial", "ScannerBackendTerrain",
    "ScannerBackendUnits", "ScannerBackendWaypoints", "ScannerBackendWorkedTiles",
    "ScannerBackendYields", "ScannerBackendTargets",
    -- Valid-target lists shared by the map pickers and the targets backend.
    "TargetPlots",
    "SurveyorCore",
    "CitySpeech",
    "CityRangeStrikeMode",
    "CityViewHexMap", "CityViewProduction", "CityViewHub",
    "GiftMode",
    "ChooseProductionLogic", "ChooseTechLogic", "ProductionHelpText", "BuildingInvest",
    "BeliefAdvisor",
    "NotificationAnnounce", "LekModAlertAnnounce", "ShadowedTextPopupAnnounce",
    "LekModChat", "LekModDraft",
    "Recommendations",
    "SocialPolicyLogic",
    "TechTreeLogic",
    "EspionageVP",
    "DiploCommon",
    "TradeLogicAccess", "TradeLogicAvailable", "TradeLogicOffering", "TradeRouteRow",
    "ReplayGraphRows",
    "LeagueOverviewRow", "LeagueOverviewVote", "LeagueOverviewProposal",
    "TaskList",
    "ScenarioRegistry", "ScenarioBriefing",
    "GameScreens", "LaunchBar",
    "Turn", "TurnTimer",
    "UnitSpeech", "UnitActionMenu", "UnitTargetMode", "UnitControl", "AirGroupActions", "MoveAndAct",
    "UnitControlCombat", "UnitControlMovement", "UnitControlSelection",
    -- Squad layer (Community Patch / Vox Populi only).
    "SquadRoster", "SquadSpeech", "SquadFocusCore",
    "SquadMapMode", "SquadMoveMode", "SquadMenuCore",
    "Bookmarks", "Waypoints", "MassNames",
    "MessageBuffer", "ChatBuffer", "CombatLog", "UnitMoveLog",
    "RevealAnnounce", "ForeignUnitSnapshot", "ForeignUnitWatch", "ForeignClearWatch",
    "HotseatCursor", "HotseatMessageBuffer", "MultiplayerTurnEnd",
    "MultiplayerRewards", "MPEndTurnReminder",
    "Rpc", "DevServer",

    -- Base-game helpers pulled in by TechTree's include chain
    -- (TechHelpInclude.lua defines GetHelpTextForTech). Our TechTreeLogic
    -- reads it; tests monkey-patch it, so it lives here rather than in
    -- read_globals.
    "GetHelpTextForTech",

    -- Base-game production help-text helpers from CityView's
    -- InfoTooltipInclude.lua. ProductionHelpText reaches into them at
    -- speech time; the production_help_text suite monkey-patches them.
    "GetHelpTextForBuilding", "GetHelpTextForUnit", "GetHelpTextForProject",

    -- User-preference module (Shared/)
    "Prefs",

    -- Test / polyfill surface
    "Polyfill",

    -- String tables loaded by the Text module
    "CivVAccess_Strings",

    -- Civ V UI Context convention: every screen defines these at module
    -- scope; base files install them and our *Access wrappers frequently
    -- replace them with a chaining version that calls the captured prior.
    -- OnStagingUpdate is LekMod's name for the StagingRoom per-frame update.
    "InputHandler", "ShowHideHandler", "OnUpdate", "OnStagingUpdate",

    -- Base-game handler functions our wrappers chain onto. Sourced from the
    -- base .lua files we ship but don't lint (MainMenu, OtherMenu, LoadMenu,
    -- ModsBrowser, StagingRoom, OptionsMenu, SaveMenu, SelectMapType, ...).
    -- Kept as writable since several wrappers replace-and-chain.
    "OnBack", "OnOK", "OnCancel", "OnStart", "OnExitGame", "OnShowHide",
    "OnCountdownYes", "OnCountdownNo", "OnCategory", "OnSenarioCheck",
    "OnEditBoxChange", "OnGraphicsChangedOK",
    "BackButtonClick", "HallOfFameClick", "ViewReplaysButtonClick",
    "CreditsClicked", "LeaderboardClick", "CivilizationSelected",
    "NavigateBack", "HandleExitRequest",
    "SetSelected", "SortByName", "SortByLastModified",
    "ShowResolutionCountdown", "ShowLanguageCountdown",
    "StartCountdown", "StopCountdown",
    -- Community Patch bodies that drive a Context's SetUpdate themselves:
    -- LoadScreen's CompleteGameInit (called once its deferred map layout
    -- ends) and WorldView's MassedStrikeUpdate, whose run is live while
    -- g_MassedStrike is set. Wrapped so TickPump survives them.
    "CompleteGameInit", "MassedStrikeUpdate", "g_MassedStrike",
    -- Vox Populi WorldView's aircraft ordering helpers, read by
    -- AirGroupActions for the group aircraft commands.
    "getOrderedAircraft", "highHpThenHighLevelFirst", "lowHpFirst",
    "Validate", "ValidateText", "View",
    "RefreshDLC", "RefreshMods", "SetupFileButtonList",
    "SortAndDisplayListings", "ModListPreamble", "DEFAULT_BACKGROUND",

    -- Base-game state tables and module singletons we read at speech time.
    -- These are defined in the base .lua files and live in the shared
    -- lua_State for the duration of the screen.
    "PopupPriority", "GameTypes", "MapUtilities",
    "g_CurrentSort", "g_SortOptions", "g_iSelected",
    "g_FileList", "g_SlotInstances", "g_SavedGames",
    "g_SavedGameModsRequired", "g_SavedGameDLCRequired",
    "g_ReplayModsRequired", "g_ReplayDLCRequired",
    "g_ScenarioList", "g_TutorialEntries", "g_ModList", "g_SortedMods",
    "g_GameOptionsManager", "g_DropDownOptionsManager",
    "g_VictoryCondtionsManager", "g_fCountdownTimer",
    "sortedList",
    -- StagingRoom's light-return flag (LekMod's own; our vanilla / CP
    -- StagingRoom overrides honor it too). StagingRoomAccess sets it on a
    -- Ctrl+I pedia trip's hide.
    "g_SkipStagingFullRefresh",

    -- Civilopedia article-history triple: promoted to globals in our
    -- CivilopediaScreen.lua override so the accessibility wiring can read
    -- the current article during Alt+Left / Alt+Right navigation and
    -- write the cursor as it steps through history.
    "currentTopic", "endTopic", "listOfTopicsViewed",

    -- LekMod's staging-room civ draft. The Draft_* entry points and the
    -- g_Draft* state tables are defined by Lekmod_staging_draft.lua, which
    -- StagingRoom.lua includes; LekmodVersion carries the protocol prefixes,
    -- and LekmodDrafter (Lekmod_drafter.lua) the rules' civ filter.
    -- All absent off LekMod, which is why the layer feature-detects them, and
    -- the protocol wrapper replaces Draft_HandleProtocol, so they are writable
    -- rather than read-only.
    "LekmodVersion", "LekmodDrafter",
    "Draft_ApplyBanSelection", "Draft_AllHumansBanReady", "Draft_GetPoolForPlayer",
    "Draft_GetTakenBans", "Draft_HandleProtocol", "Draft_IsHistoryOnly",
    "Draft_OnBanSwapClick", "Draft_OnCreateDraft", "Draft_OnDelegateBanControl",
    "Draft_OnDraftCivIconClicked", "Draft_OnDraftRulesTab", "Draft_OnOptionsTab",
    "Draft_OnPlayersTab", "Draft_OnResetDraft", "Draft_OnRestorePreviousDraft",
    "Draft_UpdatePageTabView",
    "g_DraftBanHostControl", "g_DraftBanReady", "g_DraftBans", "g_DraftLocked",
    "g_DraftRules", "g_DraftSwapDesire", "g_PendingBan", "g_PreviousDraftSnapshot",
}

-- Per-directory overrides.
files["tests/"] = {
    -- Tests dofile the polyfill before each suite, which populates engine
    -- enums / tables into the runner's global env. They also assign Log
    -- and SpeechEngine as capturing stubs, and individual suites monkey-
    -- patch Events.* / Game.* to drive code paths. Allow those writes.
    globals = {
        "Events", "Game", "Map", "Players", "Teams",
        "GameInfo", "GameInfoTypes", "GameDefines",
        "Locale", "UI", "Controls", "ContextPtr",
        "Mouse", "Keys",
        "DirectionTypes", "PlotTypes", "FeatureTypes", "TerrainTypes",
        "ResourceTypes", "ResourceUsageTypes", "ImprovementTypes",
        "RouteTypes", "YieldTypes",
        "DomainTypes", "ActivityTypes", "EndTurnBlockingTypes",
        -- Engine tables whose fields the suites monkey-patch. These are
        -- read-only at top level; tests need write access to drive code
        -- paths (e.g. turn_test flips PreGame.IsMultiplayerGame to cover
        -- both SP and MP endturn dispatch).
        "PreGame", "Network", "OptionsManager",
        -- victory_progress_test replaces Matchmaking wholesale to drive the
        -- host kick column (IsHost / KickPlayer).
        "Matchmaking",
        -- Modding.OpenUserData stubbed by bookmarks_test to control the
        -- per-mod user-data path; UIManager.DequeuePopup stubbed by
        -- economic_overview_test to capture popup-close calls.
        "Modding", "UIManager",
        -- Engine enum the suites stub to drive popup dispatch tests.
        "ButtonPopupTypes",
        -- Minor-civ personality enum the multiplayer-rewards suite stubs to
        -- drive the city-state gift personality clause.
        "MinorCivPersonalityTypes",
        -- PopupBoot-provided close hook; proposal_chart_popup_test stubs it so
        -- the captured Yes / No vote items can be activated without a Context.
        "OnClose",
        -- TextPopup's close handler; the shadowed-text-popup suite stubs it
        -- to load TextPopupAccess without a Context.
        "OnCloseButtonClicked",
        -- The policy screen's switch-ideology function; the social-policy
        -- suite stubs it to see whether the switch row asks for a switch.
        "ChooseChangeIdeology",
        -- The pantheon screen's pick and confirm functions and the confirm
        -- sub-menu helper; the choose-pantheon suite stubs them to drive a
        -- pick without a Context.
        "SelectPantheon", "OnYes", "ChooseConfirmSub",
        -- The religion overview's own functions in Conquest of the New World
        -- Deluxe's copy; the religion-overview suite stubs them as that copy
        -- defines them.
        "GetMyReligion", "GetReligiousStatus",
        -- Engine enums only the ChooseProduction suite needs; shimmed in
        -- that suite's setup rather than in the polyfill.
        "OrderTypes", "AdvisorTypes",
        -- Engine enum the empire-status suites stub to cover GameOption-
        -- gated branches (NO_SCIENCE / NO_HAPPINESS / NO_RELIGION /
        -- NO_POLICIES). Read-only at top level; suites need write access.
        "GameOptionTypes",
        -- Engine enum stubbed by the empire-status suites to drive the
        -- city-state influence-level branches.
        "InfluenceLevelTypes",
        -- Engine hex-coord helper read by RevealAnnounce; the suite
        -- installs a stub so coordinates round-trip predictably.
        "ToGridFromHex",
        -- Gameplay-side event bus injected by the engine fork. The
        -- reveal-announce suite stubs it to drive the first-reveal
        -- code path without a live game.
        "GameEvents",
        -- Proxy-injected miniaudio binding. run.lua installs a capture
        -- stub before each suite; declaring it writable here lets the
        -- stub assignment and monkey-patches pass without warnings.
        "audio",
        -- Proxy-injected modifier-key probe. input_router_test installs
        -- a stub table to drive Shift/Ctrl/Alt branches deterministically.
        "civvaccess_keys",
        -- Proxy-injected MCP-bridge mailbox. rpc_test installs a capture
        -- stub to feed requests in and inspect the JSON replies.
        "rpc",
        -- Proxy-injected dev-server binding. dev_server_test installs a
        -- capture stub to feed requests in and inspect the replies.
        "devserver",
        -- Mod modules the test suites exercise directly.
        "UnitSpeech", "Pathfinder", "RoutePathfinder",
        "ScannerBackendTerrain", "EmpireStatus",
        "LeagueOverviewRow",
        -- Wrapper modules that expose their pure helpers globally so tests can
        -- exercise them directly (label / section builders, column specs).
        -- Most *Access wrappers don't expose globals like this; these are the
        -- exceptions with offline-testable logic.
        "EconomicOverviewAccess",
        "VictoryProgressAccess",
        "EspionageOverviewAccess",
        -- Engine `include` is read-only at the project level, but tests
        -- stub it (function() end) before dofile-ing a wrapper so the
        -- wrapper's own include() calls become no-ops.
        "include",
        -- Test-only helper that suite_city_stats stashes on _G so its
        -- per-test setups (GameInfo.Religions = makeIterableTable({...}))
        -- can build engine-shaped iterable tables.
        "makeIterableTable",
        -- The base pedia's two article indexes, promoted to globals in our
        -- CivilopediaScreen override. The find-article suite builds them
        -- the way PopulateList does so Civilopedia.findArticle has a corpus
        -- to resolve against.
        "searchableList", "searchableTextKeyList",
        -- The pedia's category setter and a relationship InstanceManager;
        -- the history suite stands in for the base pedia's article render.
        "SetSelectedCategory", "g_UniqueUnitsManager",
        -- A scenario setup screen's own globals (its civ table under either
        -- name, current picks, the setters a pick commits through, and the
        -- difficulty entries the vendor override or the proxy promotes),
        -- plus the engine DB its side lookup queries; the scenario-setup
        -- suite stubs them as the base screen would define them.
        "DB",
        "ktScenarioCivilizations", "ScenarioCivilizations", "g_CurrentPlayerIndex", "g_CurrentDifficulty",
        "g_CivVAccessDifficultyButtons", "SetPlayerIndex", "DifficultySelected",
    },
    -- Test suites are tables of test_* functions returned via `return M`;
    -- setup helpers and per-test locals are often declared but only used
    -- in a subset of tests in the same file. Relax the strictest warnings
    -- without hiding real bugs.
    ignore = {
        "212",  -- unused argument (test fixtures often accept but ignore args)
        "213",  -- unused loop variable
        "542",  -- empty if branch (placeholder in skeleton tests)
    },
}

-- Our *Access wrappers layer behavior over a specific base-game screen by
-- reading that screen's functions and state tables (every MainMenu has its
-- own OnBack / g_FileList / SortListingsBy / ReconnectButtonClick / ...).
-- Whitelisting every base symbol is unsustainable — new bindings appear with
-- each screen we wrap. Silence "accessing undefined variable" for the
-- wrappers only; real typo-catching stays active in the pure-mod modules
-- (ScannerCore, SpeechPipeline, TickPump, etc.) that don't touch base
-- globals.
--
-- luacheck's files keys are glob patterns (Unix-style; ** matches any depth).
files["**/CivVAccess_*Access.lua"]    = { ignore = { "113" } }
files["**/CivVAccess_*Core.lua"]      = { ignore = { "113" } }
files["**/CivVAccess_*Shared.lua"]    = { ignore = { "113" } }
files["**/CivVAccess_FrontendBoot.lua"]   = { ignore = { "113" } }
files["**/CivVAccess_FrontendCommon.lua"] = { ignore = { "113" } }
files["**/CivVAccess_ProbeBoot.lua"]      = { ignore = { "113" } }
files["**/CivVAccess_ModListPreamble.lua"] = { ignore = { "113" } }

-- Screen-companion modules that aren't named *Access but reach into the
-- same Context's base-game globals (TradeLogic siblings read g_Deal /
-- g_iThem / g_iUs / TradeableItems / g_LeagueVoteList; CityViewProduction
-- reads OnHideQueue from CityView). Same rationale as the *Access glob:
-- whitelisting every screen-specific symbol is unsustainable.
files["**/CivVAccess_TradeLogicAvailable.lua"] = { ignore = { "113" } }
files["**/CivVAccess_TradeLogicOffering.lua"]  = { ignore = { "113" } }
files["**/CivVAccess_CityViewProduction.lua"]  = { ignore = { "113" } }
-- VP espionage companion: reaches the EspionageOverview Context's base-game
-- globals and the VP DLL's espionage bindings / GameInfo tables.
files["**/CivVAccess_EspionageOverviewVP.lua"] = { ignore = { "113" } }

-- Polyfill's whole job is to create engine globals when ContextPtr is nil.
-- Every assignment is intentional; suppress the "setting ... global" warnings
-- and the self-shadowing from method definitions inside widget factories.
files["src/dlc/UI/InGame/CivVAccess_Polyfill.lua"] = {
    ignore = {
        "111", "112", "113",  -- set/mutate non-standard global, access undefined
        "121", "122", "131",  -- set read-only global / field, unused read-only global
        "142",                -- set undefined field of global
        "431",                -- shadowing upvalue (method defs inside factories)
    },
}

-- Base-game files we ship as verbatim copies with an include() appended
-- (bootstrap overrides plus screen-level overrides like CityView) contain
-- base-game code we don't control. Don't lint them; just check syntax.
files["src/dlc/UI/InGame/TaskList.lua"]           = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/InGame/InGame.lua"]             = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/InGame/ChangePassword.lua"]     = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/InGame/WorldView/WorldView.lua"] = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/InGame/WorldView/Advisors.lua"]  = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/InGame/WorldView/TradeLogic.lua"] = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/InGame/WorldView/DiploCorner.lua"] = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/InGame/WorldView/MiniMapPanel.lua"] = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/InGame/WorldView/MPTurnPanel.lua"] = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/InGame/CityView/CityView.lua"]  = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/TechTree/TechTree.lua"]         = { ignore = { "1", "2", "3", "4", "5", "6" } }
files["src/dlc/UI/FrontEnd/ToolTips.lua"]         = { ignore = { "1", "2", "3", "4", "5", "6" } }

-- Skip the base-game Lua we ship verbatim. Our CivVAccess_* wrappers pair
-- with each one and layer behavior over it via ContextPtr / LuaEvents; the
-- base file itself is unmodified, so linting it is noise. The rule of thumb:
-- any .lua under src/dlc/UI/ whose name does NOT start with CivVAccess_ is
-- a base-game copy and should be excluded.
exclude_files = {
    "src/dlc/UI/FrontEnd/MainMenu.lua",
    "src/dlc/UI/FrontEnd/ModsMenu.lua",
    "src/dlc/UI/FrontEnd/OtherMenu.lua",
    "src/dlc/UI/FrontEnd/ModsSinglePlayer.lua",
    "src/dlc/UI/FrontEnd/ModsMultiplayer.lua",
    "src/dlc/UI/FrontEnd/ModsError.lua",
    "src/dlc/UI/FrontEnd/SinglePlayer.lua",
    "src/dlc/UI/FrontEnd/MultiplayerSelect.lua",
    "src/dlc/UI/FrontEnd/ScenariosMenu.lua",
    "src/dlc/UI/Options/OptionsMenu.lua",
    "src/dlc/UI/FrontEnd/PremiumContentMenu.lua",
    "src/dlc/UI/FrontEnd/LoadMenu.lua",
    "src/dlc/UI/FrontEnd/LoadReplayMenu.lua",
    "src/dlc/UI/FrontEnd/LoadScreen.lua",
    "src/dlc/UI/FrontEnd/LoadTutorial.lua",
    "src/dlc/UI/FrontEnd/Credits.lua",
    "src/dlc/UI/FrontEnd/EULA.lua",
    "src/dlc/UI/FrontEnd/ExitConfirm.lua",
    "src/dlc/UI/FrontEnd/FrontEndPopup.lua",
    "src/dlc/UI/FrontEnd/JoiningRoom.lua",
    "src/dlc/UI/FrontEnd/LegalScreen.lua",
    "src/dlc/UI/FrontEnd/ContentSwitch.lua",
    "src/dlc/UI/FrontEnd/WaitingForPlayers.lua",
    "src/dlc/UI/FrontEnd/WorldPicker.lua",
    "src/dlc/UI/FrontEnd/GameSetup/",
    "src/dlc/UI/FrontEnd/Modding/",
    "src/dlc/UI/FrontEnd/Multiplayer/",
    "src/dlc/UI/FrontEnd/Scenarios/",
    "src/dlc/UI/InGame/Menus/GameMenu.lua",
    "src/dlc/UI/InGame/Menus/SaveMenu.lua",
    "src/dlc/UI/InGame/Popups/",
    "src/dlc/UI/InGame/LeaderHead/LeaderHeadRoot.lua",
    "src/dlc/UI/InGame/LeaderHead/DiscussionDialog.lua",
    "src/dlc/UI/InGame/LeaderHead/DiploTrade.lua",
    "src/dlc/UI/InGame/WorldView/SimpleDiploTrade.lua",
    "src/dlc/UI/InGame/CivilopediaScreen.lua",
    "src/dlc/UI/InGame/PlayerChange.lua",
    "third_party/",
    ".luacheckcache/",
}
