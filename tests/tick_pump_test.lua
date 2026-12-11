-- TickPump tests. HandlerStack loaded for real so we can verify tick()
-- forwards to the active handler.

local T = require("support")
local M = {}

local errors

local function setup()
    errors = {}
    Log.error = function(msg)
        errors[#errors + 1] = msg
    end
    Log.warn = function() end
    Log.debug = function() end
    dofile("src/dlc/UI/Shared/CivVAccess_TextFilter.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_SpeechPipeline.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_HandlerStack.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_TickPump.lua")
    HandlerStack._reset()
    TickPump._reset()
    SpeechPipeline._reset()
end

function M.test_tick_bumps_frame_counter()
    setup()
    T.eq(TickPump.frame(), 0)
    TickPump.tick()
    TickPump.tick()
    T.eq(TickPump.frame(), 2)
end

function M.test_tick_calls_active_handler_tick()
    setup()
    local ticks = 0
    HandlerStack.push({
        name = "a",
        tick = function(self)
            ticks = ticks + 1
        end,
    })
    TickPump.tick()
    T.eq(ticks, 1)
end

function M.test_tick_no_active_handler_is_noop()
    setup()
    TickPump.tick() -- must not crash
    T.eq(TickPump.frame(), 1)
end

function M.test_tick_handler_error_caught_and_logged()
    setup()
    HandlerStack.push({
        name = "boom",
        tick = function()
            error("crash")
        end,
    })
    TickPump.tick()
    T.truthy(#errors >= 1)
end

function M.test_install_rewires_setupdate_each_call()
    setup()
    local calls = 0
    local ctx = {
        SetUpdate = function(self, fn)
            calls = calls + 1
        end,
    }
    TickPump.install(ctx)
    TickPump.install(ctx)
    T.eq(calls, 2)
end

function M.test_runOnce_drained_on_next_tick_then_cleared()
    setup()
    local fires = 0
    TickPump.runOnce(function()
        fires = fires + 1
    end)
    TickPump.tick()
    T.eq(fires, 1)
    TickPump.tick()
    T.eq(fires, 1, "one-shot does not re-fire on subsequent ticks")
end

function M.test_runOnce_queues_multiple_drained_together()
    setup()
    local order = {}
    TickPump.runOnce(function()
        order[#order + 1] = "a"
    end)
    TickPump.runOnce(function()
        order[#order + 1] = "b"
    end)
    TickPump.tick()
    T.eq(order[1], "a")
    T.eq(order[2], "b")
end

function M.test_runOnce_callback_can_schedule_next_tick()
    setup()
    local fires = {}
    TickPump.runOnce(function()
        fires[#fires + 1] = "first"
        TickPump.runOnce(function()
            fires[#fires + 1] = "second"
        end)
    end)
    TickPump.tick()
    T.eq(#fires, 1, "re-queued callback does not run this tick")
    TickPump.tick()
    T.eq(fires[2], "second", "re-queued callback runs next tick")
end

function M.test_runOnce_callback_error_caught_and_logged()
    setup()
    TickPump.runOnce(function()
        error("kaboom")
    end)
    TickPump.tick()
    T.truthy(#errors >= 1)
end

-- subscribers --------------------------------------------------------------

function M.test_subscriber_runs_every_tick()
    setup()
    local fires = 0
    TickPump.subscribe("a", function()
        fires = fires + 1
    end)
    TickPump.tick()
    TickPump.tick()
    T.eq(fires, 2, "subscriber runs on every tick, unlike a one-shot")
end

function M.test_subscriber_runs_without_active_handler()
    setup()
    -- The whole point of a subscriber: it fires even when no HandlerStack
    -- handler is active (e.g. the user is off in a screen Context).
    local fires = 0
    TickPump.subscribe("bg", function()
        fires = fires + 1
    end)
    TickPump.tick()
    T.eq(fires, 1)
end

function M.test_subscribe_replaces_by_name()
    setup()
    local a, b = 0, 0
    TickPump.subscribe("x", function()
        a = a + 1
    end)
    TickPump.subscribe("x", function()
        b = b + 1
    end)
    TickPump.tick()
    T.eq(a, 0, "first registration under a name is replaced, not stacked")
    T.eq(b, 1)
end

function M.test_unsubscribe_stops_subscriber()
    setup()
    local fires = 0
    TickPump.subscribe("y", function()
        fires = fires + 1
    end)
    TickPump.tick()
    TickPump.unsubscribe("y")
    TickPump.tick()
    T.eq(fires, 1, "no further fires after unsubscribe")
end

function M.test_subscriber_error_caught_and_logged()
    setup()
    TickPump.subscribe("boom", function()
        error("crash")
    end)
    TickPump.tick()
    T.truthy(#errors >= 1)
end

-- Closed Contexts ------------------------------------------------------------
-- The queues live on civvaccess_shared and drain from whichever Context
-- pumps. A Context whose env the engine wipes (exit to main menu, load from
-- game) leaves its subscribers and one-shots behind; they must be dropped,
-- not run and throw every frame.

-- Load TickPump into a separate env standing in for another Context, and
-- return that env plus a function that wipes it the way the engine does.
local function otherContext()
    local env = setmetatable({}, { __index = _G })
    local chunk = assert(loadfile("src/dlc/UI/Shared/CivVAccess_TickPump.lua"))
    setfenv(chunk, env)
    chunk()
    local function wipe()
        for k in pairs(env) do
            env[k] = nil
        end
        setmetatable(env, nil)
    end
    return env, wipe
end

function M.test_subscriber_from_a_closed_context_is_dropped()
    setup()
    local env, wipe = otherContext()
    local deadRuns, liveRuns = 0, 0
    env.TickPump.subscribe("dead", function()
        deadRuns = deadRuns + 1
    end)
    TickPump.subscribe("live", function()
        liveRuns = liveRuns + 1
    end)
    wipe()
    TickPump.tick()
    TickPump.tick()
    T.eq(deadRuns, 0)
    T.eq(liveRuns, 2)
    T.eq(#errors, 0, "dropped quietly, not run and failed")
    T.eq(civvaccess_shared.tickSubscribers["dead"], nil, "removed, not re-checked every frame")
end

function M.test_one_shot_from_a_closed_context_is_dropped()
    setup()
    local env, wipe = otherContext()
    local ran = false
    env.TickPump.runOnce(function()
        ran = true
    end)
    wipe()
    TickPump.tick()
    T.falsy(ran)
    T.eq(#errors, 0)
end

function M.test_one_shot_carrying_a_key_from_a_closed_context_is_dropped()
    -- The key-carrying wrapper is the case that threw at load-from-game.
    setup()
    local env, wipe = otherContext()
    SpeechPipeline.keyPressed()
    local ran = false
    env.TickPump.runOnce(function()
        ran = true
    end)
    wipe()
    TickPump.tick()
    T.falsy(ran)
    T.eq(#errors, 0)
end

function M.test_active_handler_from_a_closed_context_does_not_tick()
    setup()
    local ticked = false
    HandlerStack.push({ name = "live" })
    HandlerStack.push({
        name = "stranded",
        _envProbe = function()
            return false
        end,
        tick = function()
            ticked = true
        end,
    })
    TickPump.tick()
    T.falsy(ticked)
    T.eq(HandlerStack.active().name, "live", "evicted from the stack")
end

return M
