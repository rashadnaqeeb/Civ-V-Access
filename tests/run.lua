-- Entry point. Aggregates all suites into a single runner and exit code.
-- Invoked by test.ps1 with the repo root as CWD.

local T = require("support")

-- Load the production polyfill to populate engine globals (Locale, etc.).
-- The polyfill's sentinel check keeps it a no-op in-game; here it fires.
dofile("src/dlc/UI/InGame/CivVAccess_Polyfill.lua")
dofile("src/dlc/UI/InGame/CivVAccess_InGameStrings_en_US.lua")
dofile("src/dlc/UI/InGame/CivVAccess_SurveyorStrings_en_US.lua")
dofile("src/dlc/UI/InGame/CivVAccess_ScannerStrings_en_US.lua")
-- Squad strings carry a layout-variant help label (Alt+/), so the keylayout
-- cross-check needs them present regardless of suite order.
dofile("src/dlc/UI/InGame/CivVAccess_SquadStrings_en_US.lua")
dofile("src/dlc/UI/Shared/CivVAccess_PluralRules.lua")
-- UserPrefs must load before any ScannerNav-touching suite so the
-- Prefs.getBool call ScannerNav makes at dofile time to hydrate the
-- auto-move toggle resolves to the real production module. The module
-- self-degrades to returning defaults when Modding is absent (as it is
-- here), so no test stub is needed.
dofile("src/dlc/UI/Shared/CivVAccess_UserPrefs.lua")
-- Verbosity drives the screen-reader-style metadata that BaseMenu and
-- BaseTable announcements append. Loaded here once for every suite.
-- civvaccess_shared.verbosity is forced false so existing speech
-- assertions (which predate the setting) stay valid; suites that test
-- verbose behavior set it true explicitly.
dofile("src/dlc/UI/Shared/CivVAccess_Verbosity.lua")
civvaccess_shared = civvaccess_shared or {}
civvaccess_shared.verbosity = false
-- HexGeom is a pure-math helper used by Cursor.orient (and, later, the
-- scanner's End key). Loading it here ensures the cursor suite's setup()
-- dofile chain can call HexGeom.directionString without each test having
-- to dofile it explicitly.
dofile("src/dlc/UI/InGame/CivVAccess_HexGeom.lua")
-- KeyLayout owns the keyboard-layout VK remap. InputRouter include()s it
-- in-game, but include is a no-op here, so load it once so the input-router
-- and keylayout suites find the global. No load-time deps: it reads
-- civvaccess_shared live and uses numeric VK constants.
dofile("src/dlc/UI/Shared/CivVAccess_KeyLayout.lua")

-- Shared state table that the proxy installs per-Context in-game.
-- HandlerStack and others read it as a module-level reference.
civvaccess_shared = civvaccess_shared or {}

-- Install the canonical base-game Locale.ConvertTextKey (echo plus {N_Tag}
-- substitution, with the base-game format strings suites assert resolved
-- values for -- "Roman Warrior", "major victory"). Defined in support so the
-- runner can re-install it before every case; this initial call covers any
-- module-load code that resolves a key before the first case runs. See
-- T.installBaseLocale for the rationale and the baseGameStrings set.
T.installBaseLocale()

-- Log and SpeechEngine stay as test-owned capturing stubs so suites can
-- monkey-patch them (warn-capture, stop() observation). They're deliberately
-- not in the polyfill: production code owns the real implementations and
-- tests want a seam for inspection.
Log = {
    debug = function() end,
    info = function() end,
    warn = function() end,
    error = function() end,
    check = function(cond, msg)
        if not cond then
            error(msg, 2)
        end
    end,
    -- Mirrors Log.installEvent in src/dlc/UI/Shared/CivVAccess_Log.lua so
    -- production install paths route through the same shape under tests:
    -- when the dispatcher / slot exists, Add the handler; otherwise warn
    -- (through Log.warn so suites patching it still see the call).
    installEvent = function(dispatcher, eventName, handler, scope, missingMsg)
        if dispatcher == nil or dispatcher[eventName] == nil then
            local msg = scope .. ": " .. eventName .. " missing"
            if missingMsg ~= nil then
                msg = msg .. "; " .. missingMsg
            end
            Log.warn(msg)
            return false
        end
        dispatcher[eventName].Add(handler)
        return true
    end,
    -- Mirrors Log.safeListener: wraps fn in a pcall + Log.error breadcrumb.
    safeListener = function(scope, fn)
        return function(...)
            local ok, err = pcall(fn, ...)
            if not ok then
                Log.error(scope .. " listener failed: " .. tostring(err))
            end
        end
    end,
    -- Mirrors Log.tryCall: pcall + breadcrumb + (ok, ...) return.
    tryCall = function(label, fn, ...)
        local results = { pcall(fn, ...) }
        if not results[1] then
            Log.error(label .. " failed: " .. tostring(results[2]))
            return false
        end
        return unpack(results)
    end,
}
SpeechEngine = {
    say = function() end,
    stop = function() end,
}

-- EngineData port: the vanilla implementation of the engine-sensitive data
-- seam. Loaded after the Log stub so its binding wrappers' degrade path can
-- resolve Log at call time. Suites that exercise a migrated read or binding
-- reach it through civvaccess_shared.modules.EngineData, mirroring Boot.
dofile("src/dlc/UI/InGame/CivVAccess_EngineData.lua")
civvaccess_shared = civvaccess_shared or {}
civvaccess_shared.modules = civvaccess_shared.modules or {}
civvaccess_shared.modules.EngineData = EngineData

-- EngineEvents: the dispatcher every deferred-hook consumer registers through,
-- so it has to exist before RevealAnnounce / MassNames / UnitMoveLog install.
-- Loaded without Game.CivVAccessDrainEvents in the polyfill, so it starts in
-- its fallback mode and those suites keep asserting against GameEvents; the
-- engine_events suite installs the binding itself to drive the deferred path.
dofile("src/dlc/UI/InGame/CivVAccess_EngineEvents.lua")

-- Audio: capturing stub for the proxy's miniaudio binding so PlotAudio and
-- Cursor suites can assert bed / fog / stinger / cancel_all call ordering
-- without touching real audio. Stays here (not in the polyfill) for the
-- same reason SpeechEngine is test-owned: suites want a monkey-patch seam.
-- `load` returns an incrementing id so every sound-name maps to a distinct
-- handle; `_reset` wipes the call log between tests.
audio = {
    _calls = {},
    _loadCounter = 0,
}
function audio.load(name)
    audio._loadCounter = audio._loadCounter + 1
    audio._calls[#audio._calls + 1] = { op = "load", name = name, id = audio._loadCounter }
    return audio._loadCounter
end
function audio.play(id)
    audio._calls[#audio._calls + 1] = { op = "play", id = id }
end
function audio.play_delayed(id, ms)
    audio._calls[#audio._calls + 1] = { op = "play_delayed", id = id, ms = ms }
end
function audio.cancel_all()
    audio._calls[#audio._calls + 1] = { op = "cancel_all" }
end
function audio.set_master_volume(v)
    audio._calls[#audio._calls + 1] = { op = "set_master_volume", v = v }
end
function audio.set_beacon_master_volume(v)
    audio._calls[#audio._calls + 1] = { op = "set_beacon_master_volume", v = v }
end
function audio.set_volume(id, v)
    audio._calls[#audio._calls + 1] = { op = "set_volume", id = id, v = v }
end
-- Beacon-side proxy API additions: load_voice and load_voice_in_beacon_
-- group (no-dedup variants of load), per-slot stop, pan / pitch / loop.
-- Same call-recording shape so beacon suites can assert ordering and
-- parameter values.
function audio.load_voice(name)
    audio._loadCounter = audio._loadCounter + 1
    audio._calls[#audio._calls + 1] = { op = "load_voice", name = name, id = audio._loadCounter }
    return audio._loadCounter
end
function audio.load_voice_in_beacon_group(name)
    audio._loadCounter = audio._loadCounter + 1
    audio._calls[#audio._calls + 1] = { op = "load_voice_in_beacon_group", name = name, id = audio._loadCounter }
    return audio._loadCounter
end
function audio.stop(id)
    audio._calls[#audio._calls + 1] = { op = "stop", id = id }
end
function audio.set_pan(id, v)
    audio._calls[#audio._calls + 1] = { op = "set_pan", id = id, v = v }
end
function audio.set_pitch(id, v)
    audio._calls[#audio._calls + 1] = { op = "set_pitch", id = id, v = v }
end
function audio.set_loop(id, v)
    audio._calls[#audio._calls + 1] = { op = "set_loop", id = id, v = v }
end
function audio._reset()
    audio._calls = {}
    audio._loadCounter = 0
end

-- Default Beacons stub so cursor / surveyor / other suites that run after
-- baseline_handler_test inherit a working onCursorMove rather than the
-- bindings-only stub baseline_handler_test installs locally. CursorCore's
-- setCursor calls Beacons.onCursorMove on every cursor mutation; without
-- a default, suites that don't explicitly null Beacons crash on it.
-- Real Beacons.lua isn't loaded here because its module-scope
-- `local bind = HandlerStack.bind` would index a nil HandlerStack at
-- run.lua time -- HandlerStack is loaded inside individual test setups.
Beacons = {
    onCursorMove = function() end,
    refresh = function() end,
    loadAll = function() end,
    resetForNewGame = function() end,
    installListeners = function() end,
    toggle = function()
        return ""
    end,
    getBindings = function()
        return { bindings = {}, helpEntries = {} }
    end,
}

T.register("text_filter", require("text_filter_test"))
T.register("speech_pipeline", require("speech_pipeline_test"))
T.register("text", require("text_test"))
T.register("text_rule", require("text_rule_test"))
T.register("plural_rules", require("plural_rules_test"))
T.register("text_plural", require("text_plural_test"))
T.register("strings_loader", require("strings_loader_test"))
T.register("great_work_description", require("great_work_description_test"))
T.register("natural_wonder_description", require("natural_wonder_description_test"))
T.register("victory_description", require("victory_description_test"))
T.register("congress_description", require("congress_description_test"))
T.register("era_description", require("era_description_test"))
T.register("handler_stack", require("handler_stack_test"))
T.register("input_router", require("input_router_test"))
T.register("keylayout", require("keylayout_test"))
T.register("engine_data", require("engine_data_test"))
T.register("engine_data_vp", require("engine_data_vp_test"))
T.register("engine_data_lekmod", require("engine_data_lekmod_test"))
T.register("engine_events", require("engine_events_test"))
T.register("tick_pump", require("tick_pump_test"))
T.register("baseline_handler", require("baseline_handler_test"))
T.register("pulldown_probe", require("pulldown_probe_test"))
T.register("menu_widgets", require("menu_widgets_test"))
T.register("menu_interactions", require("menu_interactions_test"))
T.register("menu_lifecycle", require("menu_lifecycle_test"))
T.register("menu_structure", require("menu_structure_test"))
T.register("menu_focus_identity", require("menu_focus_identity_test"))
T.register("menu_sections", require("menu_sections_test"))
T.register("reward_review", require("reward_review_test"))
T.register("tabbed_shell", require("tabbed_shell_test"))
T.register("base_table", require("base_table_test"))
T.register("economic_overview", require("economic_overview_test"))
T.register("espionage_overview", require("espionage_overview_test"))
T.register("victory_progress", require("victory_progress_test"))
T.register("menuitem_textfield", require("menuitem_textfield_test"))
T.register("number_entry", require("number_entry_test"))
T.register("type_ahead", require("type_ahead_test"))
T.register("help", require("help_test"))
T.register("settings", require("settings_test"))
T.register("picker_reader", require("picker_reader_test"))
T.register("scenarios_menu", require("scenarios_menu_test"))
T.register("scenario_setup", require("scenario_setup_test"))
T.register("scenario_briefing", require("scenario_briefing_test"))
T.register("civilopedia_flat_search", require("civilopedia_flat_search_test"))
T.register("civilopedia_find_article", require("civilopedia_find_article_test"))
T.register("civilopedia_history", require("civilopedia_history_test"))
T.register("civilopedia_stats", require("civilopedia_stats_test"))
T.register("launch_bar", require("launch_bar_test"))
T.register("pedia_search_snippet", require("pedia_search_snippet_test"))
T.register("icons", require("icons_test"))
T.register("cursor", require("cursor_test"))
T.register("cursor_activate", require("cursor_activate_test"))
T.register("cursor_pedia", require("cursor_pedia_test"))
T.register("plot_audio", require("plot_audio_test"))
T.register("beacons", require("beacons_test"))
T.register("scanner_beep", require("scanner_beep_test"))
T.register("map_highlight", require("map_highlight_test"))
T.register("plot_composers_legality", require("plot_composers_legality_test"))
T.register("volume_control", require("volume_control_test"))
T.register("beacon_volume", require("beacon_volume_test"))
T.register("hexgeom", require("hexgeom_test"))
T.register("surveyor", require("surveyor_test"))
T.register("unit_speech", require("suite_unit_speech"))
T.register("waypoints", require("waypoints_test"))
T.register("unit_control", require("unit_control_test"))
T.register("unit_action_menu", require("unit_action_menu_test"))
T.register("move_and_act", require("move_and_act_test"))
T.register("aircraft_count", require("aircraft_count_test"))
T.register("city_speech", require("suite_city_speech"))
T.register("city_stats", require("suite_city_stats"))
T.register("scanner_taxonomy", require("scanner_taxonomy_test"))
T.register("scanner_classification", require("scanner_classification_test"))
T.register("scanner_snapshot", require("scanner_snapshot_test"))
T.register("scanner_custom_category", require("scanner_custom_category_test"))
T.register("scanner_favorites", require("scanner_favorites_test"))
T.register("scanner_search_filter", require("scanner_search_filter_test"))
T.register("scanner_navigation", require("scanner_navigation_test"))
T.register("scanner_targets", require("scanner_targets_test"))
T.register("scanner_announcement", require("scanner_announcement_test"))
T.register("bookmarks", require("bookmarks_test"))
T.register("notification_announce", require("notification_announce_test"))
T.register("shadowed_text_popup_announce", require("shadowed_text_popup_announce_test"))
T.register("multiplayer_rewards", require("multiplayer_rewards_test"))
T.register("mp_end_turn_reminder", require("mp_end_turn_reminder_test"))
T.register("rpc", require("rpc_test"))
T.register("dev_server", require("dev_server_test"))
T.register("reveal_announce", require("reveal_announce_test"))
T.register("foreign_unit_watch", require("foreign_unit_watch_test"))
T.register("foreign_clear_watch", require("foreign_clear_watch_test"))
T.register("combat_log", require("combat_log_test"))
T.register("unit_control_combat", require("unit_control_combat_test"))
T.register("chat_buffer", require("chat_buffer_test"))
T.register("lekmod_chat", require("lekmod_chat_test"))
T.register("lekmod_draft", require("lekmod_draft_test"))
T.register("unit_move_log", require("unit_move_log_test"))
T.register("message_buffer", require("message_buffer_test"))
T.register("turn", require("turn_test"))
T.register("turn_timer", require("turn_timer_test"))
T.register("proposal_chart_popup", require("proposal_chart_popup_test"))
T.register("hotseat_cursor", require("hotseat_cursor_test"))
T.register("hotseat_message_buffer", require("hotseat_message_buffer_test"))
T.register("tasklist", require("tasklist_test"))
T.register("empire_status", require("empire_status_test"))
T.register("empire_status_detail", require("empire_status_detail_test"))
T.register("choose_production", require("choose_production_test"))
T.register("production_help_text", require("production_help_text_test"))
T.register("choose_tech", require("choose_tech_test"))
T.register("belief_advisor", require("belief_advisor_test"))
T.register("navigable_graph", require("navigable_graph_test"))
T.register("tech_tree_logic", require("tech_tree_logic_test"))
T.register("social_policy_logic", require("social_policy_logic_test"))
T.register("social_policy_popup_access", require("social_policy_popup_access_test"))
T.register("choose_pantheon_popup_access", require("choose_pantheon_popup_access_test"))
T.register("religion_overview_access", require("religion_overview_access_test"))
T.register("league_overview_row", require("league_overview_row_test"))
T.register("trade_route_row", require("trade_route_row_test"))
T.register("replay_graph_rows", require("replay_graph_rows_test"))
T.register("squad_roster", require("squad_roster_test"))
T.register("squad_focus", require("squad_focus_test"))
T.register("squad_speech", require("squad_speech_test"))
T.register("map_gen_progress", require("map_gen_progress_test"))
T.register("binding_help", require("binding_help_test"))
T.register("scanner_handler", require("scanner_handler_test"))
T.register("include_deps", require("include_deps_test"))
-- Registered last: MassNames leaves module-level state (names, membership)
-- behind, and the scanner / cursor suites that consult the MassNames global
-- must see either the fresh copies their own setups dofile or nil.
T.register("mass_names", require("mass_names_test"))

os.exit(T.run() and 0 or 1)
