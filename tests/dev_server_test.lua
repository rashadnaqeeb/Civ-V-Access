-- Dev server (CivVAccess_DevServer) tests: key-chord parsing, the request
-- loop and its routes, and the per-frame pacing of injected keys. The
-- `devserver` proxy binding (HTTP listener, rings, PostMessage) is native
-- code, so it is stubbed with a capture table here, the way rpc_test stubs
-- `rpc`; the native side is exercised by the live rig described in
-- docs/llm-docs/dev-server.md.

local T = require("support")
local M = {}

local clock -- devserver.now()
local pending -- request the next poll returns
local replies -- { id, status, text }
local posted -- { vk, down, mods, held } per postKey
local typed
local heldMods
local spoken -- speech ring
local lastSpeechAt
local nextId
local waiting -- ids the server still waits on (devserver.isPending)
-- The native window path: windowSeen counts key-downs the window procedure
-- got (nil = window not subclassed); modSees makes a delivered key-down mark
-- the shared key state the way SpeechPipeline.keyPressed does.
local windowSeen, windowDelivers, modSees

local function say(text)
    spoken[#spoken + 1] = text
    lastSpeechAt = clock
end

-- Reachable from eval'd code, which runs in this file's global env.
_G.devTestSay = say

local function setup()
    clock, pending, replies, posted, typed, heldMods = 1000, nil, {}, {}, {}, 0
    spoken, lastSpeechAt, nextId, waiting = {}, nil, 0, {}
    windowSeen, windowDelivers, modSees = 0, true, true
    civvaccess_shared.speechKey = nil
    devserver = {
        poll = function()
            local p = pending
            pending = nil
            if p ~= nil then
                waiting[p.id] = true
                return p.id, p.route, p.query or "", p.body or ""
            end
        end,
        respond = function(id, status, text)
            replies[#replies + 1] = { id = id, status = status, text = text }
            local was = waiting[id]
            waiting[id] = nil
            return was == true
        end,
        postKey = function(vk, down, mods)
            posted[#posted + 1] = { vk = vk, down = down, mods = mods, held = heldMods }
            if down and windowDelivers and windowSeen ~= nil then
                windowSeen = windowSeen + 1
                if modSees then
                    local k = civvaccess_shared.speechKey or { seq = 0 }
                    civvaccess_shared.speechKey = { seq = k.seq + 1, wp = vk }
                end
            end
            return true
        end,
        postText = function(s)
            typed[#typed + 1] = s
            return true
        end,
        setMods = function(m)
            heldMods = m
        end,
        envOf = function(fn)
            return getfenv(fn)
        end,
        load = function(src, name, env)
            local fn, err = loadstring(src, name)
            if fn ~= nil and env ~= nil then
                setfenv(fn, env)
            end
            return fn, err
        end,
        log = function() end,
        now = function()
            return clock
        end,
        speechState = function()
            if lastSpeechAt == nil then
                return #spoken, nil
            end
            return #spoken, clock - lastSpeechAt
        end,
        speechSince = function(cursor)
            local out = {}
            for i = cursor + 1, #spoken do
                out[#out + 1] = (i - 1) .. ": " .. spoken[i] .. "\n"
            end
            return table.concat(out)
        end,
        injectSeen = function()
            return windowSeen
        end,
        isPending = function(id)
            return waiting[id] == true
        end,
        isMuted = function()
            return true
        end,
    }
    civvaccess_shared.devContexts = nil
    civvaccess_shared.devJob = nil
    dofile("src/dlc/UI/Shared/CivVAccess_TickPump.lua")
    TickPump._reset()
    dofile("src/dlc/UI/Shared/CivVAccess_HandlerStack.lua")
    HandlerStack._reset()
    -- Other suites leave a ContextPtr stub behind; without one the module
    -- skips its own auto-registration and the suite registers "Test" below.
    local priorContextPtr = ContextPtr
    ContextPtr = nil
    dofile("src/dlc/UI/Shared/CivVAccess_DevServer.lua")
    ContextPtr = priorContextPtr
    DevServer._inGame = function()
        return false
    end
    DevServer.register("Test", function()
        return true
    end, true)
end

local function teardown()
    devserver = nil
    civvaccess_shared.devContexts = nil
    civvaccess_shared.devJob = nil
    TickPump._reset()
    HandlerStack._reset()
end

-- Queue a request, then tick (advancing the clock and frame counter) until
-- it is answered. Returns the reply.
local function request(route, body, query, maxTicks)
    nextId = nextId + 1
    pending = { id = nextId, route = route, body = body, query = query }
    for _ = 1, maxTicks or 200 do
        TickPump.tick()
        local r = replies[#replies]
        if r ~= nil and r.id == nextId then
            return r
        end
        clock = clock + 50
    end
    error("no reply to /" .. route)
end

-- chords ---------------------------------------------------------------------

function M.test_parse_chords_modifiers_repeats_and_aliases()
    setup()
    local q = DevServer.parseChords("shift+ctrl+s Down*3 PgUp VK_F12 0x41 ;")
    T.eq(#q, 8)
    T.eq(q[1].vk, 83)
    T.eq(q[1].mods, 3)
    T.eq(q[1].label, "Ctrl+Shift+S")
    T.eq(q[2].vk, 40)
    T.eq(q[4].vk, 40)
    T.eq(q[5].vk, 33)
    T.eq(q[6].vk, 123)
    T.eq(q[7].vk, 65)
    T.eq(q[8].vk, 186)
    teardown()
end

function M.test_parse_chords_rejects_unknown_key_or_modifier()
    setup()
    local q, bad = DevServer.parseChords("Enter Ctrl+Frob")
    T.eq(q, nil)
    T.eq(bad, "Ctrl+Frob")
    q, bad = DevServer.parseChords("Hyper+S")
    T.eq(q, nil)
    T.eq(bad, "Hyper+S")
    teardown()
end

function M.test_parse_query_percent_decodes_and_keeps_plus()
    setup()
    local p = DevServer.parseQuery("keys=Shift+S%20Enter&context=top&flag")
    T.eq(p.keys, "Shift+S Enter")
    T.eq(p.context, "top")
    T.eq(p.flag, "")
    teardown()
end

-- value printing -----------------------------------------------------------

function M.test_format_sorts_limits_depth_and_marks_cycles()
    setup()
    local t = { b = 2, a = "x\ny", nested = { deep = { deeper = 1 } } }
    t.self = t
    local s = DevServer.format(t, 2)
    T.truthy(s:find('a = "x\\ny",', 1, true), s)
    T.truthy(s:find("a = .-b = 2"), "keys sorted: " .. s)
    T.truthy(s:find("deep = table: ", 1, true), "depth limit: " .. s)
    T.truthy(s:find("self = <cycle", 1, true), s)
    teardown()
end

-- eval -----------------------------------------------------------------------

function M.test_eval_returns_every_value_and_what_was_spoken()
    setup()
    local r = request("eval", 'devTestSay("hi") return 1 + 1, "two"')
    T.eq(r.status, 200)
    T.truthy(r.text:find('=> 2\n=> "two"', 1, true), r.text)
    T.truthy(r.text:find("spoken:\n0: hi", 1, true), r.text)
    teardown()
end

function M.test_eval_reports_compile_and_runtime_errors()
    setup()
    local r = request("eval", "x = = 1")
    T.eq(r.status, 400)
    T.truthy(r.text:find("[compile]", 1, true), r.text)
    r = request("eval", "nosuch.field")
    T.eq(r.status, 500)
    T.truthy(r.text:find("[error]", 1, true), r.text)
    teardown()
end

-- context=top runs in the env that owns the top handler's functions, which
-- is how an agent reaches a popup Context that registered nothing itself.
function M.test_eval_context_top_runs_in_the_top_handlers_env()
    setup()
    local popupEnv = setmetatable({ marker = "popup env" }, { __index = _G })
    local probe = setfenv(function()
        return true
    end, popupEnv)
    HandlerStack.push({ name = "Popup", _envProbe = probe, bindings = {} })
    local r = request("eval", "marker", "context=top")
    T.truthy(r.text:find('context: top (Popup)\n=> "popup env"', 1, true), r.text)
    r = request("eval", "1", "context=Missing")
    T.eq(r.status, 400)
    T.truthy(r.text:find("live: Test", 1, true), r.text)
    teardown()
end

-- input ----------------------------------------------------------------------

-- The modifier must still read as held (civvaccess_keys) when the key's down
-- and up edges reach the engine, and be released afterwards.
function M.test_window_input_holds_modifiers_across_the_chord()
    setup()
    local r = request("input", "Shift+S")
    T.eq(r.status, 200)
    T.eq(#posted, 4)
    T.eq(posted[1].vk, 16)
    T.eq(posted[1].down, true)
    T.eq(posted[2].vk, 83)
    T.eq(posted[2].down, true)
    T.eq(posted[2].held, 1)
    T.eq(posted[3].vk, 83)
    T.eq(posted[3].down, false)
    T.eq(posted[3].held, 1)
    T.eq(posted[4].vk, 16)
    T.eq(posted[4].down, false)
    T.eq(heldMods, 0)
    T.truthy(r.text:find("Shift+S: posted", 1, true), r.text)
    teardown()
end

-- Each chord says where its key-down went, so a key the engine took before
-- the mod (a focused edit box, an engine binding) shows up as such.
function M.test_window_input_reports_where_each_key_went()
    setup()
    local r = request("input", "Shift+A")
    T.truthy(r.text:find("Shift+A: posted (window received it, mod input saw it)", 1, true), r.text)
    modSees = false
    r = request("input", "Escape")
    T.truthy(r.text:find("Escape: posted (window received it, no mod input handler saw it)", 1, true), r.text)
    windowDelivers = false
    r = request("input", "Escape")
    T.truthy(r.text:find("Escape: posted (window did not receive it, no mod input handler saw it)", 1, true), r.text)
    windowSeen = nil
    r = request("input", "Escape")
    T.truthy(r.text:find("Escape: posted (window delivery unknown", 1, true), r.text)
    teardown()
end

-- Edges are spaced across frames: ticking without time passing posts
-- nothing further, so the engine pumps the down before the up arrives.
function M.test_window_input_never_posts_two_edges_in_one_step()
    setup()
    nextId = nextId + 1
    pending = { id = nextId, route = "input", body = "A" }
    for _ = 1, 10 do
        TickPump.tick()
    end
    T.eq(#posted, 1)
    T.eq(posted[1].down, true)
    clock = clock + 100
    TickPump.tick()
    TickPump.tick()
    T.eq(#posted, 2)
    T.eq(posted[2].down, false)
    teardown()
end

function M.test_router_input_reports_what_the_mod_consumed()
    setup()
    local seen = {}
    InputRouter = {
        dispatch = function(vk, mods, msg)
            seen[#seen + 1] = { vk = vk, mods = mods, msg = msg, held = heldMods }
            return vk == 83
        end,
    }
    local r = request("input", "Alt+S Down", "via=router")
    T.eq(seen[1].mods, 4)
    T.eq(seen[1].msg, 260)
    T.eq(seen[1].held, 4)
    T.eq(seen[2].msg, 256)
    T.truthy(r.text:find("Alt+S: consumed by the mod\nDown: not consumed", 1, true), r.text)
    T.eq(#posted, 0)
    InputRouter = nil
    teardown()
end

function M.test_input_rejects_unknown_keys_before_posting()
    setup()
    local r = request("input", "Enter Frob")
    T.eq(r.status, 400)
    T.eq(#posted, 0)
    teardown()
end

-- wait -----------------------------------------------------------------------

function M.test_wait_succeeds_when_the_expression_turns_true()
    setup()
    _G.flagForWait = nil
    nextId = nextId + 1
    pending = { id = nextId, route = "wait", body = "flagForWait", query = "timeout=60000&context=Test" }
    TickPump.tick()
    T.eq(#replies, 0)
    _G.flagForWait = 7
    -- Checks are throttled to the interval (default 100 ms), not run per
    -- frame (see mp-deadlock.md), so a tick inside it does not re-check.
    TickPump.tick()
    T.eq(#replies, 0)
    clock = clock + 100
    TickPump.tick()
    T.truthy(replies[1].text:find("satisfied: yes", 1, true), replies[1].text)
    T.truthy(replies[1].text:find("value: 7", 1, true), replies[1].text)
    _G.flagForWait = nil
    teardown()
end

function M.test_wait_times_out_with_satisfied_no()
    setup()
    local r = request("wait", "false", "timeout=200")
    T.eq(r.status, 200)
    T.truthy(r.text:find("satisfied: no", 1, true), r.text)
    teardown()
end

function M.test_wait_on_speech_matches_only_lines_after_the_request()
    setup()
    say("old turn line")
    nextId = nextId + 1
    pending = { id = nextId, route = "wait", query = "speech=turn&timeout=60000" }
    TickPump.tick()
    T.eq(#replies, 0)
    say("Your turn")
    clock = clock + 100
    TickPump.tick()
    T.truthy(replies[1].text:find("satisfied: yes", 1, true), replies[1].text)
    T.truthy(replies[1].text:find("1: Your turn", 1, true), replies[1].text)
    teardown()
end

-- state / keys -----------------------------------------------------------------

function M.test_state_lists_the_stack_and_reads_the_current_item()
    setup()
    HandlerStack.push({ name = "Base", bindings = {} })
    local item = {
        announce = function()
            return "Continue, button"
        end,
    }
    HandlerStack.push({
        name = "MainMenu",
        capturesAllInput = true,
        bindings = {},
        _items = { {}, item },
        _indices = { 2 },
        _level = 1,
    })
    local r = request("state")
    T.truthy(r.text:find("context: front end", 1, true), r.text)
    T.truthy(r.text:find("> MainMenu [captures input]\n  Base", 1, true), r.text)
    T.truthy(r.text:find("item: Continue, button (level 1, index 2)", 1, true), r.text)
    teardown()
end

-- Help lines are named-field tables; a function description names the key
-- for the live mode.
function M.test_keys_prints_each_bindings_help_description()
    setup()
    HandlerStack.push({
        name = "Map",
        bindings = {
            HandlerStack.bind(81, 0, function() end, { keyLabel = "TXT_KEY_K", description = "Move northwest" }),
            HandlerStack.bind(87, 1, function() end, {
                keyLabel = "TXT_KEY_K",
                description = function()
                    return "Live mode"
                end,
            }),
        },
    })
    local r = request("keys")
    T.truthy(r.text:find("  Q: Move northwest\n  Shift+W: Live mode", 1, true), r.text)
    teardown()
end

function M.test_keys_lists_bindings_down_to_the_first_barrier()
    setup()
    HandlerStack.push({ name = "Floor", bindings = { HandlerStack.bind(70, 0, function() end, false) } })
    HandlerStack.push({
        name = "Modal",
        capturesAllInput = true,
        bindings = { HandlerStack.bind(27, 2, function() end, false) },
    })
    local r = request("keys")
    T.truthy(r.text:find("Modal [captures input]\n  Ctrl+Escape", 1, true), r.text)
    T.falsy(r.text:find("Floor", 1, true), r.text)
    teardown()
end

-- serving --------------------------------------------------------------------

-- The subscriber serves from the newest live Context and drops one whose env
-- was wiped, so a load-from-game never strands the server on a dead env.
function M.test_router_skips_and_prunes_dead_contexts()
    setup()
    local newerAlive = true
    DevServer.register("Newer", function()
        return newerAlive
    end, true)
    newerAlive = false
    local r = request("state")
    T.truthy(r.text:find("contexts: Test\n", 1, true), r.text)
    T.eq(civvaccess_shared.devContexts.Newer, nil)
    teardown()
end

-- A job the server abandoned (stalled across a load, timed out) stops at
-- once: no further keys posted, modifiers released, no late reply.
function M.test_an_abandoned_input_job_is_dropped_without_posting()
    setup()
    nextId = nextId + 1
    pending = { id = nextId, route = "input", body = "Shift+A B" }
    TickPump.tick()
    T.eq(#posted, 2)
    T.eq(heldMods, 1)
    waiting[nextId] = nil
    clock = clock + 1000
    for _ = 1, 5 do
        TickPump.tick()
    end
    T.eq(#posted, 2)
    T.eq(heldMods, 0)
    T.eq(#replies, 0)
    T.eq(civvaccess_shared.devJob, nil)
    teardown()
end

-- Front-end menu Contexts stay alive through a game and can register after
-- WorldView; the game is still served from WorldView.
function M.test_router_prefers_a_live_worldview_over_newer_contexts()
    setup()
    DevServer.register("WorldView", function()
        return true
    end, true)
    DevServer.register("MainMenu", function()
        return true
    end, true)
    local r = request("state")
    T.truthy(r.text:find("serving: WorldView", 1, true), r.text)
    teardown()
end

function M.test_a_context_with_an_empty_id_registers_as_unnamed()
    setup()
    local priorContextPtr = ContextPtr
    ContextPtr = {
        GetID = function()
            return ""
        end,
    }
    dofile("src/dlc/UI/Shared/CivVAccess_DevServer.lua")
    ContextPtr = priorContextPtr
    T.truthy(civvaccess_shared.devContexts.unnamed ~= nil)
    T.eq(civvaccess_shared.devContexts[""], nil)
    teardown()
end

-- Exit to the main menu unloads the in-game env under a running job: the
-- job answers [dead env] and is dropped, posting nothing further.
function M.test_a_job_whose_env_was_unloaded_answers_dead_env()
    setup()
    local gameAlive = true
    DevServer.register("WorldView", function()
        return gameAlive
    end, true)
    nextId = nextId + 1
    pending = { id = nextId, route = "input", body = "Shift+A B" }
    TickPump.tick()
    T.eq(#posted, 2)
    gameAlive = false
    clock = clock + 1000
    TickPump.tick()
    T.eq(replies[1].status, 503)
    T.truthy(replies[1].text:find("[dead env] the WorldView Context running /input", 1, true), replies[1].text)
    T.eq(#posted, 2)
    T.eq(heldMods, 0)
    T.eq(civvaccess_shared.devJob, nil)
    teardown()
end

-- The wipe can land mid-step, so the step's own error (a stdlib global gone)
-- is reported as the dead env it is, not as a Lua error.
function M.test_a_step_that_fails_because_its_env_died_answers_dead_env()
    setup()
    local envAlive = true
    waiting[42] = true
    civvaccess_shared.devJob = {
        id = 42,
        route = "input",
        envName = "WorldView",
        envAlive = function()
            return envAlive
        end,
        step = function()
            envAlive = false
            error("attempt to index global 'table' (a nil value)")
        end,
    }
    TickPump.tick()
    T.eq(replies[1].status, 503)
    T.truthy(replies[1].text:find("[dead env]", 1, true), replies[1].text)
    teardown()
end

function M.test_a_failing_job_step_answers_500()
    setup()
    waiting[41] = true
    civvaccess_shared.devJob = {
        id = 41,
        route = "wait",
        step = function()
            error("env wiped")
        end,
    }
    TickPump.tick()
    T.eq(replies[1].id, 41)
    T.eq(replies[1].status, 500)
    T.eq(civvaccess_shared.devJob, nil)
    teardown()
end

function M.test_quit_answers_before_exiting()
    setup()
    local exited = false
    local priorUI = UI
    UI = {
        ExitGame = function()
            exited = true
        end,
    }
    nextId = nextId + 1
    pending = { id = nextId, route = "quit" }
    TickPump.tick()
    T.eq(replies[1].text, "quitting\n")
    T.falsy(exited)
    TickPump.tick()
    T.truthy(exited)
    UI = priorUI
    teardown()
end

return M
