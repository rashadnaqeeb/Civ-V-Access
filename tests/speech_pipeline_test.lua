-- SpeechPipeline tests. Seams substituted: _timeSource (controllable
-- clock), _speakAction (capturing sink), SpeechEngine (stubbed so stop()
-- is observable). TextFilter is loaded for real — the pipeline's contract
-- is that it filters before speaking. The gate / filter / dedupe cases use
-- SCREEN (always interrupts) and EVENT (always queues) so they don't depend
-- on key state; the speech-rule cases at the bottom drive key state through
-- the real InputRouter.dispatch and TickPump.

local T = require("support")
local M = {}

local spoken, now, engineStopCount

local function setup()
    spoken = {}
    now = 0
    engineStopCount = 0
    SpeechEngine.stop = function()
        engineStopCount = engineStopCount + 1
    end
    dofile("src/dlc/UI/Shared/CivVAccess_TextFilter.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_SpeechPipeline.lua")
    SpeechPipeline._timeSource = function()
        return now
    end
    SpeechPipeline._speakAction = function(text, interrupt)
        spoken[#spoken + 1] = { text = text, interrupt = interrupt }
    end
    SpeechPipeline._reset()
end

-- Enabled / disabled gate -------------------------------------------------

function M.test_disabled_interrupt_is_noop()
    setup()
    SpeechPipeline.setEnabled(false)
    SpeechPipeline.speak("hello", SpeechPipeline.SCREEN)
    T.eq(#spoken, 0)
end

function M.test_disabled_queued_is_noop()
    setup()
    SpeechPipeline.setEnabled(false)
    SpeechPipeline.speak("hello", SpeechPipeline.EVENT)
    T.eq(#spoken, 0)
end

function M.test_set_enabled_coerces_truthy()
    setup()
    SpeechPipeline.setEnabled("yes")
    T.truthy(SpeechPipeline.isActive())
end

function M.test_set_enabled_coerces_nil_to_false()
    setup()
    SpeechPipeline.setEnabled(nil)
    T.falsy(SpeechPipeline.isActive())
end

-- Hotseat hard-mute via civvaccess_shared.muted. Shared rather than the
-- _enabled upvalue so the InputRouter toggle reaches every Context's
-- SpeechPipeline include from one flip.

function M.test_shared_muted_blocks_speech()
    setup()
    civvaccess_shared.muted = true
    SpeechPipeline.speak("hello", SpeechPipeline.SCREEN)
    T.eq(#spoken, 0)
end

function M.test_shared_unmuted_resumes_speech()
    setup()
    civvaccess_shared.muted = true
    SpeechPipeline.speak("muted", SpeechPipeline.SCREEN)
    civvaccess_shared.muted = false
    SpeechPipeline.speak("resumed", SpeechPipeline.SCREEN)
    T.eq(#spoken, 1)
    T.eq(spoken[1].text, "resumed")
end

function M.test_reset_clears_shared_muted()
    setup()
    civvaccess_shared.muted = true
    SpeechPipeline._reset()
    T.falsy(civvaccess_shared.muted)
end

-- Happy path --------------------------------------------------------------

function M.test_interrupt_speaks_with_interrupt_true()
    setup()
    SpeechPipeline.speak("hello", SpeechPipeline.SCREEN)
    T.eq(#spoken, 1)
    T.eq(spoken[1].text, "hello")
    T.eq(spoken[1].interrupt, true)
end

function M.test_queued_speaks_with_interrupt_false()
    setup()
    SpeechPipeline.speak("hello", SpeechPipeline.EVENT)
    T.eq(#spoken, 1)
    T.eq(spoken[1].interrupt, false)
end

-- Filtering ---------------------------------------------------------------

function M.test_interrupt_filters_markup_before_speaking()
    setup()
    SpeechPipeline.speak("[COLOR_X]hi[ENDCOLOR]", SpeechPipeline.SCREEN)
    T.eq(spoken[1].text, "hi")
end

function M.test_queued_filters_markup_before_speaking()
    setup()
    SpeechPipeline.speak("  hi\tthere  ", SpeechPipeline.EVENT)
    T.eq(spoken[1].text, "hi there")
end

-- Empty / nil after filter -----------------------------------------------

function M.test_nil_input_does_not_speak()
    setup()
    SpeechPipeline.speak(nil, SpeechPipeline.SCREEN)
    SpeechPipeline.speak(nil, SpeechPipeline.EVENT)
    T.eq(#spoken, 0)
end

function M.test_empty_string_does_not_speak()
    setup()
    SpeechPipeline.speak("", SpeechPipeline.SCREEN)
    SpeechPipeline.speak("", SpeechPipeline.EVENT)
    T.eq(#spoken, 0)
end

function M.test_markup_filtering_to_empty_does_not_speak()
    setup()
    SpeechPipeline.speak("[COLOR_X][ENDCOLOR]", SpeechPipeline.SCREEN)
    T.eq(#spoken, 0)
end

-- Interrupt dedup ---------------------------------------------------------

function M.test_same_interrupt_within_window_suppressed()
    setup()
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    now = 0.04
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    T.eq(#spoken, 1)
end

function M.test_same_interrupt_after_window_speaks_again()
    setup()
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    now = 0.06
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    T.eq(#spoken, 2)
end

function M.test_different_interrupt_within_window_speaks()
    setup()
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    SpeechPipeline.speak("bye", SpeechPipeline.SCREEN)
    T.eq(#spoken, 2)
end

function M.test_dedup_compares_filtered_form()
    setup()
    SpeechPipeline.speak("  hi  ", SpeechPipeline.SCREEN)
    SpeechPipeline.speak("[COLOR_X]hi[ENDCOLOR]", SpeechPipeline.SCREEN)
    T.eq(#spoken, 1)
end

function M.test_dedup_window_at_boundary_speaks()
    -- Strict <, so now=0.05 is outside the window.
    setup()
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    now = 0.05
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    T.eq(#spoken, 2)
end

-- Queued does not dedup ---------------------------------------------------

function M.test_queued_duplicates_not_suppressed()
    setup()
    SpeechPipeline.speak("hi", SpeechPipeline.EVENT)
    SpeechPipeline.speak("hi", SpeechPipeline.EVENT)
    T.eq(#spoken, 2)
end

function M.test_queued_does_not_populate_interrupt_window()
    setup()
    SpeechPipeline.speak("hi", SpeechPipeline.EVENT)
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    T.eq(#spoken, 2)
    T.eq(spoken[2].interrupt, true)
end

function M.test_interrupt_dedup_does_not_block_queued()
    setup()
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    SpeechPipeline.speak("hi", SpeechPipeline.EVENT)
    T.eq(#spoken, 2)
    T.eq(spoken[2].interrupt, false)
end

-- stop() ------------------------------------------------------------------

function M.test_stop_delegates_to_engine()
    setup()
    SpeechPipeline.stop()
    T.eq(engineStopCount, 1)
end

-- _reset ------------------------------------------------------------------

function M.test_reset_clears_dedup_state()
    setup()
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    SpeechPipeline._reset()
    SpeechPipeline.speak("hi", SpeechPipeline.SCREEN)
    T.eq(#spoken, 2)
end

function M.test_reset_reenables_disabled_pipeline()
    setup()
    SpeechPipeline.setEnabled(false)
    SpeechPipeline._reset()
    T.truthy(SpeechPipeline.isActive())
end

-- The speech rule ----------------------------------------------------------
-- Driven through the real InputRouter.dispatch (which marks the key) and the
-- real TickPump (whose tick ends the key's frame and carries tokens into
-- deferred callbacks). Bindings speak plain lines, so every interrupt flag
-- below is decided by the rule, not by the caller.

local WM_KEYDOWN = 256
local KEY_A, KEY_B = 65, 66

local function setupRule()
    setup()
    UI.ShiftKeyDown = function()
        return false
    end
    UI.CtrlKeyDown = function()
        return false
    end
    UI.AltKeyDown = function()
        return false
    end
    dofile("src/dlc/UI/Shared/CivVAccess_HandlerStack.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_InputRouter.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_TickPump.lua")
    HandlerStack._reset()
    TickPump._reset()
end

-- Push a handler binding A and B to the given functions.
local function bind(onA, onB)
    HandlerStack.push({
        name = "rule",
        bindings = {
            { key = KEY_A, mods = 0, fn = onA or function() end },
            { key = KEY_B, mods = 0, fn = onB or function() end },
        },
    })
end

local function press(key, lp)
    InputRouter.dispatch(key, 0, WM_KEYDOWN, lp)
end

function M.test_rule_line_spoken_in_dispatch_interrupts()
    setupRule()
    bind(function()
        SpeechPipeline.speak("answer")
    end)
    press(KEY_A)
    T.eq(#spoken, 1)
    T.eq(spoken[1].interrupt, true)
end

function M.test_rule_line_spoken_without_a_key_queues()
    setupRule()
    SpeechPipeline.speak("game line")
    T.eq(spoken[1].interrupt, false)
end

function M.test_rule_key_window_closes_at_the_next_frame()
    -- Speech after the key's own handling but before the next frame (the
    -- vendor input handler, a synchronous engine event) still answers it;
    -- once a frame passes, a plain line is the game's and queues.
    setupRule()
    bind()
    press(KEY_A)
    SpeechPipeline.speak("same frame")
    TickPump.tick()
    SpeechPipeline.speak("next frame")
    T.eq(spoken[1].interrupt, true)
    T.eq(spoken[2].interrupt, false)
end

function M.test_rule_key_window_has_a_time_cap_without_frames()
    -- A Context with no pump installed never advances the frame; the window
    -- must still close or every later game line would interrupt.
    setupRule()
    bind()
    press(KEY_A)
    now = 0.3
    SpeechPipeline.speak("late")
    T.eq(spoken[1].interrupt, false)
end

function M.test_rule_more_and_event_queue_even_inside_dispatch()
    setupRule()
    bind(function()
        SpeechPipeline.speak("answer")
        SpeechPipeline.speak("rest of answer", SpeechPipeline.MORE)
        SpeechPipeline.speak("side effect", SpeechPipeline.EVENT)
    end)
    press(KEY_A)
    T.eq(spoken[1].interrupt, true)
    T.eq(spoken[2].interrupt, false)
    T.eq(spoken[3].interrupt, false)
end

function M.test_rule_screen_interrupts_without_a_key()
    setupRule()
    SpeechPipeline.speak("Choose Research", SpeechPipeline.SCREEN)
    T.eq(spoken[1].interrupt, true)
end

function M.test_rule_trailing_non_kind_argument_is_a_plain_line()
    -- speak(item:announce(menu)) passes the item's sections table as a
    -- second value; it must not be read as a kind.
    setupRule()
    bind(function()
        SpeechPipeline.speak("label", { "label" })
    end)
    press(KEY_A)
    T.eq(spoken[1].interrupt, true)
    SpeechPipeline.speak("game line", { "game line" })
    TickPump.tick()
    SpeechPipeline.speak("game line 2", { "x" })
    T.eq(spoken[3].interrupt, false)
end

function M.test_rule_deferred_answer_from_tickpump_still_interrupts()
    setupRule()
    bind(function()
        TickPump.runOnce(function()
            SpeechPipeline.speak("post-commit re-read")
        end)
    end)
    press(KEY_A)
    TickPump.tick()
    T.eq(#spoken, 1)
    T.eq(spoken[1].interrupt, true)
end

function M.test_rule_deferred_answer_survives_requeue()
    -- A poll that re-queues itself until the engine settles keeps answering
    -- the key that started it.
    setupRule()
    local polls = 0
    local function poll()
        polls = polls + 1
        if polls < 3 then
            TickPump.runOnce(poll)
            return
        end
        SpeechPipeline.speak("settled")
    end
    bind(function()
        TickPump.runOnce(poll)
    end)
    press(KEY_A)
    TickPump.tick()
    TickPump.tick()
    TickPump.tick()
    T.eq(#spoken, 1)
    T.eq(spoken[1].interrupt, true)
end

function M.test_rule_deferred_answer_queues_once_a_newer_key_is_pressed()
    -- A late answer must never cut off the answer to a newer key.
    setupRule()
    bind(function()
        TickPump.runOnce(function()
            SpeechPipeline.speak("old answer")
        end)
    end)
    press(KEY_A)
    press(KEY_B)
    TickPump.tick()
    T.eq(#spoken, 1)
    T.eq(spoken[1].interrupt, false)
end

function M.test_rule_deferred_answer_expires()
    setupRule()
    bind(function()
        TickPump.runOnce(function()
            SpeechPipeline.speak("too late")
        end)
    end)
    press(KEY_A)
    now = 11
    TickPump.tick()
    T.eq(spoken[1].interrupt, false)
end

function M.test_rule_callback_queued_outside_a_key_does_not_answer()
    -- A game-started deferral queued in some later frame carries no token,
    -- even though a key was pressed earlier.
    setupRule()
    bind()
    press(KEY_A)
    TickPump.tick()
    TickPump.runOnce(function()
        SpeechPipeline.speak("game flush")
    end)
    TickPump.tick()
    T.eq(spoken[1].interrupt, false)
end

function M.test_rule_event_result_answers_with_captured_token()
    -- A command whose result comes back as an engine event (a unit move in
    -- multiplayer) captures the token when the key sends it.
    setupRule()
    local token
    bind(function()
        token = SpeechPipeline.currentKey()
    end)
    press(KEY_A)
    TickPump.tick()
    TickPump.tick()
    SpeechPipeline.answering(token, SpeechPipeline.speak, "moved")
    T.eq(spoken[1].interrupt, true)
end

function M.test_rule_stale_event_result_queues_inside_a_newer_key()
    -- The stale result arrives while the newer key is still being handled:
    -- it must not borrow the newer key's window.
    setupRule()
    local token
    bind(function()
        token = SpeechPipeline.currentKey()
    end, function()
        SpeechPipeline.answering(token, SpeechPipeline.speak, "old result")
        SpeechPipeline.speak("new answer")
    end)
    press(KEY_A)
    TickPump.tick()
    press(KEY_B)
    T.eq(spoken[1].text, "old result")
    T.eq(spoken[1].interrupt, false)
    T.eq(spoken[2].interrupt, true, "the newer key's own answer still interrupts")
end

function M.test_rule_game_event_inside_a_key_queues()
    -- A listener that fires synchronously inside a key's command but
    -- reports a side effect (a rebuilt list) must not cut off the answer.
    setupRule()
    bind(function()
        SpeechPipeline.speak("adopted")
        SpeechPipeline.asGameEvent(SpeechPipeline.speak, "list rebuilt")
        SpeechPipeline.speak("still the key's", SpeechPipeline.MORE)
    end)
    press(KEY_A)
    T.eq(spoken[1].interrupt, true)
    T.eq(spoken[2].interrupt, false)
    T.eq(spoken[3].interrupt, false)
end

function M.test_rule_same_keydown_dispatched_twice_is_one_key()
    -- WorldView declines a key and InGame dispatches the same key-down
    -- again; a token taken in the first pass must survive the second.
    setupRule()
    HandlerStack.push({
        name = "first",
        bindings = {},
    })
    press(KEY_A, 0x001E0001)
    local token = SpeechPipeline.currentKey()
    press(KEY_A, 0x001E0001)
    TickPump.tick()
    SpeechPipeline.answering(token, SpeechPipeline.speak, "result")
    T.eq(spoken[1].interrupt, true)
end

function M.test_rule_answering_restores_scope_after_error()
    setupRule()
    bind()
    press(KEY_A)
    TickPump.tick()
    local ok = pcall(SpeechPipeline.answering, SpeechPipeline.latestKey(), function()
        error("boom")
    end)
    T.falsy(ok, "error re-raised to the caller")
    SpeechPipeline.speak("after")
    T.eq(spoken[1].interrupt, false, "scope did not leak past the failed callback")
end

-- One key, several lines ----------------------------------------------------

-- Push a handler under the rule handler whose re-exposure re-reads itself.
local function pushParent(label)
    HandlerStack.push({
        name = "parent",
        onActivate = function()
            SpeechPipeline.speak(label)
        end,
    })
end

function M.test_rule_slow_binding_still_answers_its_key()
    -- A binding doing slow synchronous work (deleting a save file) outlasts
    -- the window's time cap; its confirmation is still the key's answer.
    setupRule()
    bind(function()
        now = 1.1
        SpeechPipeline.speak("Save deleted")
    end)
    press(KEY_A)
    T.eq(spoken[1].interrupt, true)
end

-- Let the held re-read of a re-exposed screen come due.
local function settle()
    TickPump.tick()
    TickPump.tick()
end

function M.test_rule_reexposed_screen_follows_the_confirmation()
    setupRule()
    pushParent("Production queue")
    bind(function()
        SpeechPipeline.speak("moved up")
        HandlerStack.removeByName("rule", true)
    end)
    spoken = T.captureSpeech()
    press(KEY_A)
    settle()
    T.eq(#spoken, 2)
    T.eq(spoken[1].text, "moved up")
    T.eq(spoken[1].interrupt, true)
    T.eq(spoken[2].text, "Production queue")
    T.eq(spoken[2].interrupt, false, "the re-read queues behind the answer")
end

function M.test_rule_reexposed_screen_alone_answers_the_key()
    -- Esc closing a screen: the parent's re-read is the whole answer, and
    -- it still answers the key after the hold.
    setupRule()
    pushParent("map mode")
    bind(function()
        HandlerStack.removeByName("rule", true)
    end)
    spoken = T.captureSpeech()
    press(KEY_A)
    T.eq(#spoken, 0, "held while the next screen might cover it")
    settle()
    T.eq(spoken[1].text, "map mode")
    T.eq(spoken[1].interrupt, true)
end

function M.test_rule_answer_after_reexposure_replaces_it()
    -- A sub-menu closes (parent re-reads), then the real answer speaks: the
    -- answer stands alone instead of the re-read cut off mid-word.
    setupRule()
    pushParent("text field, old")
    bind(function()
        HandlerStack.removeByName("rule", true)
        SpeechPipeline.speak("new value")
    end)
    spoken = T.captureSpeech()
    press(KEY_A)
    settle()
    T.eq(#spoken, 1)
    T.eq(spoken[1].text, "new value")
    T.eq(spoken[1].interrupt, true)
end

function M.test_rule_reexposed_screen_covered_at_once_is_not_read()
    -- Pause Menu to Save: the map is uncovered for an instant between one
    -- screen closing and the next opening; the player never lands on it.
    setupRule()
    pushParent("map mode")
    bind(function()
        HandlerStack.removeByName("rule", true)
    end)
    spoken = T.captureSpeech()
    press(KEY_A)
    TickPump.tick()
    HandlerStack.push({
        name = "SaveMenu",
        onActivate = function()
            SpeechPipeline.speak("SAVE GAME", SpeechPipeline.SCREEN)
        end,
    })
    settle()
    T.eq(#spoken, 1)
    T.eq(spoken[1].text, "SAVE GAME")
end

function M.test_rule_only_the_last_reexposed_screen_is_read()
    -- Leaving the city screen re-exposes its hub, then the map: only where
    -- the player ends up is read.
    setupRule()
    pushParent("map mode")
    HandlerStack.push({
        name = "hub",
        onActivate = function()
            SpeechPipeline.speak("Manage territory")
        end,
    })
    bind(function()
        HandlerStack.removeByName("rule", true)
        HandlerStack.removeByName("hub", true)
    end)
    spoken = T.captureSpeech()
    press(KEY_A)
    settle()
    T.eq(#spoken, 1)
    T.eq(spoken[1].text, "map mode")
end

function M.test_rule_screen_opened_by_the_answer_follows_it()
    setupRule()
    bind(function()
        SpeechPipeline.speak("building Warrior")
        SpeechPipeline.speak("Choose production", SpeechPipeline.SCREEN)
    end)
    press(KEY_A)
    T.eq(spoken[2].interrupt, false)
end

function M.test_rule_screen_as_first_line_interrupts_in_a_key()
    setupRule()
    bind(function()
        SpeechPipeline.speak("Options", SpeechPipeline.SCREEN)
    end)
    press(KEY_A)
    T.eq(spoken[1].interrupt, true)
end

function M.test_rule_repeat_within_one_answer_is_spoken_once()
    -- Ctrl+Space names the blocker, then the screen it opens has the same
    -- title.
    setupRule()
    bind(function()
        SpeechPipeline.speak("CHOOSE RESEARCH")
        SpeechPipeline.speak("Choose Research", SpeechPipeline.SCREEN)
        SpeechPipeline.speak("Pottery", SpeechPipeline.MORE)
    end)
    press(KEY_A)
    T.eq(#spoken, 2)
    T.eq(spoken[2].text, "Pottery")
end

function M.test_rule_same_words_for_a_new_key_are_spoken_again()
    setupRule()
    bind(function()
        SpeechPipeline.speak("grassland")
    end)
    press(KEY_A)
    TickPump.tick()
    now = 1
    press(KEY_A)
    T.eq(#spoken, 2)
end

function M.test_rule_rereads_dropped_when_the_key_tears_the_screens_down()
    -- Load from game: the Load menu closes and the Pause Menu re-reads on
    -- its way out to the load screen.
    setupRule()
    pushParent("Pause Menu")
    bind(function()
        SpeechPipeline.dropRereads()
        HandlerStack.removeByName("rule", true)
    end)
    spoken = T.captureSpeech()
    press(KEY_A)
    settle()
    T.eq(#spoken, 0)
end

return M
