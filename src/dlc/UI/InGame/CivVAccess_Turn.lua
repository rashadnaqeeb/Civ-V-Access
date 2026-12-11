-- Turn lifecycle announcements and the player's end-turn keybindings.
--
-- End turn is bound on Ctrl+Space and Ctrl+Enter; force end turn on
-- Ctrl+Shift+Space and Ctrl+Shift+Enter. The Enter chords mirror the
-- Space chords as a fallback: an app that registers Ctrl+Shift+Space as a
-- global hotkey (1Password's Quick Access default) intercepts it before
-- the game window ever sees the key, so the Space chord silently fails on
-- those machines. VK_RETURN also covers Numpad Enter -- the engine sends
-- VK 13 for both.
--
-- ActivePlayerTurnStart → "Turn N, year". Fires on every turn start and on
-- the first turn after LoadScreenClose; no special-casing needed because
-- the first-turn announcement reads correctly as "game started at turn 0,
-- 4000 BC" on its own.
--
-- ActivePlayerTurnEnd → "Turn ended". Covers our end-turn keys plus any
-- engine-internal auto-end (the "Auto End Turn" option, force-end via
-- CONTROL_FORCEENDTURN, the engine's own safety paths).
--
-- The end-turn keys dispatch the same branches the base EndTurn button
-- callback runs (`ActionInfoPanel.lua:OnEndTurnClicked`): read
-- GetEndTurnBlockingType; on a blocker, announce the matching TXT_KEY and
-- delegate to the engine's "take me to the blocker" action (ActivateNotif-
-- ication for screen blockers, SelectUnit+LookAt for unit blockers); on no
-- blocker, DoControl(CONTROL_ENDTURN) and let the ActivePlayerTurnEnd
-- listener say "Turn ended" when the engine confirms.
--
-- The force-end keys mirror the engine's Shift+Return. The engine's own
-- CONTROL_FORCEENDTURN handler (CvGame.cpp:3712 in Community-Patch-DLL)
-- only ends the turn when the blocker is NO_ENDTURN_BLOCKING_TYPE or
-- ENDTURN_BLOCKING_UNITS; any other blocker makes DoControl a silent
-- no-op. We read the blocker in Lua first and, for the bypassable cases,
-- call DoControl; otherwise we fall through to the same announce-and-open
-- path as the end-turn keys so the user hears what's in the way and gets
-- taken to it, instead of getting silence.
--
-- Multiplayer feedback: in networked MP, Events.ActivePlayerTurnEnd does
-- not fire on submit -- it fires when the wave actually completes -- so
-- the submit-time speech has to come from the dispatcher itself, right
-- after a successful DoControl(CONTROL_ENDTURN/FORCEENDTURN). The line is
-- "Waiting for players", matching the engine's own button relabel.
--
-- Policy Saving: the GAMEOPTION_POLICY_SAVING setup option does not stop
-- the engine raising ENDTURN_BLOCKING_POLICY -- it only makes the policy
-- notification user-dismissable (CvNotifications::MayUserDismiss). Base
-- ActionInfoPanel.lua puts that dismiss on a right-click of the End Turn
-- button (UI.RemoveNotification on the blocking index), and it is the game's
-- only path to banking culture instead of spending it, so the force-end keys
-- are its keyboard seat: dismiss, then carry on with whatever the engine
-- reports next. Dismissing suppresses the prompt until the next policy is
-- adopted, so this is a once-per-decision action rather than a per-turn one.
-- With the option off the engine refuses the dismiss, so we don't attempt it.
--
-- Multiplayer un-ready: if the player already submitted (HasSentNetTurn-
-- Complete) pressing an end-turn key un-readies them, matching base
-- behavior -- otherwise a player who submitted early would be stuck
-- spectating with no keyboard escape. Announces "End turn canceled"
-- because the post-state
-- after a successful un-ready is "back in active play"; the prior
-- "Waiting for players" line described the state the user just left,
-- which read as the inverse of what just happened.

Turn = {}

local MOD_SHIFT = 1
local MOD_CTRL = 2
local MOD_CTRL_SHIFT = MOD_CTRL + MOD_SHIFT

-- Blocker → base-game TXT_KEY lookup. Keys are the strings the end-turn
-- button displays for each blocker in ActionInfoPanel.lua:OnEndTurnDirty;
-- reusing them keeps the spoken label identical to what a sighted player
-- reads off the button. FREE_ITEMS has no fixed key -- the label is the
-- notification's own summary string, resolved dynamically. MINOR_QUEST
-- is intentionally absent: BNW's ActionInfoPanel.lua (the sole skin we
-- ship against) doesn't handle it either, which suggests the BNW engine
-- doesn't emit it as a blocker. A nil lookup here falls through to the
-- notification-activate path, matching base behavior for any unexpected
-- blocker the table doesn't cover.
local BLOCKER_TXT_KEY = {
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_POLICY] = "TXT_KEY_CHOOSE_POLICY",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_FREE_POLICY] = "TXT_KEY_CHOOSE_POLICY",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_RESEARCH] = "TXT_KEY_CHOOSE_RESEARCH",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_FREE_TECH] = "TXT_KEY_CHOOSE_FREE_TECH",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_PRODUCTION] = "TXT_KEY_CHOOSE_PRODUCTION",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_UNITS] = "TXT_KEY_UNIT_NEEDS_ORDERS",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_STACKED_UNITS] = "TXT_KEY_MOVE_STACKED_UNIT",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_UNIT_NEEDS_ORDERS] = "TXT_KEY_UNIT_NEEDS_ORDERS",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_UNIT_PROMOTION] = "TXT_KEY_UNIT_PROMOTION",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_CITY_RANGE_ATTACK] = "TXT_KEY_CITY_RANGE_ATTACK",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_DIPLO_VOTE] = "TXT_KEY_DIPLO_VOTE",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_FOUND_PANTHEON] = "TXT_KEY_NOTIFICATION_SUMMARY_ENOUGH_FAITH_FOR_PANTHEON",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_FOUND_RELIGION] = "TXT_KEY_NOTIFICATION_SUMMARY_FOUND_RELIGION",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_ENHANCE_RELIGION] = "TXT_KEY_NOTIFICATION_SUMMARY_ENHANCE_RELIGION",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_ADD_REFORMATION_BELIEF] = "TXT_KEY_NOTIFICATION_SUMMARY_ADD_REFORMATION_BELIEF",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_CHOOSE_ARCHAEOLOGY] = "TXT_KEY_NOTIFICATION_SUMMARY_CHOOSE_ARCHAEOLOGY",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_STEAL_TECH] = "TXT_KEY_NOTIFICATION_SPY_STEAL_BLOCKING",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_MAYA_LONG_COUNT] = "TXT_KEY_NOTIFICATION_MAYA_LONG_COUNT",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_FAITH_GREAT_PERSON] = "TXT_KEY_NOTIFICATION_FAITH_GREAT_PERSON",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_LEAGUE_CALL_FOR_PROPOSALS] = "TXT_KEY_NOTIFICATION_LEAGUE_PROPOSALS_NEEDED",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_LEAGUE_CALL_FOR_VOTES] = "TXT_KEY_NOTIFICATION_LEAGUE_VOTES_NEEDED",
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_CHOOSE_IDEOLOGY] = "TXT_KEY_NOTIFICATION_SUMMARY_CHOOSE_IDEOLOGY",
}

-- Unit-class blockers. These drive the engine's "find a ready unit, select,
-- center camera" branch rather than the ActivateNotification screen-opener.
-- UNIT_PROMOTION isn't in this set because it uses a different readiness
-- predicate (IsPromotionReady) and is checked separately.
local UNIT_BLOCKERS = {
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_UNITS] = true,
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_STACKED_UNITS] = true,
    [EndTurnBlockingTypes.ENDTURN_BLOCKING_UNIT_NEEDS_ORDERS] = true,
}

local speak = SpeechPipeline.speak

-- Interrupt by default. Queued when a line has already been spoken for this
-- keypress (the policy-dismiss confirmation) and the follow-up must land
-- behind it instead of clipping it.
local function say(text, queued)
    if queued then
        SpeechPipeline.speak(text, SpeechPipeline.MORE)
    else
        SpeechPipeline.speak(text)
    end
end

-- Once-per-turn acknowledgement of LekMod MP soft prompts (a pending proposal
-- vote / incoming deal). The first end-turn press announces and opens each
-- pending prompt; once every pending prompt has been acknowledged a further
-- press proceeds to end the turn, so the player is never trapped -- including
-- when a vote and a deal are pending at once. A single remembered key would
-- ping-pong between the two and never let the turn end, so this is a set of
-- acknowledged prompt keys, reset each turn start. Transient runtime state
-- only -- not persisted, so a save/load mid-turn simply re-prompts (harmless).
local softPromptAck = {}

local function blockerText(player, blockerType)
    if blockerType == EndTurnBlockingTypes.ENDTURN_BLOCKING_FREE_ITEMS then
        local idx = player:GetEndTurnBlockingNotificationIndex()
        local num = player:GetNumNotifications()
        for i = 0, num - 1 do
            if player:GetNotificationIndex(i) == idx then
                return player:GetNotificationSummaryStr(i)
            end
        end
        return nil
    end
    local key = BLOCKER_TXT_KEY[blockerType]
    if key == nil then
        return nil
    end
    return Text.key(key)
end

-- The launch bar speaks the same blocker text after the screen that
-- resolves it.
Turn.blockerText = blockerText

-- Mirrors ActionInfoPanel.lua:141-161. UNIT_PROMOTION iterates looking for
-- an IsPromotionReady unit; the other unit blockers use the player-level
-- GetFirstReadyUnit helper.
local function focusBlockerUnit(player, blockerType)
    if blockerType == EndTurnBlockingTypes.ENDTURN_BLOCKING_UNIT_PROMOTION then
        for v in player:Units() do
            if v:IsPromotionReady() then
                local plot = v:GetPlot()
                UI.LookAt(plot, 0)
                UI.SelectUnit(v)
                return
            end
        end
        return
    end
    local unit = player:GetFirstReadyUnit()
    if unit ~= nil then
        local plot = unit:GetPlot()
        UI.LookAt(plot, 0)
        UI.SelectUnit(unit)
    end
end

-- Announce the blocker label and run the engine's take-me-to-the-blocker
-- action. Shared between Ctrl+Space (always on a blocker) and Ctrl+Shift+
-- Space (when the blocker isn't one the engine will force past).
local function announceAndOpenBlocker(player, blockerType, queued)
    say(blockerText(player, blockerType), queued)
    if UNIT_BLOCKERS[blockerType] or blockerType == EndTurnBlockingTypes.ENDTURN_BLOCKING_UNIT_PROMOTION then
        focusBlockerUnit(player, blockerType)
    else
        UI.ActivateNotification(player:GetEndTurnBlockingNotificationIndex())
    end
end

-- Early-return gates shared by both key paths. Returns true when the
-- dispatcher should proceed, false when something upstream (turn inactive,
-- message burst, MP already-submitted) handled it.
local function passEndTurnGates(player)
    if not player:IsTurnActive() then
        return false
    end
    if Game.IsProcessingMessages() then
        return false
    end
    if PreGame.IsMultiplayerGame() and Network.HasSentNetTurnComplete() then
        if Network.SendTurnUnready() then
            speak(Text.key("TXT_KEY_CIVVACCESS_END_TURN_CANCELED"))
        else
            -- Server rejected the un-ready (e.g. turn already committed,
            -- host ended the grace period). Silent success would have the
            -- user thinking they pulled back when they didn't.
            Log.warn("Turn: SendTurnUnready refused; player remains submitted")
        end
        return false
    end
    return true
end

-- Networked-MP submit-time speech. ActivePlayerTurnEnd fires only at
-- wave completion in network MP, so without this the user gets silence
-- between pressing end-turn and the wave finishing (could be minutes).
-- Skips hotseat: there's no waiting -- hotseat hands off via PlayerChange.
local function announceSubmitted(queued)
    if Game:IsNetworkMultiPlayer() then
        say(Text.key("TXT_KEY_WAITING_FOR_PLAYERS"), queued)
    end
end

-- Dismiss the policy prompt so the culture banks instead of being spent (see
-- the header). Returns true when the blocker actually cleared. The engine
-- gates the dismiss on MayUserDismiss, which refuses without the setup
-- option, so a surviving blocker means the caller should fall back to the
-- normal announce-and-open rather than pretend the culture was saved.
local function dismissPolicyBlocker(player)
    if not Game.IsOption(GameOptionTypes.GAMEOPTION_POLICY_SAVING) then
        return false
    end
    UI.RemoveNotification(player:GetEndTurnBlockingNotificationIndex())
    if player:GetEndTurnBlockingType() == EndTurnBlockingTypes.ENDTURN_BLOCKING_POLICY then
        Log.warn("Turn: policy blocker survived UI.RemoveNotification; falling back to announce-and-open")
        return false
    end
    return true
end

-- LekMod MP soft prompts: a pending proposal vote or incoming deal that the
-- engine raises no end-turn blocker for. On the first end-turn press with one
-- pending, announce and open it (a blind player can't click LekMod's button-
-- side prompt); a second press with the same prompt still pending falls
-- through to actually end the turn. Inert on vanilla / VP (the seam reports
-- nothing pending). Returns true when it handled the press.
local function consumeSoftPrompt()
    local prompts = {
        {
            id = EngineData.pendingVoteProposalId(),
            prefix = "vote:",
            textKey = "TXT_KEY_CIVVACCESS_END_TURN_VOTE_PENDING",
            open = EngineData.openVoteProposal,
        },
        {
            id = EngineData.pendingDealSender(),
            prefix = "deal:",
            textKey = "TXT_KEY_CIVVACCESS_END_TURN_DEAL_PENDING",
            open = EngineData.openIncomingDeal,
        },
    }
    for _, prompt in ipairs(prompts) do
        if prompt.id >= 0 then
            local key = prompt.prefix .. prompt.id
            if not softPromptAck[key] then
                softPromptAck[key] = true
                speak(Text.key(prompt.textKey))
                prompt.open(prompt.id)
                return true
            end
        end
    end
    return false
end

-- The end-turn key whose DoControl the next ActivePlayerTurnEnd confirms:
-- { token = SpeechPipeline key token, more = the key already spoke its own
-- confirmation }. "Turn ended" answers that key (see onActivePlayerTurnEnd).
local _endTurnAnswer = nil

-- How long a single-player end-turn request may go unconfirmed before the
-- key reports that the turn did not end. ActivePlayerTurnEnd normally lands
-- within a few frames of the DoControl.
local END_TURN_CONFIRM_SECONDS = 1.5
Turn._now = os.clock

-- The engine can refuse an end-turn request without a word. DoControl is a
-- no-op while the UI has focus (CvGame::canDoControl), and a force-end only
-- excuses an awake unit with moves left for one update pass: the next pass
-- (CvGame::updateMoves, single player without a turn timer) finds the same
-- unit still awake and sends the turn back to unready. Outside networked
-- multiplayer, where ending is immediate, watch for the confirmation and,
-- if it does not come, say why the way Ctrl+Space does (blocker label, then
-- take the player to it). Runs as the key's answer through the token
-- TickPump.runOnce carries.
local function watchEndTurn(request)
    local player = Players[Game.GetActivePlayer()]
    if _endTurnAnswer ~= request or not player:IsTurnActive() then
        return
    end
    if Turn._now() < request.deadline then
        TickPump.runOnce(function()
            watchEndTurn(request)
        end)
        return
    end
    _endTurnAnswer = nil
    local blockerType = player:GetEndTurnBlockingType()
    Log.info("Turn: end-turn request not confirmed; blocker " .. tostring(blockerType))
    if blockerType == EndTurnBlockingTypes.NO_ENDTURN_BLOCKING_TYPE then
        say(Text.key("TXT_KEY_CIVVACCESS_END_TURN_REFUSED"), request.more)
        return
    end
    announceAndOpenBlocker(player, blockerType, request.more)
end

local function requestEndTurn(control, keySpoke)
    local request = {
        token = SpeechPipeline.currentKey(),
        more = keySpoke == true,
        deadline = Turn._now() + END_TURN_CONFIRM_SECONDS,
    }
    _endTurnAnswer = request
    Game.DoControl(control)
    if not Game:IsNetworkMultiPlayer() then
        TickPump.runOnce(function()
            watchEndTurn(request)
        end)
    end
end

local function endTurnDispatch()
    local player = Players[Game.GetActivePlayer()]
    if not passEndTurnGates(player) then
        return
    end
    local blockerType = player:GetEndTurnBlockingType()
    if blockerType == EndTurnBlockingTypes.NO_ENDTURN_BLOCKING_TYPE then
        if consumeSoftPrompt() then
            return
        end
        requestEndTurn(GameInfoTypes.CONTROL_ENDTURN)
        announceSubmitted()
        return
    end
    announceAndOpenBlocker(player, blockerType)
end

local function forceEndTurn()
    local player = Players[Game.GetActivePlayer()]
    if not passEndTurnGates(player) then
        return
    end
    local blockerType = player:GetEndTurnBlockingType()
    -- Policy Saving (see the header): bank the culture, announce it, then
    -- re-read the blocker and proceed with whatever sits behind the prompt --
    -- the turn itself when nothing does. The confirmation is spoken up front
    -- so the follow-up line queues behind it.
    local savedPolicy = false
    if blockerType == EndTurnBlockingTypes.ENDTURN_BLOCKING_POLICY and dismissPolicyBlocker(player) then
        savedPolicy = true
        speak(Text.key("TXT_KEY_CIVVACCESS_END_TURN_POLICY_SAVED"))
        blockerType = player:GetEndTurnBlockingType()
    end
    -- Engine's CONTROL_FORCEENDTURN (CvGame.cpp:3712) only ends the turn
    -- when the blocker is NONE or UNITS. Calling DoControl on any other
    -- blocker is a silent no-op, so we read first and fall back to the
    -- regular announce-and-open path when we know force wouldn't help.
    if
        blockerType == EndTurnBlockingTypes.NO_ENDTURN_BLOCKING_TYPE
        or blockerType == EndTurnBlockingTypes.ENDTURN_BLOCKING_UNITS
    then
        requestEndTurn(GameInfoTypes.CONTROL_FORCEENDTURN, savedPolicy)
        announceSubmitted(savedPolicy)
        return
    end
    announceAndOpenBlocker(player, blockerType, savedPolicy)
end

local function onActivePlayerTurnStart()
    -- New turn: any prior soft-prompt acknowledgements are stale.
    softPromptAck = {}
    local turn = Text.format("TXT_KEY_TP_TURN_COUNTER", Game.GetGameTurn())
    local year = Game.GetGameTurnYear()
    local dateKey
    if year < 0 then
        dateKey = "TXT_KEY_TIME_BC"
    else
        dateKey = "TXT_KEY_TIME_AD"
    end
    local date = Text.format(dateKey, math.abs(year))
    -- Queued so the turn line lands behind any popup speech that fires at
    -- turn-start (production blocker, tech choice, etc). NotificationAnnounce
    -- holds its own queue for ~0.5s past ActivePlayerTurnStart, so any
    -- inter-turn notifications come in after the turn line.
    SpeechPipeline.speak(Text.format("TXT_KEY_CIVVACCESS_TURN_START", turn, date), SpeechPipeline.EVENT)
end

local function onActivePlayerTurnEnd()
    -- "Turn ended" answers the end-turn key that asked for it, so it
    -- interrupts while that key is still the player's latest (in network
    -- MP the wave can finish long after, by which time the token has
    -- expired and the line queues). Following the key's own confirmation
    -- (policy culture banked) it queues behind it. A turn the player did not
    -- end with our keys (hotseat hand-off, the engine's own button) is a
    -- game event and queues behind whatever inter-turn speech is playing.
    local text = Text.key("TXT_KEY_CIVVACCESS_TURN_ENDED")
    local pending = _endTurnAnswer
    _endTurnAnswer = nil
    if pending ~= nil and pending.token ~= nil then
        local kind = pending.more and SpeechPipeline.MORE or nil
        SpeechPipeline.answering(pending.token, SpeechPipeline.speak, text, kind)
        return
    end
    SpeechPipeline.speak(text, SpeechPipeline.EVENT)
end

-- Optional single-player turn-start cue. Mirrors the "It's your turn"
-- sound base MPTurnPanel.lua plays unconditionally in MP. Gated off in
-- MP / hotseat so we don't double-play with that base call. Toggled
-- through F12 Settings (Notifications group).
local function onActivePlayerTurnStartSound()
    if civvaccess_shared.turnStartSound ~= true then
        return
    end
    if PreGame.IsMultiplayerGame() then
        return
    end
    Events.AudioPlay2DSound("AS2D_EVENT_ACTIVE_PLAYER_TURN_START")
end

local bind = HandlerStack.bind

-- ? help lines for the bindings below.
local HELP = {
    END = {
        keyLabel = "TXT_KEY_CIVVACCESS_TURN_HELP_KEY_END",
        description = "TXT_KEY_CIVVACCESS_TURN_HELP_DESC_END",
    },
    FORCE = {
        keyLabel = "TXT_KEY_CIVVACCESS_TURN_HELP_KEY_FORCE",
        description = "TXT_KEY_CIVVACCESS_TURN_HELP_DESC_FORCE",
    },
}

function Turn.getBindings()
    -- Each action is bound on its Space chord and the matching Enter chord;
    -- see the header for why the Enter mirror exists. VK_RETURN also covers
    -- Numpad Enter (same VK 13).
    local bindings = {
        bind(Keys.VK_SPACE, MOD_CTRL, endTurnDispatch, HELP.END),
        bind(Keys.VK_RETURN, MOD_CTRL, endTurnDispatch, HELP.END),
        bind(Keys.VK_SPACE, MOD_CTRL_SHIFT, forceEndTurn, HELP.FORCE),
        bind(Keys.VK_RETURN, MOD_CTRL_SHIFT, forceEndTurn, HELP.FORCE),
    }
    return { bindings = bindings }
end

-- Registers a fresh pair of turn listeners on every call (onInGameBoot
-- invokes this once per game load). See CivVAccess_Boot.lua's
-- LoadScreenClose registration for the rationale: load-game-from-game
-- kills the prior Context's env, stranding listeners that referenced its
-- globals.
function Turn.installListeners()
    Log.installEvent(Events, "ActivePlayerTurnStart", onActivePlayerTurnStart, "Turn")
    Log.installEvent(Events, "ActivePlayerTurnStart", onActivePlayerTurnStartSound, "Turn")
    Log.installEvent(Events, "ActivePlayerTurnEnd", onActivePlayerTurnEnd, "Turn")
end

-- Test seams. Listener tests reach the handlers through the Events.Add
-- capture pattern installed by installListeners, so the listener
-- functions don't need to be exposed here; dispatch seams do.
Turn._endTurnDispatch = endTurnDispatch
Turn._forceEndTurn = forceEndTurn
