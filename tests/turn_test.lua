-- Turn-module tests. Covers the Ctrl+Space / Ctrl+Shift+Space dispatch
-- branches (no-blocker end, per-blocker announce-and-activate, unit-blocker
-- select-and-center, promotion-blocker iterate-for-ready, multiplayer
-- already-submitted un-ready) and the turn-lifecycle listeners
-- (turn-start "Turn: N, year" formatting for both BC and AD, turn-end
-- "Turn ended"). Engine seams that get capturing stubs: DoControl,
-- ActivateNotification, SelectUnit, LookAt, SendTurnUnready, and the
-- Events.ActivePlayerTurn{Start,End} .Add hooks.

local T = require("support")
local M = {}

-- Game text keys the production code pulls in (blocker labels, turn
-- counter, AD/BC formats). Bare CivVAccess_Strings only covers our own
-- keys; the production Locale.ConvertTextKey resolves game keys from the
-- engine's XML. We mirror the exact XML templates here so the final
-- assertion reads as what a sighted player would see.
local GAME_TEXT = {
    ["TXT_KEY_TP_TURN_COUNTER"] = "Turn: {1_Nim}",
    ["TXT_KEY_TIME_AD"] = "{1_Date} AD",
    ["TXT_KEY_TIME_BC"] = "{1_Date} BC",
    ["TXT_KEY_CHOOSE_POLICY"] = "Choose Policy",
    ["TXT_KEY_CHOOSE_RESEARCH"] = "Choose Research",
    ["TXT_KEY_CHOOSE_FREE_TECH"] = "Choose Free Tech",
    ["TXT_KEY_CHOOSE_PRODUCTION"] = "Choose Production",
    ["TXT_KEY_UNIT_NEEDS_ORDERS"] = "Unit Needs Orders",
    ["TXT_KEY_MOVE_STACKED_UNIT"] = "Move Stacked Unit",
    ["TXT_KEY_UNIT_PROMOTION"] = "Unit Promotion Available",
    ["TXT_KEY_WAITING_FOR_PLAYERS"] = "Waiting for players",
}

local spoken
local doControlCalls
local activateNotificationCalls
local removeNotificationCalls
local selectedUnits
local lookAtPlots
local sendUnreadyCalls
local sendUnreadyResult
local loggedWarnings
local startListeners
local endListeners
local activePlayer

local function setup()
    T.installLocaleStrings(GAME_TEXT)

    dofile("src/dlc/UI/Shared/CivVAccess_HandlerStack.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_TextFilter.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_SpeechPipeline.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_TickPump.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_Text.lua")
    dofile("src/dlc/UI/InGame/CivVAccess_Turn.lua")
    TickPump._reset()

    HandlerStack._reset()
    SpeechPipeline._reset()

    spoken = T.captureSpeech()

    loggedWarnings = {}
    Log.warn = function(msg)
        loggedWarnings[#loggedWarnings + 1] = msg
    end

    doControlCalls = {}
    activateNotificationCalls = {}
    removeNotificationCalls = {}
    selectedUnits = {}
    lookAtPlots = {}
    sendUnreadyCalls = 0
    sendUnreadyResult = true
    startListeners = {}
    endListeners = {}

    Game.DoControl = function(id)
        doControlCalls[#doControlCalls + 1] = id
    end
    Game.GetActivePlayer = function()
        return 0
    end
    Game.IsProcessingMessages = function()
        return false
    end
    Game.GetGameTurn = function()
        return 0
    end
    Game.GetGameTurnYear = function()
        return 0
    end
    Game.IsNetworkMultiPlayer = function()
        return false
    end
    -- Allow Policy Saving off by default; the policy-dismiss suites turn it on.
    Game.IsOption = function(_option)
        return false
    end

    UI.ActivateNotification = function(idx)
        activateNotificationCalls[#activateNotificationCalls + 1] = idx
    end
    UI.RemoveNotification = function(idx)
        removeNotificationCalls[#removeNotificationCalls + 1] = idx
    end
    UI.SelectUnit = function(u)
        selectedUnits[#selectedUnits + 1] = u
    end
    UI.LookAt = function(plot, _flag)
        lookAtPlots[#lookAtPlots + 1] = plot
    end

    GameInfoTypes.CONTROL_ENDTURN = 101
    GameInfoTypes.CONTROL_FORCEENDTURN = 102

    PreGame = PreGame or {}
    PreGame.IsMultiplayerGame = function()
        return false
    end

    Network = Network or {}
    Network.HasSentNetTurnComplete = function()
        return false
    end
    Network.SendTurnUnready = function()
        sendUnreadyCalls = sendUnreadyCalls + 1
        return sendUnreadyResult
    end

    Events.ActivePlayerTurnStart = {
        Add = function(fn)
            startListeners[#startListeners + 1] = fn
        end,
    }
    Events.ActivePlayerTurnEnd = {
        Add = function(fn)
            endListeners[#endListeners + 1] = fn
        end,
    }

    -- EngineData soft-prompt seam: inert by default (vanilla / VP report
    -- nothing pending), matching the global vanilla body run.lua loads. Soft-
    -- prompt tests override these; resetting here keeps each test isolated and
    -- keeps the existing no-blocker path (which now consults the seam) inert.
    EngineData.pendingVoteProposalId = function()
        return -1
    end
    EngineData.pendingDealSender = function()
        return -1
    end
    EngineData.openVoteProposal = function() end
    EngineData.openIncomingDeal = function() end

    activePlayer = {
        _turnActive = true,
        IsTurnActive = function(self)
            return self._turnActive
        end,
        GetEndTurnBlockingType = function()
            return EndTurnBlockingTypes.NO_ENDTURN_BLOCKING_TYPE
        end,
        GetEndTurnBlockingNotificationIndex = function()
            return 7
        end,
        GetNumNotifications = function()
            return 0
        end,
        GetNotificationIndex = function(_, _)
            return -1
        end,
        GetNotificationSummaryStr = function(_, _)
            return ""
        end,
        GetFirstReadyUnit = function()
            return nil
        end,
        Units = function()
            return function()
                return nil
            end
        end,
    }
    Players[0] = activePlayer
end

-- Turn-start listener --------------------------------------------------

function M.test_turn_start_announces_turn_and_ad_year()
    -- Queued (not interrupt) so the turn line lands behind any popup
    -- speech that fires at turn-start. NotificationAnnounce holds its own
    -- queue past ActivePlayerTurnStart, so notifications come after.
    setup()
    Turn.installListeners()
    Game.GetGameTurn = function()
        return 42
    end
    Game.GetGameTurnYear = function()
        return 1950
    end
    startListeners[1]()
    T.eq(#spoken, 1)
    T.eq(spoken[1].text, "Turn: 42, 1950 AD")
    T.eq(spoken[1].interrupt, false)
end

function M.test_turn_start_announces_bc_year_with_absolute_value()
    -- Engine returns negative years for BC; the listener flips sign before
    -- substituting into TXT_KEY_TIME_BC so the user hears "4000 BC" not
    -- "-4000 BC".
    setup()
    Turn.installListeners()
    Game.GetGameTurn = function()
        return 0
    end
    Game.GetGameTurnYear = function()
        return -4000
    end
    startListeners[1]()
    T.eq(spoken[1].text, "Turn: 0, 4000 BC")
end

function M.test_turn_end_without_our_key_queues()
    -- A turn ended some other way (hotseat hand-off, the engine's button) is a
    -- game event: it queues behind the inter-turn speech already playing.
    setup()
    Turn.installListeners()
    endListeners[1]()
    T.eq(spoken[1].text, "Turn ended")
    T.eq(spoken[1].interrupt, false)
end

function M.test_turn_end_answers_the_end_turn_key()
    -- The confirmation arrives as an engine event after Ctrl+Space's own
    -- handling, and still answers it.
    setup()
    Turn.installListeners()
    T.pressKey()
    Turn._endTurnDispatch()
    TickPump.tick()
    endListeners[1]()
    T.eq(spoken[1].text, "Turn ended")
    T.eq(spoken[1].interrupt, true)
end

-- Turn-start sound listener -------------------------------------------

local function captureSoundCalls()
    local calls = {}
    Events.AudioPlay2DSound = function(id)
        calls[#calls + 1] = id
    end
    return calls
end

local function fireAllStartListeners()
    for _, fn in ipairs(startListeners) do
        fn()
    end
end

function M.test_turn_start_plays_sound_when_pref_on_in_single_player()
    -- Pref on + SP: the optional cue fires. Mirrors the "It's your turn"
    -- sound base MPTurnPanel.lua plays unconditionally in MP, giving SP
    -- the same alt-tab-friendly audio cue.
    setup()
    local soundCalls = captureSoundCalls()
    civvaccess_shared.turnStartSound = true
    Turn.installListeners()
    fireAllStartListeners()
    T.eq(#soundCalls, 1)
    T.eq(soundCalls[1], "AS2D_EVENT_ACTIVE_PLAYER_TURN_START")
end

function M.test_turn_start_skips_sound_when_pref_off()
    -- Pref off (or unseeded): no cue. Default state for users who
    -- haven't visited F12 Settings.
    setup()
    local soundCalls = captureSoundCalls()
    civvaccess_shared.turnStartSound = false
    Turn.installListeners()
    fireAllStartListeners()
    T.eq(#soundCalls, 0)
end

function M.test_turn_start_skips_sound_in_multiplayer_to_avoid_double_play()
    -- Pref on but in MP: base MPTurnPanel.lua already plays the same cue
    -- unconditionally, so our listener bails to keep the cue single.
    -- PreGame.IsMultiplayerGame is true for hotseat too, so this gate
    -- covers hotseat as well.
    setup()
    local soundCalls = captureSoundCalls()
    civvaccess_shared.turnStartSound = true
    PreGame.IsMultiplayerGame = function()
        return true
    end
    Turn.installListeners()
    fireAllStartListeners()
    T.eq(#soundCalls, 0)
end

-- endTurnDispatch -------------------------------------------------------

function M.test_dispatch_no_blocker_calls_do_control_end_turn()
    setup()
    Turn._endTurnDispatch()
    T.eq(#doControlCalls, 1)
    T.eq(doControlCalls[1], GameInfoTypes.CONTROL_ENDTURN)
    -- No announcement from the dispatcher; ActivePlayerTurnEnd listener
    -- says "Turn ended" when the engine confirms.
    T.eq(#spoken, 0)
end

function M.test_dispatch_early_returns_when_turn_not_active()
    setup()
    activePlayer._turnActive = false
    Turn._endTurnDispatch()
    T.eq(#doControlCalls, 0)
    T.eq(#spoken, 0)
end

function M.test_dispatch_early_returns_when_processing_messages()
    -- IsProcessingMessages guards against firing mid-burst. Matches the
    -- base game's OnEndTurnClicked to avoid desync.
    setup()
    Game.IsProcessingMessages = function()
        return true
    end
    Turn._endTurnDispatch()
    T.eq(#doControlCalls, 0)
end

function M.test_dispatch_screen_blocker_announces_and_activates_notification()
    setup()
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_RESEARCH
    end
    Turn._endTurnDispatch()
    T.eq(spoken[1].text, "Choose Research")
    T.eq(#activateNotificationCalls, 1)
    T.eq(activateNotificationCalls[1], 7)
    T.eq(#doControlCalls, 0)
end

function M.test_dispatch_free_items_blocker_reads_dynamic_notification_summary()
    -- FREE_ITEMS has no fixed TXT_KEY; the label is the active notification's
    -- summary string, located by matching the blocking index against the
    -- player's notification list.
    setup()
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_FREE_ITEMS
    end
    activePlayer.GetEndTurnBlockingNotificationIndex = function()
        return 42
    end
    activePlayer.GetNumNotifications = function()
        return 2
    end
    activePlayer.GetNotificationIndex = function(_, i)
        if i == 0 then
            return 7
        end
        return 42
    end
    activePlayer.GetNotificationSummaryStr = function(_, i)
        if i == 0 then
            return "unrelated"
        end
        return "Free Great Prophet!"
    end
    Turn._endTurnDispatch()
    T.eq(spoken[1].text, "Free Great Prophet!")
    T.eq(#activateNotificationCalls, 1)
end

function M.test_dispatch_unit_blocker_selects_first_ready_unit_and_centers()
    setup()
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_UNITS
    end
    local plot = { id = "p1" }
    local unit = {
        GetPlot = function()
            return plot
        end,
    }
    activePlayer.GetFirstReadyUnit = function()
        return unit
    end
    Turn._endTurnDispatch()
    T.eq(spoken[1].text, "Unit Needs Orders")
    T.eq(#selectedUnits, 1)
    T.eq(selectedUnits[1], unit)
    T.eq(#lookAtPlots, 1)
    T.eq(lookAtPlots[1], plot)
    T.eq(#activateNotificationCalls, 0)
end

function M.test_dispatch_promotion_blocker_iterates_for_ready_unit()
    -- UNIT_PROMOTION uses its own predicate (IsPromotionReady) rather than
    -- GetFirstReadyUnit; iterates the player's units to find the first
    -- one that's actually eligible for promotion.
    setup()
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_UNIT_PROMOTION
    end
    local plot = { id = "plotPromo" }
    local notReady = {
        IsPromotionReady = function()
            return false
        end,
        GetPlot = function()
            return plot
        end,
    }
    local ready = {
        IsPromotionReady = function()
            return true
        end,
        GetPlot = function()
            return plot
        end,
    }
    local seq = { notReady, ready }
    activePlayer.Units = function()
        local i = 0
        return function()
            i = i + 1
            return seq[i]
        end
    end
    Turn._endTurnDispatch()
    T.eq(spoken[1].text, "Unit Promotion Available")
    T.eq(selectedUnits[1], ready)
end

function M.test_dispatch_mp_submit_announces_waiting_for_players()
    -- In networked MP, Events.ActivePlayerTurnEnd fires only at wave
    -- completion, so the submit-time speech has to come from the
    -- dispatcher. "Waiting for players" matches the engine's button
    -- relabel. Hotseat and SP stay silent (the existing turn-ended
    -- listener covers them).
    setup()
    Game.IsNetworkMultiPlayer = function()
        return true
    end
    Turn._endTurnDispatch()
    T.eq(#doControlCalls, 1)
    T.eq(doControlCalls[1], GameInfoTypes.CONTROL_ENDTURN)
    T.eq(spoken[1].text, "Waiting for players")
end

function M.test_dispatch_hotseat_submit_stays_silent()
    -- PreGame.IsMultiplayerGame is true in hotseat too, but
    -- Game.IsNetworkMultiPlayer is false. Hotseat hands off via
    -- PlayerChange and has no remote players to wait on, so no
    -- "Waiting for players" line.
    setup()
    PreGame.IsMultiplayerGame = function()
        return true
    end
    Turn._endTurnDispatch()
    T.eq(#doControlCalls, 1)
    T.eq(#spoken, 0)
end

function M.test_dispatch_mp_already_submitted_unreadies_and_announces_canceled()
    -- After the player has already sent the network turn-complete message,
    -- pressing Ctrl+Space un-readies them so they aren't stuck spectating.
    -- The announcement describes the post-state ("End turn canceled" --
    -- the player is back in active play), not the state they just left.
    -- Gated on SendTurnUnready success so a rejection doesn't mislead.
    setup()
    PreGame.IsMultiplayerGame = function()
        return true
    end
    Network.HasSentNetTurnComplete = function()
        return true
    end
    Turn._endTurnDispatch()
    T.eq(spoken[1].text, "End turn canceled")
    T.eq(sendUnreadyCalls, 1)
    T.eq(#doControlCalls, 0)
end

function M.test_dispatch_mp_unready_refused_logs_warning_and_stays_silent()
    -- SendTurnUnready can be rejected server-side (turn already committed,
    -- grace period expired). Matching the "no silent failures" rule: log
    -- the refusal instead of announcing a state transition that didn't
    -- happen.
    setup()
    PreGame.IsMultiplayerGame = function()
        return true
    end
    Network.HasSentNetTurnComplete = function()
        return true
    end
    sendUnreadyResult = false
    Turn._endTurnDispatch()
    T.eq(#spoken, 0)
    T.eq(sendUnreadyCalls, 1)
    T.truthy(#loggedWarnings > 0, "expected warn on refused un-ready")
end

-- forceEndTurn ----------------------------------------------------------

function M.test_force_end_turn_with_no_blocker_calls_do_control_force()
    setup()
    Turn._forceEndTurn()
    T.eq(#doControlCalls, 1)
    T.eq(doControlCalls[1], GameInfoTypes.CONTROL_FORCEENDTURN)
    T.eq(#spoken, 0)
end

function M.test_force_end_turn_with_units_blocker_calls_do_control_force()
    -- ENDTURN_BLOCKING_UNITS is the one blocker the engine will force past
    -- (CvGame.cpp:3712 gates on NONE or UNITS). Ctrl+Shift+Space here
    -- skips the announce-and-select-unit path Ctrl+Space would run, and
    -- actually ends the turn.
    setup()
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_UNITS
    end
    Turn._forceEndTurn()
    T.eq(doControlCalls[1], GameInfoTypes.CONTROL_FORCEENDTURN)
    T.eq(#activateNotificationCalls, 0)
    T.eq(#selectedUnits, 0)
    T.eq(#spoken, 0)
end

function M.test_force_end_turn_with_screen_blocker_falls_through_to_announce()
    -- The engine's CONTROL_FORCEENDTURN is a silent no-op for any blocker
    -- other than NONE or UNITS, so we match its semantics: read the
    -- blocker, announce it, open the notification screen, skip DoControl.
    setup()
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_RESEARCH
    end
    Turn._forceEndTurn()
    T.eq(spoken[1].text, "Choose Research")
    T.eq(activateNotificationCalls[1], 7)
    T.eq(#doControlCalls, 0)
end

function M.test_force_end_turn_with_stacked_units_blocker_selects_unit()
    -- STACKED_UNITS is a unit-type blocker the engine refuses to force
    -- past (only UNITS is bypassable), so force falls through to the
    -- same select-first-ready path Ctrl+Space runs.
    setup()
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_STACKED_UNITS
    end
    local plot = { id = "pStack" }
    local unit = {
        GetPlot = function()
            return plot
        end,
    }
    activePlayer.GetFirstReadyUnit = function()
        return unit
    end
    Turn._forceEndTurn()
    T.eq(spoken[1].text, "Move Stacked Unit")
    T.eq(selectedUnits[1], unit)
    T.eq(#doControlCalls, 0)
end

function M.test_force_end_turn_mp_already_submitted_unreadies()
    -- Same un-ready path as Ctrl+Space. A player who force-submitted early
    -- still needs a way out, and the engine's CONTROL_FORCEENDTURN doesn't
    -- touch network state anyway.
    setup()
    PreGame.IsMultiplayerGame = function()
        return true
    end
    Network.HasSentNetTurnComplete = function()
        return true
    end
    Turn._forceEndTurn()
    T.eq(spoken[1].text, "End turn canceled")
    T.eq(sendUnreadyCalls, 1)
    T.eq(#doControlCalls, 0)
end

function M.test_force_end_turn_mp_submit_announces_waiting_for_players()
    -- Ctrl+Shift+Space submit path mirrors Ctrl+Space: in network MP the
    -- dispatcher carries the submit-time speech because ActivePlayerTurn-
    -- End fires only at wave completion.
    setup()
    Game.IsNetworkMultiPlayer = function()
        return true
    end
    Turn._forceEndTurn()
    T.eq(#doControlCalls, 1)
    T.eq(doControlCalls[1], GameInfoTypes.CONTROL_FORCEENDTURN)
    T.eq(spoken[1].text, "Waiting for players")
end

function M.test_force_end_turn_respects_is_processing_messages()
    setup()
    Game.IsProcessingMessages = function()
        return true
    end
    Turn._forceEndTurn()
    T.eq(#doControlCalls, 0)
end

-- Policy Saving dismiss -------------------------------------------------

-- Seats a POLICY blocker that clears once UI.RemoveNotification runs, which
-- is what the engine does when Allow Policy Saving is on. `after` is what
-- GetEndTurnBlockingType reports post-dismiss, so a suite can park another
-- blocker behind the policy prompt.
local function seatDismissablePolicyBlocker(after)
    Game.IsOption = function(option)
        return option == GameOptionTypes.GAMEOPTION_POLICY_SAVING
    end
    local dismissed = false
    activePlayer.GetEndTurnBlockingType = function()
        if dismissed then
            return after or EndTurnBlockingTypes.NO_ENDTURN_BLOCKING_TYPE
        end
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_POLICY
    end
    UI.RemoveNotification = function(idx)
        removeNotificationCalls[#removeNotificationCalls + 1] = idx
        dismissed = true
    end
end

function M.test_force_end_turn_dismisses_policy_blocker_and_ends_turn()
    -- Allow Policy Saving only makes the policy notification dismissable
    -- (CvNotifications::MayUserDismiss); base ActionInfoPanel.lua spends that
    -- on a right-click of the End Turn button. Ctrl+Shift+Space is our
    -- keyboard seat for it: dismiss, confirm the culture is kept, end the turn.
    -- Without this the policy screen is the only way past the blocker and a
    -- blind player cannot save policies at all.
    setup()
    seatDismissablePolicyBlocker()
    Turn._forceEndTurn()
    T.eq(removeNotificationCalls[1], 7)
    T.eq(spoken[1].text, "Policy skipped, culture kept")
    T.eq(#doControlCalls, 1)
    T.eq(doControlCalls[1], GameInfoTypes.CONTROL_FORCEENDTURN)
    T.eq(#activateNotificationCalls, 0)
end

function M.test_force_end_turn_leaves_policy_blocker_alone_without_the_option()
    -- Option off: the engine refuses the dismiss, so attempting it would be a
    -- silent no-op that swallowed the keypress. Behave exactly as before --
    -- announce the blocker and open the policy screen.
    setup()
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_POLICY
    end
    Turn._forceEndTurn()
    T.eq(#removeNotificationCalls, 0)
    T.eq(spoken[1].text, "Choose Policy")
    T.eq(activateNotificationCalls[1], 7)
    T.eq(#doControlCalls, 0)
end

function M.test_force_end_turn_falls_back_when_policy_dismiss_is_refused()
    -- Option reads on but the blocker survives the dismiss (engine disagreed).
    -- Speaking "culture kept" here would be a flat lie about what the press
    -- did, so fall through to announce-and-open and log why.
    setup()
    Game.IsOption = function(option)
        return option == GameOptionTypes.GAMEOPTION_POLICY_SAVING
    end
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_POLICY
    end
    Turn._forceEndTurn()
    T.eq(#removeNotificationCalls, 1)
    T.eq(spoken[1].text, "Choose Policy")
    T.eq(activateNotificationCalls[1], 7)
    T.eq(#doControlCalls, 0)
    T.eq(#loggedWarnings, 1)
end

function M.test_force_end_turn_queues_the_next_blocker_behind_the_policy_line()
    -- A second blocker can sit behind the policy prompt. Its announcement is
    -- an interrupt on every other path, which would clip the confirmation the
    -- player just earned, so it queues when the dismiss spoke first.
    setup()
    seatDismissablePolicyBlocker(EndTurnBlockingTypes.ENDTURN_BLOCKING_PRODUCTION)
    T.pressKey()
    Turn._forceEndTurn()
    T.eq(#spoken, 2)
    T.eq(spoken[1].text, "Policy skipped, culture kept")
    T.eq(spoken[1].interrupt, true)
    T.eq(spoken[2].text, "Choose Production")
    T.eq(spoken[2].interrupt, false)
    T.eq(activateNotificationCalls[1], 7)
    T.eq(#doControlCalls, 0)
end

function M.test_force_end_turn_queues_mp_submit_line_behind_the_policy_line()
    -- Same clipping risk on the network-MP submit line, which interrupts on
    -- the ordinary force-end path.
    setup()
    Game.IsNetworkMultiPlayer = function()
        return true
    end
    seatDismissablePolicyBlocker()
    T.pressKey()
    Turn._forceEndTurn()
    T.eq(#spoken, 2)
    T.eq(spoken[1].text, "Policy skipped, culture kept")
    T.eq(spoken[1].interrupt, true)
    T.eq(spoken[2].text, "Waiting for players")
    T.eq(spoken[2].interrupt, false)
end

function M.test_end_turn_never_dismisses_the_policy_blocker()
    -- Ctrl+Space stays the "show me the blocker" key even with Allow Policy
    -- Saving on. Banking culture suppresses the prompt until the next policy
    -- is adopted, so it belongs behind the deliberate two-modifier chord, not
    -- the key the player hits every turn.
    setup()
    seatDismissablePolicyBlocker()
    Turn._endTurnDispatch()
    T.eq(#removeNotificationCalls, 0)
    T.eq(spoken[1].text, "Choose Policy")
    T.eq(activateNotificationCalls[1], 7)
    T.eq(#doControlCalls, 0)
end

-- LekMod end-turn soft prompts -----------------------------------------

function M.test_soft_prompt_pending_vote_announces_opens_and_blocks_end()
    -- No engine blocker, but the seam reports a proposal awaiting the player's
    -- vote: announce it, open the proposal popup, and do NOT end the turn, so a
    -- blind player who drives end-turn by hotkey still reaches the vote.
    setup()
    local opened = {}
    EngineData.pendingVoteProposalId = function()
        return 5
    end
    EngineData.openVoteProposal = function(id)
        opened[#opened + 1] = id
    end
    Turn._endTurnDispatch()
    T.eq(spoken[1].text, "Proposal awaiting your vote")
    T.eq(opened[1], 5)
    T.eq(#doControlCalls, 0, "turn not ended on first press")
end

function M.test_soft_prompt_second_press_same_proposal_ends_turn()
    -- Per-turn acknowledgement: a second press with the same proposal still
    -- pending falls through and actually ends the turn (the player chose not to
    -- vote). Without this the player would be trapped, unable to end the turn.
    setup()
    EngineData.pendingVoteProposalId = function()
        return 5
    end
    Turn._endTurnDispatch()
    Turn._endTurnDispatch()
    T.eq(#doControlCalls, 1)
    T.eq(doControlCalls[1], GameInfoTypes.CONTROL_ENDTURN)
end

function M.test_soft_prompt_ack_resets_on_new_turn()
    -- The acknowledgement is per-turn: a new turn re-prompts a still-pending
    -- proposal rather than silently ending. Guards against an ack leaking
    -- across turns and swallowing the prompt on the next turn's first press.
    setup()
    Turn.installListeners()
    local opened = {}
    EngineData.pendingVoteProposalId = function()
        return 5
    end
    EngineData.openVoteProposal = function(id)
        opened[#opened + 1] = id
    end
    Turn._endTurnDispatch() -- ack proposal 5
    startListeners[1]() -- ActivePlayerTurnStart resets the ack
    Turn._endTurnDispatch() -- still pending -> re-prompts, does not end
    T.eq(#opened, 2, "ack reset on turn start re-prompts the still-pending vote")
    T.eq(#doControlCalls, 0)
end

function M.test_soft_prompt_pending_deal_announces_and_opens()
    -- A pending incoming deal (no vote pending) announces and opens the deal,
    -- landing on the trade reader. Deal player id 0 is valid and must prompt.
    setup()
    local opened = {}
    EngineData.pendingDealSender = function()
        return 0
    end
    EngineData.openIncomingDeal = function(sender)
        opened[#opened + 1] = sender
    end
    Turn._endTurnDispatch()
    T.eq(spoken[1].text, "Deal awaiting your response")
    T.eq(opened[1], 0)
    T.eq(#doControlCalls, 0)
end

function M.test_soft_prompt_vote_and_deal_pending_both_ack_then_end()
    -- Both a pending vote and a pending deal at once: each is announced once
    -- across presses, then a further press ends the turn. A single remembered
    -- key would ping-pong between the two prompts and never let the turn end,
    -- trapping the player.
    setup()
    local opened = {}
    EngineData.pendingVoteProposalId = function()
        return 5
    end
    EngineData.pendingDealSender = function()
        return 2
    end
    EngineData.openVoteProposal = function(id)
        opened[#opened + 1] = "vote:" .. id
    end
    EngineData.openIncomingDeal = function(sender)
        opened[#opened + 1] = "deal:" .. sender
    end
    Turn._endTurnDispatch() -- announces + opens the vote
    Turn._endTurnDispatch() -- vote acked -> announces + opens the deal
    T.eq(#doControlCalls, 0, "turn not ended while a prompt is still unacknowledged")
    Turn._endTurnDispatch() -- both acked -> ends the turn
    T.eq(opened[1], "vote:5")
    T.eq(opened[2], "deal:2")
    T.eq(#doControlCalls, 1, "turn ends once both prompts acknowledged")
    T.eq(doControlCalls[1], GameInfoTypes.CONTROL_ENDTURN)
end

-- Bindings surface ------------------------------------------------------

local function findBinding(bindings, key, mods)
    for _, b in ipairs(bindings) do
        if b.key == key and (b.mods or 0) == mods then
            return b
        end
    end
end

function M.test_bindings_expose_end_turn_chords()
    setup()
    local MOD_CTRL = 2
    local MOD_CTRL_SHIFT = 3
    local b = Turn.getBindings()
    T.truthy(findBinding(b.bindings, Keys.VK_SPACE, MOD_CTRL), "Ctrl+Space registered")
    T.truthy(findBinding(b.bindings, Keys.VK_RETURN, MOD_CTRL), "Ctrl+Enter registered")
    T.truthy(findBinding(b.bindings, Keys.VK_SPACE, MOD_CTRL_SHIFT), "Ctrl+Shift+Space registered")
    T.truthy(findBinding(b.bindings, Keys.VK_RETURN, MOD_CTRL_SHIFT), "Ctrl+Shift+Enter registered")
    T.eq(findBinding(b.bindings, Keys.VK_SPACE, MOD_CTRL).help, findBinding(b.bindings, Keys.VK_RETURN, MOD_CTRL).help)
    T.eq(
        findBinding(b.bindings, Keys.VK_SPACE, MOD_CTRL_SHIFT).help,
        findBinding(b.bindings, Keys.VK_RETURN, MOD_CTRL_SHIFT).help,
        "each Space / Enter pair shares one help line"
    )
end

function M.test_turn_end_follows_the_banked_policy_line()
    setup()
    Turn.installListeners()
    seatDismissablePolicyBlocker()
    T.pressKey()
    Turn._forceEndTurn()
    endListeners[1]()
    T.eq(spoken[1].text, "Policy skipped, culture kept")
    T.eq(spoken[2].text, "Turn ended")
    T.eq(spoken[2].interrupt, false, "queues behind the key's own confirmation")
end

-- End-turn confirmation ------------------------------------------------------
-- The engine can drop an end-turn request without a word (a force-end with an
-- awake unit that still has moves, a focused UI). Outside networked MP the key
-- waits for ActivePlayerTurnEnd and, if it does not come, says why.

-- Drive the turn module's clock and TickPump frames together.
local function useTurnClock()
    local now = 0
    Turn._now = function()
        return now
    end
    return function(seconds)
        now = now + seconds
        TickPump.tick()
    end
end

local function seatUnitBlocker()
    activePlayer.GetEndTurnBlockingType = function()
        return EndTurnBlockingTypes.ENDTURN_BLOCKING_UNITS
    end
    local unit = {
        GetPlot = function()
            return {}
        end,
    }
    activePlayer.GetFirstReadyUnit = function()
        return unit
    end
    return unit
end

function M.test_refused_force_end_turn_names_the_blocker()
    setup()
    local unit = seatUnitBlocker()
    local advance = useTurnClock()
    T.pressKey()
    Turn._forceEndTurn()
    advance(0.5)
    T.eq(#spoken, 0, "still waiting for the engine")
    advance(1.5)
    T.eq(spoken[1].text, "Unit Needs Orders")
    T.eq(spoken[1].interrupt, true, "it answers the key")
    T.eq(selectedUnits[1], unit, "taken to the unit, as Ctrl+Space does")
end

function M.test_confirmed_force_end_turn_says_only_turn_ended()
    setup()
    Turn.installListeners()
    seatUnitBlocker()
    local advance = useTurnClock()
    T.pressKey()
    Turn._forceEndTurn()
    advance(0.1)
    endListeners[1]()
    advance(2)
    T.eq(#spoken, 1)
    T.eq(spoken[1].text, "Turn ended")
end

function M.test_refused_end_turn_without_a_blocker_says_so()
    setup()
    local advance = useTurnClock()
    T.pressKey()
    Turn._endTurnDispatch()
    advance(2)
    T.eq(spoken[1].text, "Turn not ended")
end

return M
