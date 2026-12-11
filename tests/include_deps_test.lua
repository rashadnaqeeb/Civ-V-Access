-- Module-level include dependencies of the input / tick infrastructure.
-- Every Context that routes keys through InputRouter or pumps TickPump runs
-- SpeechPipeline code (the speech rule's key marking and token carrying),
-- and a Context whose own env lacks SpeechPipeline throws on every key
-- before the base input handler runs (Esc on the map could not open the
-- pause menu). InputRouter and TickPump therefore include SpeechPipeline
-- themselves, and SpeechPipeline includes what it needs.
--
-- These tests load the real files into a fresh env that stands in for a
-- Context: globals fall through to the harness's polyfilled engine, except
-- the modules under test, which the env must obtain through its own
-- include calls. include() resolves stems from STEMS and fails on any stem
-- it does not know, so a new dependency surfaces here instead of in game.

local T = require("support")
local M = {}

local STEMS = {
    CivVAccess_HandlerStack = "src/dlc/UI/Shared/CivVAccess_HandlerStack.lua",
    CivVAccess_InputRouter = "src/dlc/UI/Shared/CivVAccess_InputRouter.lua",
    CivVAccess_KeyLayout = "src/dlc/UI/Shared/CivVAccess_KeyLayout.lua",
    CivVAccess_SpeechEngine = "src/dlc/UI/Shared/CivVAccess_SpeechEngine.lua",
    CivVAccess_SpeechPipeline = "src/dlc/UI/Shared/CivVAccess_SpeechPipeline.lua",
    CivVAccess_TextFilter = "src/dlc/UI/Shared/CivVAccess_TextFilter.lua",
    CivVAccess_TickPump = "src/dlc/UI/Shared/CivVAccess_TickPump.lua",
}

-- Globals a fresh Context env must not inherit from the harness.
local HIDDEN = {
    HandlerStack = true,
    InputRouter = true,
    KeyLayout = true,
    SpeechEngine = true,
    SpeechPipeline = true,
    TextFilter = true,
    TickPump = true,
}

local function newContext()
    local env = { runs = {} }
    env.tolk = {
        spoken = {},
        output = function(text, interrupt)
            env.tolk.spoken[#env.tolk.spoken + 1] = { text = text, interrupt = interrupt }
        end,
    }
    env.include = function(stem)
        local path = STEMS[stem]
        if path == nil then
            error("include of unexpected stem '" .. tostring(stem) .. "'", 2)
        end
        env.runs[stem] = (env.runs[stem] or 0) + 1
        local chunk = assert(loadfile(path))
        setfenv(chunk, env)
        chunk()
    end
    setmetatable(env, {
        __index = function(_, name)
            if HIDDEN[name] then
                return nil
            end
            return _G[name]
        end,
    })
    return env
end

function M.test_input_router_brings_a_working_speech_pipeline()
    local env = newContext()
    env.include("CivVAccess_HandlerStack")
    env.include("CivVAccess_InputRouter")
    T.truthy(rawget(env, "SpeechPipeline"), "InputRouter pulled SpeechPipeline into the Context")
    env.HandlerStack._reset()
    env.SpeechPipeline._reset()
    env.HandlerStack.push({
        name = "probe",
        bindings = {
            {
                key = 65,
                mods = 0,
                fn = function()
                    env.SpeechPipeline.speak("answer")
                end,
            },
        },
    })
    T.truthy(env.InputRouter.dispatch(65, 0, 256))
    T.eq(#env.tolk.spoken, 1, "the binding's line reached Tolk through this Context's own stack")
    T.eq(env.tolk.spoken[1].interrupt, true)
end

function M.test_tick_pump_brings_speech_pipeline()
    local env = newContext()
    env.include("CivVAccess_HandlerStack")
    env.include("CivVAccess_TickPump")
    T.truthy(rawget(env, "SpeechPipeline"), "TickPump pulled SpeechPipeline into the Context")
    local ran = false
    env.TickPump.runOnce(function()
        ran = true
    end)
    env.TickPump.tick()
    T.truthy(ran)
end

function M.test_a_chain_that_loaded_speech_pipeline_does_not_run_it_again()
    local env = newContext()
    env.include("CivVAccess_TextFilter")
    env.include("CivVAccess_SpeechEngine")
    env.include("CivVAccess_SpeechPipeline")
    local pipeline = env.SpeechPipeline
    env.include("CivVAccess_HandlerStack")
    env.include("CivVAccess_InputRouter")
    env.include("CivVAccess_TickPump")
    T.eq(env.runs.CivVAccess_SpeechPipeline, 1)
    T.eq(env.runs.CivVAccess_TextFilter, 1)
    T.truthy(env.SpeechPipeline == pipeline, "the module table the chain already holds stays in place")
end

return M
