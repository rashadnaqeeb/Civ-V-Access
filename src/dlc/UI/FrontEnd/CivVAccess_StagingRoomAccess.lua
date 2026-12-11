-- StagingRoom accessibility wiring. Two-tab BaseMenu, three on LekMod.
--   Players tab: LocalReadyCheck (top-level for speed), the LekMod draft's
--     own-bans and own-hand groups where that mod is running, your-seat Group
--     (wraps the fixed Host-grid Controls), then one Group per populated
--     non-local slot from civvaccess_shared._stagingSlotInstances, then
--     LaunchButton (rarely visible -- host + loading-save only) and Back.
--   Game Options tab: map / size / speed / era / turn-mode pulldowns,
--     minor-civs slider, max-turns + turn-timer checkbox-edit pairs,
--     scenario check, and Groups for Victory Conditions / Game Options /
--     DLC Allowed built off the same InstanceManager m_AllocatedInstances
--     tables MPGameSetup uses (identical because both include MPGameOptions).
--   Draft tab (LekMod only): the civ draft's phase, readiness, rules and host
--     controls. See CivVAccess_LekModDraft.
--
-- Tab showPanel flips the visual panel with our tab. Which call does that
-- depends on the body: base pairs OnPlayersPageTab / OnOptionsPageTab against
-- a single boolean, while LekMod replaced that with a three-way page mode and
-- its own Draft_On*Tab entry points -- calling base's pair there leaves the
-- visible page where it was, so the LekMod entry points win when present.
-- The options flip also triggers UpdateGameOptionsDisplay which populates the
-- manager instances; our tab onActivate then rebuilds items so the Options
-- list reflects the fresh allocation. Before first Options flip the manager
-- tables are empty, so rebuild must be lazy.
--
-- Slot instance access: StagingRoom.lua's m_SlotInstances is a local table.
-- Our StagingRoom.lua override appends one line that stashes the table ref
-- on civvaccess_shared, so writes by CreateSlots / RefreshPlayerList reach
-- us without us reimplementing either function.
--
-- Remote-delta announcements: on every PreGameDirty and every
-- MultiplayerGamePlayerUpdated we snapshot each major civ slot's (nickname,
-- civ, team, handicap, slot status, ready, connected) and speak the deltas
-- against the previous snapshot. A connection coming up (false to true on a
-- taken / observer seat) is announced as a "joined" line and rides the
-- connected flag rather than slot status, because a player can arrive into an
-- already-reserved seat with no status change. Skip the local player on civ /
-- team / handicap changes (they just heard themselves do it), but DO announce
-- a host-forced un-ready (you have to be told the host cleared your ready).
-- Chat messages come through Events.GameMessageChat directly; the inline
-- announce is suppressed only while the F2 chat panel is the active handler
-- (so the user's focus there isn't stepped on). That event is upstream of a
-- body's own protocol filtering, so LekModChat classifies each message first
-- and the machinery LekMod carries over chat never reaches speech.
--
-- Countdown: base's StartCountdown / StopCountdown are wrapped so the access
-- layer can announce "launching in ten" at start, a per-second count for the
-- last five seconds, and "countdown cancelled" on early stop. The threshold
-- and format match g_fCountdownTimer's base-game constants.
--
-- F2 chat panel: separate pushed BaseMenu with Messages (history) and
-- Compose (ChatEntry Textfield) tabs. History buffer lives on
-- civvaccess_shared so late-opened panels show messages received while
-- closed. Inline chat speech backs off when the panel is the active
-- handler so the user's context isn't stepped on.
--
-- Hot-join panel: when the local player hot-joins a game in progress, base
-- shows a Cancel-only popup over an unactionable staging room; we mirror it
-- with a pushed input-capturing handler that announces "joining game in
-- progress" and keeps Cancel reachable, torn down on join completion or hide.

include("CivVAccess_FrontendCommon")
include("CivVAccess_CivDetails")
include("CivVAccess_MPGameSetupShared")
include("CivVAccess_LekModChat")
include("CivVAccess_LekModDraft")

local priorShowHide = ShowHideHandler
-- Base StagingRoom InputHandler grabs focus to Controls.ChatEntry on every
-- Tab / Enter KEY_UP (to make chat input the default typing target). That
-- steals keyboard focus from our menu the instant the user activates
-- anything, so arrow keys after the first Enter press go to the edit box
-- instead of our navigation. Filter those specific messages before forwarding
-- so the engine never sees them. Leave edit-mode handling to BaseMenuInstall
-- (it already claims Enter KEY_UP while a textfield is being edited).
local basePriorInput = InputHandler
local function priorInput(msg, wp, lp)
    if msg == 257 and (wp == Keys.VK_TAB or wp == Keys.VK_RETURN) then
        return true
    end
    if basePriorInput then
        return basePriorInput(msg, wp, lp)
    end
    return false
end

local MAX_SLOTS = GameDefines.MAX_MAJOR_CIVS

-- Helpers --------------------------------------------------------------

-- Pulldown valueFn helper: read the sibling Label control whose GetText
-- holds the selected value for team / slot-type / handicap / civ pulldowns.
-- Returns nil for empty / error so Pulldown.announce drops the value part
-- rather than speaking "Team, " with a trailing comma.
local function labelText(labelControl)
    if labelControl == nil then
        return nil
    end
    local ok, t = pcall(function()
        return labelControl:GetText()
    end)
    if not ok or t == nil or t == "" then
        return nil
    end
    return tostring(t)
end

-- Rich civ labels for the civ pulldown's sub-menu entries, identifying each
-- entry by its civilization ID (SetVoids places civID at Void2; Random uses
-- civID == -1).
local function civRichLabelForID(civID)
    if civID == nil or civID == -1 then
        return Text.key("TXT_KEY_RANDOM_LEADER") .. ", " .. Text.key("TXT_KEY_RANDOM_CIV")
    end
    return CivDetails.richLabelForID(civID)
end

-- entryAnnounceFn contract: (inst, index) -> string. inst.Button carries
-- the civID as Void2 (set by PopulateCivPulldown in base), so the rich
-- label is keyed by that, not by pulldown position. Position differs
-- between AdvancedSetup and StagingRoom sort orders (Leader-only vs
-- Leader+Civ), so keying by civID keeps us aligned with the actual
-- selected civ regardless of sort.
local function civEntryAnnounce(inst)
    return civRichLabelForID(inst.Button:GetVoid2())
end

-- Ctrl+I on a civ entry opens its Civilopedia article, by the same
-- Void2 civID. Random has none.
local function civEntryPediaName(inst)
    return CivDetails.pediaNameForID(inst.Button:GetVoid2())
end

-- Which civ entry is the committed one, by the same Void2 civID. The text
-- match the framework falls back on finds nothing here: the selected civ is
-- shown in a sibling CivLabel, not on the pulldown's own button, and LekMod's
-- entries carry their name on a CivName label with the Button text blank.
-- Without this the sub-menu opens on Random every time.
local function civEntrySelectedFor(playerIDFn)
    return function(inst)
        local civID = inst.Button:GetVoid2()
        local current = PreGame.GetCivilization(playerIDFn())
        if current == nil or current < 0 then
            return civID == nil or civID == -1
        end
        return civID == current
    end
end

-- Mirrors Community Patch's unmet-civ concealment in UpdatePlayer: with
-- the KEEP_UNMET_PLAYERS_UNKNOWN game option, civs outside the local
-- player's team are hidden -- in a loaded game until actually met
-- (HasMetCivInGame is a CP vendor global), in a fresh setup whenever a
-- human explicitly picked one. Speaking the name would leak what the
-- screen deliberately hides. Uses the same truthiness on the game option
-- as CP's own check so concealment always matches the visible UI.
local function civConcealed(playerID)
    if HasMetCivInGame == nil then -- CP-only mechanic
        return false
    end
    if not PreGame.GetGameOption("GAMEOPTION_KEEP_UNMET_PLAYERS_UNKNOWN") then
        return false
    end
    local localID = Matchmaking.GetLocalID()
    if playerID == localID or PreGame.GetTeam(playerID) == PreGame.GetTeam(localID) then
        return false
    end
    if PreGame.GetLoadFileName() ~= "" then
        return not HasMetCivInGame(playerID)
    end
    return PreGame.GetSlotStatus(playerID) == SlotStatus.SS_TAKEN
end

local function civText(playerID)
    local civType = PreGame.GetCivilization(playerID)
    if civType == nil or civType < 0 then
        return nil
    end
    if civConcealed(playerID) then
        return Text.format("TXT_KEY_UNMET_PLAYER", "", "")
    end
    local row = GameInfo.Civilizations[civType]
    if row == nil then
        return nil
    end
    return Text.key(row.ShortDescription)
end

local function teamText(playerID)
    local team = PreGame.GetTeam(playerID)
    if team == nil or team < 0 then
        return nil
    end
    return Text.format("TXT_KEY_MULTIPLAYER_DEFAULT_TEAM_NAME", team + 1)
end

local function handicapText(playerID)
    local h = PreGame.GetHandicap(playerID)
    if h == nil or h < 0 then
        return nil
    end
    local row = GameInfo.HandicapInfos[h]
    if row == nil then
        return nil
    end
    return Text.key(row.Description)
end

local function nickName(playerID)
    local n = PreGame.GetNickName(playerID)
    if n == nil or n == "" then
        return nil
    end
    return n
end

local SLOT_STATUS_KEY = {
    [SlotStatus.SS_OPEN] = "TXT_KEY_SLOTTYPE_OPEN",
    [SlotStatus.SS_COMPUTER] = "TXT_KEY_SLOTTYPE_AI",
    [SlotStatus.SS_CLOSED] = "TXT_KEY_SLOTTYPE_CLOSED",
    [SlotStatus.SS_OBSERVER] = "TXT_KEY_SLOTTYPE_OBSERVER",
    [SlotStatus.SS_TAKEN] = "TXT_KEY_PLAYER_TYPE_HUMAN",
}

local function slotStatusText(status)
    local key = SLOT_STATUS_KEY[status]
    if key == nil then
        return nil
    end
    return Text.key(key)
end

-- Connection state for a human / observer slot, mirroring base's
-- ConnectionStatus icon (hot-joining / connected / not connected). Returns
-- nil for the normal connected case so a healthy lobby stays quiet; only the
-- exceptional states (joining, or an unfilled seat the game is waiting on)
-- speak. This is the signal a host needs after reloading a save: which
-- reserved seats are filled by a joined player and which are still empty.
local function connectionText(playerID)
    if Network.IsPlayerHotJoining(playerID) then
        return Text.key("TXT_KEY_CIVVACCESS_STAGING_CONN_JOINING")
    end
    if not Network.IsPlayerConnected(playerID) then
        return Text.key("TXT_KEY_CIVVACCESS_STAGING_CONN_NOTCONNECTED")
    end
    return nil
end

-- Compose a one-line summary of a slot's current state. Used as the Group
-- label; the individual pulldowns live inside as drill-in children. Empty
-- and closed slots get a short form because there is nothing else to say.
local function slotSummary(playerID)
    local status = PreGame.GetSlotStatus(playerID)
    if status == SlotStatus.SS_CLOSED then
        return slotStatusText(status) or ""
    end
    if status == SlotStatus.SS_OPEN then
        -- A reserved open slot reads as "Human Required" -- a seat the game
        -- is waiting for a human to claim (host-loaded saves, locked slots),
        -- not a plain empty slot. GetSlotTypeString (base global) resolves
        -- the reserved-vs-open distinction the same way the visible UI does.
        if type(GetSlotTypeString) == "function" then
            return Text.key(GetSlotTypeString(playerID))
        end
        return slotStatusText(status) or ""
    end

    local parts = {}
    local name = nickName(playerID)
    if name ~= nil then
        parts[#parts + 1] = name
    else
        local fallback = slotStatusText(status)
        if fallback ~= nil then
            parts[#parts + 1] = fallback
        end
    end
    local civ = civText(playerID)
    if civ then
        parts[#parts + 1] = civ
    end
    local tm = teamText(playerID)
    if tm then
        parts[#parts + 1] = tm
    end
    if PreGame.IsReady(playerID) then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_STAGING_READY")
    end
    if playerID == Matchmaking.GetHostID() then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_STAGING_HOST")
    end
    -- Connection state only for slots a human occupies or is meant to
    -- (taken / observer). AI and host-empty seats have no meaningful
    -- connection state.
    if status == SlotStatus.SS_TAKEN or status == SlotStatus.SS_OBSERVER then
        local conn = connectionText(playerID)
        if conn then
            parts[#parts + 1] = conn
        end
    end
    -- LekMod's civ draft, once a lobby is actually running one: whether this
    -- player has readied their bans is what the ban phase is spent waiting on,
    -- and it is the state the seat summary is polled for.
    local draftStatus = LekModDraft.slotStatus(playerID)
    if draftStatus then
        parts[#parts + 1] = draftStatus
    end
    -- Safety net: the user reported a blank leading line. If every branch
    -- above declined to add a part (unmapped status, nil nickname, random
    -- civ, no team, not ready, not host), the Group would announce as the
    -- empty string. Log once and fall back to a generic identifier so the
    -- seat is at least reachable.
    if #parts == 0 then
        Log.warn(
            "StagingRoomAccess: empty slotSummary for playerID="
                .. tostring(playerID)
                .. " status="
                .. tostring(status)
                .. " civ="
                .. tostring(PreGame.GetCivilization(playerID))
                .. " team="
                .. tostring(PreGame.GetTeam(playerID))
                .. " nick='"
                .. tostring(PreGame.GetNickName(playerID))
                .. "'"
        )
        return Text.key("TXT_KEY_PLAYER_TYPE_HUMAN")
    end
    return table.concat(parts, ", ")
end

-- Kick confirmation ---------------------------------------------------
--
-- The stock kick flow runs OnKickPlayer, which pushes the engine's
-- ConfirmKick modal (Assets/DLC/Shared/UI/InGame/Popups/ConfirmKick). That
-- modal speaks nothing, and on either accept or cancel it calls
-- ContextPtr:CallParentShowHideHandler(true), which the access layer cannot
-- voice and which would strand the still-visible staging room. Instead we
-- drive the kick through a pushed, input-capturing confirm the user hears and
-- operates with normal menu nav; Yes runs the same engine call
-- (Matchmaking.KickPlayer) the modal's Accept would. Esc / No cancel.

local KICK_CONFIRM_HANDLER = "StagingKickConfirm"

local function openKickConfirm(playerID, name)
    local h = BaseMenu.create({
        name = KICK_CONFIRM_HANDLER,
        displayName = Text.format("TXT_KEY_CONFIRM_KICK_PLAYER_DESC", name),
        capturesAllInput = true,
        escapePops = true,
        items = {
            BaseMenuItems.Text({
                textKey = "TXT_KEY_YES_BUTTON",
                -- reactivate=false: the kick fires MultiplayerGamePlayerDisconnected,
                -- whose listener speaks the "<name> kicked" line; re-announcing
                -- the roster here would step on it.
                onActivate = function()
                    HandlerStack.removeByName(KICK_CONFIRM_HANDLER, false)
                    Matchmaking.KickPlayer(playerID)
                end,
            }),
            BaseMenuItems.Text({
                textKey = "TXT_KEY_NO_BUTTON",
                onActivate = function()
                    HandlerStack.removeByName(KICK_CONFIRM_HANDLER, true)
                end,
            }),
        },
    })
    HandlerStack.push(h)
end

-- Leave-game confirmation ---------------------------------------------
--
-- Base maps Escape straight to HandleExitRequest (leave the multiplayer
-- game) with no confirm. Users habituated to Escape backing out of a sub-
-- menu elsewhere in the mod hit it by reflex and drop the whole game. The
-- onEscape install hook routes Escape through this pushed confirm instead;
-- Yes runs the same HandleExitRequest the Back button does, Esc / No cancel.
-- The Back button itself stays direct -- reaching it is a deliberate choice.

local LEAVE_CONFIRM_HANDLER = "StagingLeaveConfirm"

local function closeLeaveConfirm(reactivate)
    return HandlerStack.drainAndRemove(LEAVE_CONFIRM_HANDLER, reactivate)
end

local function leaveConfirmPresent()
    for i = HandlerStack.count(), 1, -1 do
        local h = HandlerStack.at(i)
        if h and h.name == LEAVE_CONFIRM_HANDLER then
            return true
        end
    end
    return false
end

local function openLeaveConfirm()
    if leaveConfirmPresent() then
        return
    end
    local h = BaseMenu.create({
        name = LEAVE_CONFIRM_HANDLER,
        displayName = Text.key("TXT_KEY_CIVVACCESS_STAGING_LEAVE_CONFIRM"),
        capturesAllInput = true,
        escapePops = true,
        items = {
            BaseMenuItems.Text({
                textKey = "TXT_KEY_YES_BUTTON",
                onActivate = function()
                    -- reactivate=false: the staging room is about to hide, so
                    -- re-announcing it would step on the transition out.
                    HandlerStack.removeByName(LEAVE_CONFIRM_HANDLER, false)
                    if type(HandleExitRequest) == "function" then
                        HandleExitRequest()
                    end
                end,
            }),
            BaseMenuItems.Text({
                textKey = "TXT_KEY_NO_BUTTON",
                onActivate = function()
                    HandlerStack.removeByName(LEAVE_CONFIRM_HANDLER, true)
                end,
            }),
        },
    })
    HandlerStack.push(h)
end

-- Escape hook for the staging-room install. Mirrors base's launch guard
-- (Escape is inert while a launch is in flight), otherwise shows the confirm
-- and consumes the key so it never reaches base's leave-the-game handler.
local function onStagingEscape()
    if Matchmaking.IsLaunchingGame() then
        return true
    end
    openLeaveConfirm()
    return true
end

-- Group children ------------------------------------------------------

-- Per-slot drill-in children. For each editable field we include both the
-- Pulldown (when the row is editable) and the host's CheckBox / Button
-- controls. isNavigable skips widgets whose control is hidden, which is how
-- the engine signals "this field is read-only in this state" -- no mode
-- special-casing needed here.
--
-- slotIndex is the 1-based m_SlotInstances key -- what base's OnKickPlayer /
-- OnSwapPlayer / OnEditPlayer expect as selectionIndex. They resolve it to
-- a playerID via GetPlayerIDBySelectionIndex; passing the playerID directly
-- would hit the 0 == local-player branch and misfire on the caller.
local function slotChildren(slotIndex, instance)
    local items = {
        BaseMenuItems.Pulldown({
            control = instance.CivPulldown,
            textKey = "TXT_KEY_CIVVACCESS_CIVILIZATION",
            valueFn = function()
                return labelText(instance.CivLabel)
            end,
            entryAnnounceFn = civEntryAnnounce,
            entryPediaNameFn = civEntryPediaName,
            entrySelectedFn = civEntrySelectedFor(function()
                return instance.playerID
            end),
        }),
        BaseMenuItems.Pulldown({
            control = instance.TeamPulldown,
            textKey = "TXT_KEY_CIVVACCESS_TEAM",
            valueFn = function()
                return labelText(instance.TeamLabel)
            end,
        }),
        BaseMenuItems.Pulldown({
            control = instance.SlotTypePulldown,
            textKey = "TXT_KEY_CIVVACCESS_SLOT_TYPE",
            valueFn = function()
                return labelText(instance.SlotTypeLabel)
            end,
        }),
        BaseMenuItems.Pulldown({
            control = instance.HandicapPulldown,
            textKey = "TXT_KEY_AD_SETUP_HANDICAP",
            valueFn = function()
                return labelText(instance.HandicapLabel)
            end,
        }),
        BaseMenuItems.Checkbox({ control = instance.LockCheck, textKey = "TXT_KEY_MP_LOCK_SLOT" }),
        BaseMenuItems.Checkbox({ control = instance.EnableCheck, textKey = "TXT_KEY_MP_DISABLE_SLOT" }),
        BaseMenuItems.Button({
            control = instance.KickButton,
            labelText = Text.key("TXT_KEY_MP_KICK_PLAYER"),
            activate = function()
                openKickConfirm(instance.playerID, nickName(instance.playerID) or Text.key("TXT_KEY_PLAYER_TYPE_HUMAN"))
            end,
        }),
        -- The base seat swap. The label carries which way a pending wish
        -- points, since the screen shows that only as a glow. A press against
        -- a human seat is a request the other player has to answer, so it is
        -- spoken as one; against an empty or AI seat the engine moves you at
        -- once, and the move is spoken when the roster refresh reports it.
        BaseMenuItems.Button({
            control = instance.SwapButton,
            labelFn = function()
                local me = Matchmaking.GetLocalID()
                local pid = instance.playerID
                if desiredSlotOf(pid) == me then
                    return Text.format("TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAP_ACCEPT", nickName(pid) or slotSummary(pid))
                end
                if desiredSlotOf(me) == pid then
                    return Text.format(
                        "TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAP_PENDING",
                        nickName(pid) or slotSummary(pid)
                    )
                end
                return Text.key("TXT_KEY_MP_SWAP_BUTTON_TT")
            end,
            activate = function()
                if type(OnSwapPlayer) ~= "function" then
                    return
                end
                local pid = instance.playerID
                local me = Matchmaking.GetLocalID()
                local mutual = PreGame.GetSlotStatus(pid) == SlotStatus.SS_TAKEN and desiredSlotOf(pid) ~= me
                OnSwapPlayer(slotIndex)
                if mutual then
                    SpeechPipeline.speak(
                        Text.format("TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAP_REQUESTED", nickName(pid) or slotSummary(pid))
                    )
                end
            end,
        }),
        BaseMenuItems.Button({
            control = instance.EditButton,
            textKey = "TXT_KEY_EDIT_BUTTON",
            activate = function()
                if type(OnEditPlayer) == "function" then
                    OnEditPlayer(slotIndex)
                end
            end,
        }),
    }
    -- LekMod's civ draft keeps a parallel column of ban boxes and dealt-hand
    -- icons beside the roster; folded in here so one seat answers everything
    -- about that player. Empty off LekMod.
    for _, item in ipairs(LekModDraft.slotChildren(instance.playerID)) do
        items[#items + 1] = item
    end
    return items
end

-- Local-seat drill-in children. Same shape, but widgets live on the Host
-- grid as fixed Controls.X, and the kick / swap / lock / enable quartet
-- doesn't apply to yourself (LocalEditButton is hotseat-only).
local function localSeatChildren()
    return {
        BaseMenuItems.Pulldown({
            controlName = "CivPulldown",
            textKey = "TXT_KEY_CIVVACCESS_CIVILIZATION",
            valueFn = function()
                return labelText(Controls.CivLabel)
            end,
            entryAnnounceFn = civEntryAnnounce,
            entryPediaNameFn = civEntryPediaName,
            entrySelectedFn = civEntrySelectedFor(Matchmaking.GetLocalID),
        }),
        BaseMenuItems.Pulldown({
            controlName = "TeamPulldown",
            textKey = "TXT_KEY_CIVVACCESS_TEAM",
            valueFn = function()
                return labelText(Controls.TeamLabel)
            end,
        }),
        BaseMenuItems.Pulldown({
            controlName = "SlotTypePulldown",
            textKey = "TXT_KEY_CIVVACCESS_SLOT_TYPE",
            valueFn = function()
                return labelText(Controls.SlotTypeLabel)
            end,
        }),
        BaseMenuItems.Pulldown({
            controlName = "HandicapPulldown",
            textKey = "TXT_KEY_AD_SETUP_HANDICAP",
            valueFn = function()
                return labelText(Controls.HandicapLabel)
            end,
        }),
        BaseMenuItems.Button({
            controlName = "LocalEditButton",
            textKey = "TXT_KEY_EDIT_BUTTON",
            activate = function()
                if type(OnEditHost) == "function" then
                    OnEditHost()
                end
            end,
        }),
    }
end

local mapTypeEntryAnnounce = MPGameSetupShared.mapTypeEntryAnnounce
local victoryChildren = MPGameSetupShared.victoryChildren
local gameOptionsChildren = MPGameSetupShared.gameOptionsChildren
local dlcChildren = MPGameSetupShared.dlcChildren

-- Top-level items -----------------------------------------------------

local function playersItems()
    local slots = civvaccess_shared._stagingSlotInstances or {}
    local items = {}

    items[#items + 1] = BaseMenuItems.Checkbox({
        controlName = "LocalReadyCheck",
        textKey = "TXT_KEY_MP_READY_CHECK",
        -- When readying is blocked (a player is using a DLC you don't have),
        -- toggling does nothing and base only signals it through this tooltip.
        -- Surface it so the user hears why ready won't take, rather than
        -- toggling into silence. nil when readying is available, so a normal
        -- ready checkbox stays terse.
        tooltipFn = function()
            if PreGame.CanReadyLocalPlayer() then
                return nil
            end
            return Text.key("TXT_KEY_MP_READY_CHECK_UNAVAILABLE_DATA_HELP")
        end,
        -- Drive base's ready handler explicitly. When the user un-readies
        -- themselves, flag it so the PreGameDirty delta doesn't double-speak
        -- the "no longer ready" line the checkbox itself already announced;
        -- a host-forced un-ready leaves the flag clear and is announced.
        activateCallback = function(checked)
            if not checked then
                civvaccess_shared._stagingLocalReadySelfToggle = true
            end
            if type(OnReadyCheck) == "function" then
                OnReadyCheck(checked)
            end
        end,
    })

    -- Your own draft bans and hand, above the roster: the ban you are about to
    -- make and the civ you are about to pick are what a draft lobby is spent
    -- doing, and LekMod pins its own ban box above the player list for the
    -- same reason. Empty off LekMod.
    for _, item in ipairs(LekModDraft.localItems()) do
        items[#items + 1] = item
    end

    local localID = Matchmaking.GetLocalID()
    items[#items + 1] = BaseMenuItems.Group({
        visibilityControlName = "Host",
        labelFn = function()
            return slotSummary(localID)
        end,
        itemsFn = localSeatChildren,
        cached = false,
        -- After readying up, base hides every editable widget on the seat;
        -- keep the row reachable so the player can still review their civ /
        -- team / ready state from the group label.
        keepWhenShown = true,
    })

    for i = 1, MAX_SLOTS do
        local slotIndex = i
        local instance = slots[slotIndex]
        if instance ~= nil then
            items[#items + 1] = BaseMenuItems.Group({
                visibilityControl = instance.Root,
                labelFn = function()
                    return slotSummary(instance.playerID)
                end,
                itemsFn = function()
                    return slotChildren(slotIndex, instance)
                end,
                cached = false,
                -- A populated slot's editable children all hide once the
                -- local player readies (or for any non-host viewer). The
                -- slot must stay navigable so the player can poll who is in
                -- it and whether they are ready -- the summary label carries
                -- that. Without this the whole roster vanishes after ready.
                keepWhenShown = true,
            })
        end
    end

    items[#items + 1] = BaseMenuItems.Button({
        controlName = "LaunchButton",
        textKey = "TXT_KEY_MULTIPLAYER_LAUNCH_GAME",
        -- When the host loads a save, base disables Launch until everyone has
        -- reconnected. The framework already announces "disabled" and blocks
        -- the press; this gives the reason ("a player is joining"). nil once
        -- everyone is connected.
        tooltipFn = function()
            if Network.IsEveryoneConnected() then
                return nil
            end
            return Text.key("TXT_KEY_LAUNCH_GAME_BLOCKED_PLAYER_JOINING")
        end,
        activate = function()
            if type(LaunchGame) == "function" then
                LaunchGame()
            end
        end,
    })
    -- Host-only; the control is hidden for non-hosts (so non-navigable) and
    -- disabled while a launch countdown is running (framework announces it).
    -- Activating queues the SaveMenu, which has its own access wrapper.
    items[#items + 1] = BaseMenuItems.Button({
        controlName = "SaveButton",
        textKey = "TXT_KEY_ACTION_SAVE_NORMAL",
        activate = function()
            if type(OnSaveButton) == "function" then
                OnSaveButton()
            end
        end,
    })
    -- Community Patch adds a host-only button that turns every open, unjoined
    -- slot into an AI player, up to the map's player limit. The body hides it
    -- for non-hosts, once the host readies, and on a loaded game, and disables
    -- it when no slot qualifies, so our item inherits all of that. Each slot it
    -- fills is spoken by the slot-status delta announcer. The control exists
    -- only on that body.
    if Controls.FillAIButton ~= nil then
        items[#items + 1] = BaseMenuItems.Button({
            controlName = "FillAIButton",
            textKey = "TXT_KEY_MP_FILL_AI_BUTTON",
            tooltipKey = "TXT_KEY_MP_FILL_AI_BUTTON_TT",
            activate = function()
                if type(OnFillAIButton) == "function" then
                    OnFillAIButton()
                end
            end,
        })
    end
    -- LekMod adds a Civilopedia button to the lobby (its draft is where a
    -- player weighs civs they may never have played). It queues the same
    -- front-end pedia the Other menu opens, over the lobby, and LekMod's
    -- own handler marks the return so the lobby does not rebuild itself.
    -- The control does not exist off LekMod, so the item is built only when
    -- it does rather than logging a missing control on every vanilla lobby.
    if Controls.CivilopediaButton ~= nil then
        items[#items + 1] = BaseMenuItems.Button({
            controlName = "CivilopediaButton",
            textKey = "TXT_KEY_CIVILOPEDIA",
            tooltipKey = "TXT_KEY_CIVILOPEDIA_TOOLTIP",
            activate = function()
                if type(OnCivilopediaButton) == "function" then
                    -- Same round trip as Ctrl+I: arm the transit flag so the
                    -- hide keeps our place and the return lands back here.
                    civvaccess_shared.pediaTransitArmed = true
                    OnCivilopediaButton()
                end
            end,
        })
    end
    -- Dedicated-server / observer mode only (IsInGameScreen): base swaps Back
    -- for Exit and adds the Strategic View toggle, gating both via control
    -- visibility. Our items inherit that gating, so they are non-navigable in
    -- a normal lobby and appear only in that mode.
    items[#items + 1] = BaseMenuItems.Button({
        controlName = "StrategicViewButton",
        textKey = "TXT_KEY_POP_STRATEGIC_VIEW_TT",
        activate = function()
            if type(OnStrategicView) == "function" then
                OnStrategicView()
            end
        end,
    })
    items[#items + 1] = BaseMenuItems.Button({
        controlName = "ExitButton",
        textKey = "TXT_KEY_EXIT_BUTTON",
        activate = function()
            if type(OnExitGame) == "function" then
                OnExitGame()
            end
        end,
    })
    items[#items + 1] = BaseMenuItems.Button({
        controlName = "BackButton",
        textKey = "TXT_KEY_BACK_BUTTON",
        activate = function()
            if type(HandleExitRequest) == "function" then
                HandleExitRequest()
            end
        end,
    })

    return items
end

-- Count the players that occupy an assigned major-civ slot, matching base's
-- UpdateOptions tally. Drives the unsupported-player-count warning.
local function assignedPlayerCount()
    local n = 0
    for i = 0, MAX_SLOTS - 1 do
        local st = PreGame.GetSlotStatus(i)
        if
            (st == SlotStatus.SS_COMPUTER or st == SlotStatus.SS_TAKEN)
            and PreGame.GetSlotClaim(i) == SlotClaim.SLOTCLAIM_ASSIGNED
        then
            n = n + 1
        end
    end
    return n
end

local function optionsItems()
    -- Config warnings base shows in its read-only options summary but that
    -- have no editable control of their own: a private game, and the
    -- unsupported >8-player setup. Prepended below so the host hears them
    -- first on entering the options.
    local warnings = {}
    if PreGame.IsPrivateGame() then
        warnings[#warnings + 1] = BaseMenuItems.Text({ textKey = "TXT_KEY_MULTIPLAYER_PRIVATE_GAME" })
    end
    if assignedPlayerCount() > 8 then
        warnings[#warnings + 1] = BaseMenuItems.Text({ textKey = "TXT_KEY_MULTIPLAYER_UNSUPPORTED_NUMBER_OF_PLAYERS" })
    end
    local items = {
        BaseMenuItems.Pulldown({
            controlName = "MapTypePullDown",
            textKey = "TXT_KEY_AD_SETUP_MAP_TYPE",
            entryAnnounceFn = mapTypeEntryAnnounce,
        }),
        BaseMenuItems.Pulldown({ controlName = "MapSizePullDown", textKey = "TXT_KEY_AD_SETUP_MAP_SIZE" }),
        BaseMenuItems.Pulldown({
            controlName = "GameSpeedPullDown",
            textKey = "TXT_KEY_AD_SETUP_GAME_SPEED",
        }),
        BaseMenuItems.Pulldown({ controlName = "EraPull", textKey = "TXT_KEY_AD_SETUP_GAME_ERA" }),
        -- TurnModeRoot hides the wrapper container in hotseat; the Pulldown
        -- item checks the wrapper via visibilityControlName so isNavigable
        -- skips it when appropriate.
        BaseMenuItems.Pulldown({
            controlName = "TurnModePull",
            textKey = "TXT_KEY_AD_SETUP_GAME_TURN_MODE",
            visibilityControlName = "TurnModeRoot",
        }),
        BaseMenuItems.Slider({
            controlName = "MinorCivsSlider",
            labelControlName = "MinorCivsLabel",
            textKey = "TXT_KEY_AD_SETUP_CITY_STATES",
        }),
        BaseMenuItems.Checkbox({
            controlName = "MaxTurnsCheck",
            textKey = "TXT_KEY_AD_SETUP_MAX_TURNS",
            tooltipKey = "TXT_KEY_AD_SETUP_MAX_TURNS_TT",
            activateCallback = function()
                OnMaxTurnsChecked()
            end,
        }),
        BaseMenuItems.Textfield({
            controlName = "MaxTurnsEdit",
            visibilityControlName = "MaxTurnsEditbox",
            textKey = "TXT_KEY_CIVVACCESS_FIELD_MAX_TURNS",
            priorCallback = OnMaxTurnsEditBoxChange,
        }),
        BaseMenuItems.Checkbox({
            controlName = "TurnTimerCheck",
            textKey = "TXT_KEY_GAME_OPTION_END_TURN_TIMER_ENABLED",
            tooltipKey = "TXT_KEY_GAME_OPTION_END_TURN_TIMER_ENABLED_HELP",
            activateCallback = function()
                OnTurnTimerChecked()
            end,
        }),
        BaseMenuItems.Textfield({
            controlName = "TurnTimerEdit",
            visibilityControlName = "TurnTimerEditbox",
            textKey = "TXT_KEY_CIVVACCESS_FIELD_TURN_TIMER",
            unitsFn = MPGameSetupShared.turnTimerUnits,
            priorCallback = OnTurnTimerEditBoxChange,
        }),
        -- ModMultiplayerSelectScreen-only; LoadScenarioBox gates visibility.
        BaseMenuItems.Checkbox({
            controlName = "ScenarioCheck",
            visibilityControlName = "LoadScenarioBox",
            textKey = "TXT_KEY_LOAD_SCENARIO",
            activateCallback = function()
                OnSenarioCheck()
            end,
        }),
    }
    items[#items + 1] = BaseMenuItems.Group({
        textKey = "TXT_KEY_CIVVACCESS_GROUP_VICTORY_CONDITIONS",
        itemsFn = victoryChildren,
        cached = false,
    })
    items[#items + 1] = BaseMenuItems.Group({
        textKey = "TXT_KEY_CIVVACCESS_GROUP_GAME_OPTIONS",
        itemsFn = gameOptionsChildren,
        cached = false,
    })
    items[#items + 1] = BaseMenuItems.Group({
        textKey = "TXT_KEY_CIVVACCESS_GROUP_DLC_ALLOWED",
        itemsFn = dlcChildren,
        cached = false,
    })
    items[#items + 1] = BaseMenuItems.Button({
        controlName = "BackButton",
        textKey = "TXT_KEY_BACK_BUTTON",
        activate = function()
            if type(HandleExitRequest) == "function" then
                HandleExitRequest()
            end
        end,
    })
    for i = #warnings, 1, -1 do
        table.insert(items, 1, warnings[i])
    end
    return items
end

-- Delta tracking ------------------------------------------------------

-- The seat a player has asked to move into, or nil. This is the whole state
-- of the base game's seat swap: a press on another seat's swap button records
-- a wish against that seat, an empty or AI seat is granted at once, and a
-- human-occupied one completes when both players wish for each other's seat.
-- The screen shows a wish as a glow on the target's swap button.
local function desiredSlotOf(playerID)
    if type(Network.GetPlayerDesiredSlot) ~= "function" then
        return nil
    end
    local ok, slot = pcall(Network.GetPlayerDesiredSlot, playerID)
    if not ok or slot == nil or slot < 0 then
        return nil
    end
    return slot
end

-- Per-playerID snapshot. _snapshot is kept on civvaccess_shared so that a
-- Context re-instantiation during the session doesn't start speaking
-- "Alice: Egypt" for state that was already true.
local function snapshotFor(playerID)
    return {
        status = PreGame.GetSlotStatus(playerID),
        civ = PreGame.GetCivilization(playerID),
        team = PreGame.GetTeam(playerID),
        handicap = PreGame.GetHandicap(playerID),
        ready = PreGame.IsReady(playerID),
        nick = PreGame.GetNickName(playerID),
        connected = Network.IsPlayerConnected(playerID),
        desired = desiredSlotOf(playerID),
    }
end

-- Every seat, plus which seat is ours: a completed seat swap is the one
-- lobby change that moves the local player's ID, and it is announced from
-- that move rather than from the two seats' contents changing.
local function buildSnapshot()
    local snap = {}
    for pid = 0, MAX_SLOTS - 1 do
        snap[pid] = snapshotFor(pid)
    end
    snap._localID = Matchmaking.GetLocalID()
    return snap
end

local function takeSnapshot()
    civvaccess_shared._stagingSnapshot = buildSnapshot()
end

local function displayName(playerID, snap)
    local n = snap.nick
    if n == nil or n == "" then
        if snap.status == SlotStatus.SS_COMPUTER then
            return Text.key("TXT_KEY_SLOTTYPE_AI")
        end
        return Text.key("TXT_KEY_PLAYER_TYPE_HUMAN")
    end
    return n
end

-- A slot a human occupies (taken) or is connected into (observer). Used to
-- gate the join announcement: only these transitions to "connected" are a
-- player arriving in a seat, not an engine bookkeeping flip on an empty slot.
local function isPresenceSlot(status)
    return status == SlotStatus.SS_TAKEN or status == SlotStatus.SS_OBSERVER
end

-- Spoken-friendly delta announcer. Compare new against old, emit one short
-- line per change.
--
-- Join detection rides the connected flag, not slot status: a player can
-- arrive into an already-reserved seat (host-loaded save, hot-join,
-- reconnect) with no status change, which PreGameDirty alone never reports.
-- A join is announced as a single "joined" line and suppresses that player's
-- other deltas this pass so a fresh arrival doesn't also read out its
-- starting civ / team as if the player had just changed them. A leave
-- (connected true to false) is likewise suppressed here -- the dedicated
-- disconnect / kicked line off MultiplayerGamePlayerDisconnected speaks it,
-- and the seat's reverted status would otherwise read as a confusing
-- second utterance.
--
-- The local player is skipped on civ / team / handicap changes (they already
-- heard themselves act), but NOT on an un-ready: the host changing a setting
-- silently clears your ready flag, and you have to be told. A user-initiated
-- un-ready is announced by the checkbox itself, so a one-shot flag suppresses
-- the duplicate.
--
-- A completed seat swap moves the local player's ID. It is spoken as one
-- line naming the seat you now hold, and the two seats that traded contents
-- (yours before and yours after) skip their per-field deltas that pass: read
-- as changes they would describe your own arrival as another player's
-- civ and name changing. A seat-swap request aimed at you is spoken when it
-- lands; one you sent was spoken at the keypress, and one between two other
-- players is theirs.
local function announceDeltas(newSnap, oldSnap)
    if oldSnap == nil then
        return
    end
    local localID = Matchmaking.GetLocalID()
    local selfToggledReady = civvaccess_shared._stagingLocalReadySelfToggle
    local swappedFrom
    if oldSnap._localID ~= nil and oldSnap._localID ~= localID then
        swappedFrom = oldSnap._localID
        SpeechPipeline.speak(
            Text.format("TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAPPED", slotSummary(localID)),
            SpeechPipeline.EVENT
        )
    end
    for pid = 0, MAX_SLOTS - 1 do
        local o = oldSnap[pid]
        local n = newSnap[pid]
        if o ~= nil and n ~= nil and pid ~= swappedFrom and not (swappedFrom ~= nil and pid == localID) then
            local name = displayName(pid, n)
            local joined = pid ~= localID and not o.connected and n.connected and isPresenceSlot(n.status)
            local left = pid ~= localID and o.connected and not n.connected

            if pid ~= localID and n.desired == localID and o.desired ~= localID then
                SpeechPipeline.speak(
                    Text.format("TXT_KEY_CIVVACCESS_STAGING_SEAT_SWAP_WANTED", name),
                    SpeechPipeline.EVENT
                )
            end

            if joined then
                SpeechPipeline.speak(Text.format("TXT_KEY_CIVVACCESS_STAGING_JOINED", name), SpeechPipeline.EVENT)
            elseif not left then -- a leave is spoken by the disconnect / kicked listener
                if o.status ~= n.status then
                    local ns = slotStatusText(n.status) or ""
                    SpeechPipeline.speak(
                        Text.format("TXT_KEY_CIVVACCESS_STAGING_DELTA_STATUS", name, ns),
                        SpeechPipeline.EVENT
                    )
                end

                if pid ~= localID then
                    if o.civ ~= n.civ then
                        local ct = civText(pid)
                        if ct ~= nil then
                            SpeechPipeline.speak(
                                Text.format("TXT_KEY_CIVVACCESS_STAGING_DELTA_CIV", name, ct),
                                SpeechPipeline.EVENT
                            )
                        end
                    end
                    if o.team ~= n.team then
                        local tt = teamText(pid)
                        if tt ~= nil then
                            SpeechPipeline.speak(
                                Text.format("TXT_KEY_CIVVACCESS_STAGING_DELTA_TEAM", name, tt),
                                SpeechPipeline.EVENT
                            )
                        end
                    end
                    if o.ready ~= n.ready then
                        local key = n.ready and "TXT_KEY_CIVVACCESS_STAGING_DELTA_READY"
                            or "TXT_KEY_CIVVACCESS_STAGING_DELTA_UNREADY"
                        SpeechPipeline.speak(Text.format(key, name), SpeechPipeline.EVENT)
                    end
                    if o.handicap ~= n.handicap and n.status == SlotStatus.SS_TAKEN then
                        local hc = handicapText(pid)
                        if hc ~= nil then
                            SpeechPipeline.speak(
                                Text.format("TXT_KEY_CIVVACCESS_STAGING_DELTA_HANDICAP", name, hc),
                                SpeechPipeline.EVENT
                            )
                        end
                    end
                elseif o.ready and not n.ready and not selfToggledReady then
                    SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_STAGING_UNREADY_SELF"), SpeechPipeline.EVENT)
                end
            end
        end
    end
    civvaccess_shared._stagingLocalReadySelfToggle = nil
end

-- Countdown announcements ---------------------------------------------
--
-- Base StartCountdown sets g_fCountdownTimer=10 and ContextPtr:SetUpdate(OnUpdate),
-- base OnUpdate ticks and calls StopCountdown at zero, base StopCountdown sets
-- timer=-1 and ClearUpdate. We wrap all three globals so the SetUpdate call
-- inside StartCountdown picks up our wrapped OnUpdate (SetUpdate reads the
-- OnUpdate global by name at call time).
--
-- LekMod names the per-frame update OnStagingUpdate and arms it through
-- EnsureStagingUpdate(), which StopCountdown calls instead of ClearUpdate
-- because the draft ban column and the version check need a tick every frame.
-- SetUpdate is replace-semantics, so on that body TickPump cannot own the
-- Context's update as well -- whichever armed last would silently unhook the
-- other. There we wrap OnStagingUpdate and pump TickPump from inside it, and
-- leave arming to EnsureStagingUpdate.
--
-- Floor-based per-second speech: at each tick we floor g_fCountdownTimer and
-- speak once per new integer in [1..5]. `countdownExpired` distinguishes a
-- natural tick-to-zero stop (no cancel announce) from a mid-countdown
-- cancellation (speak "countdown cancelled"). Set pre-baseOnUpdate so the
-- flag is already true when baseOnUpdate's expiring branch calls StopCountdown.

local _lastSpokenCountdownInt
local _countdownExpired = false

-- File-scope guard, not a civvaccess_shared flag: the Context re-initialises
-- when the allowed-DLC set changes between lobbies, and the fresh chunk
-- defines new StartCountdown / StopCountdown / OnStagingUpdate globals. A
-- shared flag would survive that and leave them unwrapped: no countdown
-- speech, and on LekMod no TickPump pumping either, since that rides the
-- wrapped update. This local resets with the chunk, so each Context wraps
-- its own globals exactly once.
local countdownWrapped = false

local function wrapCountdown()
    if countdownWrapped then
        return
    end
    countdownWrapped = true

    local baseStartCountdown = StartCountdown
    local baseStopCountdown = StopCountdown
    local stagingUpdate = type(EnsureStagingUpdate) == "function" and type(OnStagingUpdate) == "function"
    local baseOnUpdate = stagingUpdate and OnStagingUpdate or OnUpdate

    if
        type(baseStartCountdown) ~= "function"
        or type(baseStopCountdown) ~= "function"
        or type(baseOnUpdate) ~= "function"
    then
        Log.warn("StagingRoomAccess: countdown globals missing; skipping wrap")
        countdownWrapped = false
        return
    end

    StartCountdown = function(...)
        _lastSpokenCountdownInt = nil
        _countdownExpired = false
        baseStartCountdown(...)
        SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_STAGING_COUNTDOWN_START"))
    end

    StopCountdown = function(...)
        local wasActive = (g_fCountdownTimer or -1) > 0
        baseStopCountdown(...)
        if not stagingUpdate then
            -- Base StopCountdown calls ContextPtr:ClearUpdate(), which removes our
            -- TickPump wiring. Re-arm so deferred callbacks fire after a countdown.
            TickPump.install(ContextPtr)
        end
        if wasActive and not _countdownExpired then
            SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_STAGING_COUNTDOWN_CANCEL"))
        end
        _lastSpokenCountdownInt = nil
        _countdownExpired = false
    end

    local wrappedUpdate = function(fDTime)
        local before = g_fCountdownTimer or -1
        if before > 0 and (before - fDTime) <= 0 then
            _countdownExpired = true
        end
        baseOnUpdate(fDTime)
        local after = g_fCountdownTimer or -1
        if after > 0 then
            local cur = math.floor(after)
            if cur >= 1 and cur <= 5 and cur ~= _lastSpokenCountdownInt then
                SpeechPipeline.speak(Text.format("TXT_KEY_CIVVACCESS_STAGING_COUNTDOWN_TICK", cur))
                _lastSpokenCountdownInt = cur
            end
        end
        if stagingUpdate then
            TickPump.tick()
        end
    end

    if stagingUpdate then
        OnStagingUpdate = wrappedUpdate
        -- The body's own show pass already armed SetUpdate with the pre-wrap
        -- value, so re-arm through its entry point to pick up the wrapper.
        EnsureStagingUpdate()
    else
        OnUpdate = wrappedUpdate
    end
end

-- Chat panel ---------------------------------------------------------
--
-- Pushed (not installed) BaseMenu. Messages tab lists the cross-Context
-- history on civvaccess_shared._stagingChatLog in newest-first order so
-- the user lands on the latest line; Compose tab wraps Controls.ChatEntry
-- in a Textfield pointing at base's SendChat as the commit callback.
-- Esc and backslash both pop the panel.
--
-- History buffer is separate from base's g_ChatInstances because the base
-- drops old boxes from the Stack when it rotates them; we need a stable
-- record. Fed by onChat (below) regardless of whether the panel is open,
-- so opening the panel later shows messages received earlier in the
-- session. Capped at 100 to match the base's visual rotation.

local CHAT_LOG_CAP = 100
local CHAT_HANDLER = "StagingChat"

local function appendChatEntry(name, text)
    local log = civvaccess_shared._stagingChatLog or {}
    log[#log + 1] = { name = name, text = text }
    while #log > CHAT_LOG_CAP do
        table.remove(log, 1)
    end
    civvaccess_shared._stagingChatLog = log
end

-- True while the chat panel OR its edit-mode sub is the active handler, so
-- onChat's inline announce can back off while the user is focused there.
local function chatPanelActive()
    for i = HandlerStack.count(), 1, -1 do
        local h = HandlerStack.at(i)
        if h and h.name and string.sub(h.name, 1, #CHAT_HANDLER) == CHAT_HANDLER then
            return true
        end
    end
    return false
end

local function chatMessagesItems()
    local log = civvaccess_shared._stagingChatLog or {}
    if #log == 0 then
        return {
            BaseMenuItems.Text({
                labelText = Text.key("TXT_KEY_CIVVACCESS_STAGING_CHAT_EMPTY"),
            }),
        }
    end
    local items = {}
    -- Reverse iterate so the newest entry is index 1 (cursor lands there
    -- on open). User can arrow down through older history.
    for i = #log, 1, -1 do
        local e = log[i]
        -- A nameless entry is an announcement the game made rather than a
        -- message a player sent; it reads as itself, with nobody to attribute.
        local label = e.text
        if e.name ~= nil then
            label = Text.format("TXT_KEY_CIVVACCESS_STAGING_CHAT_MSG", e.name, e.text)
        end
        items[#items + 1] = BaseMenuItems.Text({ labelText = label })
    end
    return items
end

local function chatComposeItems()
    return {
        BaseMenuItems.Textfield({
            controlName = "ChatEntry",
            textKey = "TXT_KEY_CIVVACCESS_STAGING_CHAT_COMPOSE",
            priorCallback = function(text, control, bIsEnter)
                if bIsEnter and type(SendChat) == "function" then
                    SendChat(text)
                end
            end,
        }),
    }
end

-- reactivate controls whether the handler underneath (StagingRoom) gets
-- onActivate after the pop; caller passes false when StagingRoom itself
-- is hiding, so we don't announce a screen that's about to disappear.
local function closeChatPanel(reactivate)
    return HandlerStack.drainAndRemove(CHAT_HANDLER, reactivate)
end

local function toggleChatPanel()
    if closeChatPanel() then
        return
    end
    local chatHandler = BaseMenu.create({
        name = CHAT_HANDLER,
        displayName = Text.key("TXT_KEY_CIVVACCESS_STAGING_CHAT_PANEL"),
        capturesAllInput = true,
        escapePops = true,
        tabs = {
            {
                name = "TXT_KEY_CIVVACCESS_STAGING_CHAT_MESSAGES_TAB",
                items = chatMessagesItems(),
                onActivate = function(self)
                    -- Rebuild on every tab activation so a just-arrived
                    -- message is visible when the user tabs back in.
                    self.setItems(chatMessagesItems(), self._tabIndex)
                end,
            },
            {
                name = "TXT_KEY_CIVVACCESS_STAGING_CHAT_COMPOSE_TAB",
                items = chatComposeItems(),
            },
        },
    })
    -- Backslash closes the panel (same key that opened it). VK_OEM_5 = 220
    -- per the Windows VK table; Keys.VK_OEM_5 is populated by the engine
    -- but falls back to the literal for the polyfilled test harness.
    chatHandler.bindings[#chatHandler.bindings + 1] = {
        key = Keys.VK_OEM_5 or 220,
        mods = 0,
        description = "Close chat",
        fn = closeChatPanel,
    }
    BaseMenuHelp.addScreenKey(chatHandler, {
        keyLabel = "TXT_KEY_CIVVACCESS_STAGING_CHAT_HELP_KEY_CLOSE",
        description = "TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE",
    })
    HandlerStack.push(chatHandler)
end

-- Hot-join panel ------------------------------------------------------
--
-- When the local player hot-joins a game already in progress, base shows a
-- modal HotJoinPopup ("Joining game in progress") with a single Cancel
-- button, and the staging room underneath is no longer actionable. We mirror
-- that with a pushed, input-capturing handler so the announcement lands and
-- the only meaningful action (cancel and back out) stays reachable. The panel
-- is torn down when the join completes (the game then loads in) or the player
-- cancels. Both labels are stock engine keys, so no mod strings are added.

local HOTJOIN_HANDLER = "StagingHotJoin"

local function closeHotJoinPanel(reactivate)
    return HandlerStack.drainAndRemove(HOTJOIN_HANDLER, reactivate)
end

local function hotJoinPanelPresent()
    for i = HandlerStack.count(), 1, -1 do
        local h = HandlerStack.at(i)
        if h and h.name == HOTJOIN_HANDLER then
            return true
        end
    end
    return false
end

local function openHotJoinPanel()
    if hotJoinPanelPresent() then
        return
    end
    local h = BaseMenu.create({
        name = HOTJOIN_HANDLER,
        displayName = Text.key("TXT_KEY_JOINING_GAME_IN_PROGRESS"),
        capturesAllInput = true,
        items = {
            BaseMenuItems.Button({
                controlName = "HotJoinCancelButton",
                textKey = "TXT_KEY_CANCEL_BUTTON",
                activate = function()
                    if type(BackButtonClick) == "function" then
                        BackButtonClick()
                    end
                end,
            }),
        },
    })
    HandlerStack.push(h)
end

-- Event listeners -----------------------------------------------------

local handler

-- Don't rebuild items on PreGameDirty. setItems resets _level to 1 and
-- drops deeper indices, so any rebuild while the user was drilled into a
-- slot bounces the cursor back up to the Group header. Group labels are
-- labelFn-based and re-resolve on each navigate, and isNavigable reads
-- the slot Root's live IsHidden, so in-place state changes are already
-- reflected without a structural rebuild. Deltas still announce via
-- announceDeltas.
-- Name lookup for event-boundary speech. Prefer the live nickname, but fall
-- back to the last snapshot's name so Events.MultiplayerGamePlayerDisconnected
-- still speaks "<Alice> disconnected" after the engine has already cleared
-- that slot's nickname (the engine fires the event post-clear, and base's
-- chat UI uses its own pre-populated m_PlayerNames for the same reason).
local function resolveNick(playerID)
    local live = PreGame.GetNickName(playerID)
    if live ~= nil and live ~= "" then
        return live
    end
    local snap = civvaccess_shared._stagingSnapshot
    local cached = snap and snap[playerID] and snap[playerID].nick
    if cached ~= nil and cached ~= "" then
        return cached
    end
    return Text.key("TXT_KEY_PLAYER_TYPE_HUMAN")
end

-- Re-snapshot every slot and speak the deltas against the prior snapshot.
-- Driven by both PreGameDirty (civ / team / ready / option edits) and
-- MultiplayerGamePlayerUpdated (the engine's catch-all for a player joining,
-- disconnecting, or swapping slots -- base refreshes the whole roster off
-- it). A connection coming up does not always dirty pregame, so PreGameDirty
-- alone misses joins into reserved seats; this event catches them. Both share
-- one snapshot, so whichever fires first announces and the other is a no-op.
local function refreshAndAnnounce()
    if ContextPtr:IsHidden() then
        return
    end
    local old = civvaccess_shared._stagingSnapshot
    local new = buildSnapshot()
    announceDeltas(new, old)
    civvaccess_shared._stagingSnapshot = new
    -- LekMod's draft also moves on these events: the host's settings
    -- broadcast carries the rules and ready bits, which the body pulls back
    -- into its draft state on PreGameDirty with no chat packet involved.
    LekModDraft.announceChanges()
end

local function onChat(fromPlayer, toPlayer, text, eTargetType)
    if ContextPtr:IsHidden() then
        return
    end
    -- Once the game launches the staging room is dequeued from the front-end
    -- popup layer (OnGameLaunched's UIManager:DequeuePopup) without its own
    -- Context being hidden, so IsHidden stays false. This front-end listener
    -- lives in the same lua_State as the in-game ChatBuffer, so without this
    -- guard it speaks every chat line a second time on top of ChatBuffer once
    -- play has started. PreGame.GameStarted() is base's authoritative
    -- left-the-lobby signal; IsInGameScreen() exempts the dedicated-server
    -- host-observer who legitimately watches from the staging room post-launch.
    if PreGame.GameStarted() and not IsInGameScreen() then
        return
    end
    if text == nil or text == "" then
        return
    end
    -- LekMod carries its draft sync, version handshake, and chat-history
    -- replay over the same event, and attributes its own announcements to
    -- whichever client broadcast them. Nothing here fires off LekMod.
    local classified = LekModChat.classify(text)
    if classified ~= nil then
        if classified.kind == "clear" then
            civvaccess_shared._stagingChatLog = {}
        elseif classified.kind == "history" then
            appendChatEntry(classified.name, classified.text)
        elseif classified.kind == "system" then
            appendChatEntry(nil, classified.text)
            if not chatPanelActive() then
                SpeechPipeline.speak(classified.text, SpeechPipeline.EVENT)
            end
        end
        return
    end
    local n = resolveNick(fromPlayer)
    appendChatEntry(n, text)
    if chatPanelActive() then
        return
    end
    SpeechPipeline.speak(Text.format("TXT_KEY_CIVVACCESS_STAGING_CHAT_MSG", n, text), SpeechPipeline.EVENT)
end

local function onHostMigration()
    if ContextPtr:IsHidden() then
        return
    end
    SpeechPipeline.speak(
        Text.format("TXT_KEY_CIVVACCESS_STAGING_HOST_MIGRATION", resolveNick(Matchmaking.GetHostID())),
        SpeechPipeline.EVENT
    )
end

local function onDisconnect(playerID)
    if ContextPtr:IsHidden() then
        return
    end
    if playerID == nil then
        return
    end
    -- Base distinguishes a host kick from a voluntary drop in its chat log;
    -- mirror that so the player knows whether the host removed someone.
    local key = "TXT_KEY_CIVVACCESS_STAGING_DISCONNECT"
    if Network.IsPlayerKicked(playerID) then
        key = "TXT_KEY_CIVVACCESS_STAGING_KICKED"
    end
    SpeechPipeline.speak(Text.format(key, resolveNick(playerID)), SpeechPipeline.EVENT)
    -- The engine does not reliably fire MultiplayerGamePlayerUpdated for a
    -- kick / disconnect, and base's own disconnect handler refreshes only
    -- its chat log and invite button -- so RefreshPlayerList may never run,
    -- leaving the slot-instance playerID mapping and row visibility pre-kick
    -- and the roster reading the departed player until the next unrelated
    -- lobby event. MPList binds this same event to its full refresh; drive
    -- base's update chain the same way, then resync the delta snapshot
    -- (the leaver's own deltas are suppressed as usual).
    if type(OnDisconnectOrPossiblyUpdate) == "function" then
        OnDisconnectOrPossiblyUpdate()
    end
    refreshAndAnnounce()
end

-- Open the hot-join panel only when it is the LOCAL player joining in
-- progress; the same event fires for remote hot-joiners (whose arrival is
-- handled by the join announcement). Mirrors base OnHotJoinStarted's guard.
local function onHotJoinStarted()
    if ContextPtr:IsHidden() then
        return
    end
    if not Network.IsPlayerHotJoining(Matchmaking.GetLocalID()) then
        return
    end
    openHotJoinPanel()
end

local function onHotJoinCompleted()
    -- Pop without reactivating the staging room: completion leads straight
    -- into the game load, so re-announcing the screen would step on the
    -- load-screen narration.
    closeHotJoinPanel(false)
end

-- Listener installation is idempotent within one Context lifetime via a
-- file-scope local. A flag on civvaccess_shared (the natural choice)
-- would persist across Context re-inits and lock the mod to a stranded
-- prior-Context listener -- CLAUDE.md's "no install-once guards"
-- rationale. The local resets to false when the file is re-evaluated
-- on Context re-include, so a fresh env gets a fresh listener set.
-- Each listener is pcall-wrapped via Log.safeListener because the
-- engine dispatches Events.X listeners from C and a raw Lua error
-- surfaces as a bare "Runtime Error: ..." line with no Context prefix
-- and no stack trace. The wrapper gives us a breadcrumb identifying
-- which listener threw so the error becomes traceable.
local listenersInstalled = false

local function installListeners()
    if listenersInstalled then
        return
    end
    listenersInstalled = true
    Log.installEvent(
        Events,
        "PreGameDirty",
        Log.safeListener("StagingRoomAccess.onPreGameDirty", refreshAndAnnounce),
        "StagingRoomAccess"
    )
    Log.installEvent(
        Events,
        "MultiplayerGamePlayerUpdated",
        Log.safeListener("StagingRoomAccess.onPlayerUpdated", refreshAndAnnounce),
        "StagingRoomAccess"
    )
    Log.installEvent(
        Events,
        "GameMessageChat",
        Log.safeListener("StagingRoomAccess.onChat", onChat),
        "StagingRoomAccess"
    )
    Log.installEvent(
        Events,
        "MultiplayerGameHostMigration",
        Log.safeListener("StagingRoomAccess.onHostMigration", onHostMigration),
        "StagingRoomAccess"
    )
    Log.installEvent(
        Events,
        "MultiplayerGamePlayerDisconnected",
        Log.safeListener("StagingRoomAccess.onDisconnect", onDisconnect),
        "StagingRoomAccess"
    )
    Log.installEvent(
        Events,
        "MultiplayerHotJoinStarted",
        Log.safeListener("StagingRoomAccess.onHotJoinStarted", onHotJoinStarted),
        "StagingRoomAccess"
    )
    Log.installEvent(
        Events,
        "MultiplayerHotJoinCompleted",
        Log.safeListener("StagingRoomAccess.onHotJoinCompleted", onHotJoinCompleted),
        "StagingRoomAccess"
    )
end

-- Install -------------------------------------------------------------

local function wrappedShowHide(bIsHide, bIsInit)
    local ok, err = pcall(priorShowHide, bIsHide, bIsInit)
    if not ok then
        Log.error("StagingRoomAccess: priorShowHide failed: " .. tostring(err))
    end
    if bIsHide then
        -- A Ctrl+I trip to the Civilopedia (BaseMenu.openPedia) hides the
        -- lobby only to show the pedia over it. Tell the body's next show to
        -- take its light path (LekMod's own flag, which our vanilla / CP
        -- StagingRoom overrides honor too) so it does not rebuild the civ
        -- pulldowns under an open sub-menu, and leave any open sub-menu (a
        -- civ pulldown, the draft's ban chooser) on the stack: install seats
        -- the lobby back beneath it on return.
        if civvaccess_shared.pediaTransitArmed then
            g_SkipStagingFullRefresh = true
            return
        end
        -- Auto-close the chat, hot-join, and leave-confirm panels so nothing
        -- orphans on the stack when the user leaves StagingRoom with one open.
        closeChatPanel(false)
        closeHotJoinPanel(false)
        closeLeaveConfirm(false)
        LekModDraft.closePanels()
        return
    end
    -- _initialized survives the hide only on a pedia trip, whose return the
    -- body served with its light path: nothing re-initialised, so listeners
    -- and wraps are still in place, the countdown was not stopped (re-arming
    -- TickPump here would replace a running countdown's update), and the
    -- snapshots must keep their baseline so anything that changed while the
    -- pedia was up is still announced.
    if handler ~= nil and handler._initialized then
        return
    end
    installListeners()
    -- wrapCountdown first: on a body that owns the Context update permanently
    -- (LekMod's EnsureStagingUpdate) it arms the wrapper, which pumps TickPump
    -- itself, and installing TickPump here would unhook that body's own
    -- per-frame work.
    wrapCountdown()
    if type(EnsureStagingUpdate) ~= "function" then
        -- Base ShowHideHandler calls StopCountdown() on every show (to clear any
        -- leftover countdown), which calls ContextPtr:ClearUpdate() and wipes the
        -- TickPump wiring BaseMenu.install set at module load. Re-arm it here so
        -- deferred callbacks (BaseMenuEditMode TakeFocus, etc.) keep running.
        TickPump.install(ContextPtr)
    end
    -- LekMod's draft applies remote changes inside Draft_HandleProtocol and
    -- shows them only as redrawn icons; wrapping it is what makes them speak.
    -- Re-checked on every show because the body redefines that global whenever
    -- the Context re-initialises.
    LekModDraft.installAnnounce()
    -- Draft_Init has just restored whatever a loaded lobby save carried;
    -- that is the starting state, not news. What the host replays after
    -- this (other players' readiness, the rules) is.
    LekModDraft.resetSnapshot()
    -- Base ShowHideHandler ran CreateSlots on first init and RefreshPlayerList
    -- every show, so the shared slot table is populated by the time we build
    -- items here.
    takeSnapshot()
end

-- Placeholder items for each tab. tab.onActivate rebuilds the real list on
-- every open / switch: the Players list depends on live slot instances,
-- and the Options list depends on g_*Manager.m_AllocatedInstances which
-- only populates after OnOptionsPageTab runs UpdateGameOptionsDisplay.
local function tabPlaceholder()
    return {
        BaseMenuItems.Button({
            controlName = "BackButton",
            textKey = "TXT_KEY_BACK_BUTTON",
            activate = function() end,
        }),
    }
end

-- Flip the visible page to match our tab. LekMod replaced base's two-page
-- boolean with a three-way page mode, and its own Draft_On*Tab entry points
-- are the only ones that set it -- base's pair short-circuits on a boolean
-- that is already false and leaves the screen on whichever page it was on.
-- So prefer the LekMod entry point wherever it exists.
local function showPlayersPanel()
    if type(Draft_OnPlayersTab) == "function" then
        Draft_OnPlayersTab()
    elseif type(OnPlayersPageTab) == "function" then
        OnPlayersPageTab()
    end
end

local function showOptionsPanel()
    -- Force the base to populate the Options panel Controls
    -- (PopulateMapSizePulldown / RefreshMapScripts /
    -- UpdateGameOptionsDisplay) before we read their state.
    MPGameSetupShared.invalidateMapLabels()
    if type(Draft_OnOptionsTab) == "function" then
        Draft_OnOptionsTab()
    elseif type(OnOptionsPageTab) == "function" then
        OnOptionsPageTab()
    end
end

local stagingTabs = {
    {
        name = "TXT_KEY_CIVVACCESS_STAGING_PLAYERS_TAB",
        showPanel = showPlayersPanel,
        onActivate = function(self)
            self.setItems(playersItems(), self._tabIndex)
        end,
        items = tabPlaceholder(),
    },
    {
        name = "TXT_KEY_CIVVACCESS_STAGING_OPTIONS_TAB",
        showPanel = showOptionsPanel,
        onActivate = function(self)
            self.setItems(optionsItems(), self._tabIndex)
        end,
        items = tabPlaceholder(),
    },
}

-- LekMod's third lobby page. Tabs are fixed at install, and so is whether the
-- draft loaded in this Context, so building the tab conditionally here is what
-- keeps vanilla and VP at two tabs.
if LekModDraft.present() then
    local function draftTabItems()
        local items = LekModDraft.tabItems()
        items[#items + 1] = BaseMenuItems.Button({
            controlName = "BackButton",
            textKey = "TXT_KEY_BACK_BUTTON",
            activate = function()
                if type(HandleExitRequest) == "function" then
                    HandleExitRequest()
                end
            end,
        })
        return items
    end
    stagingTabs[#stagingTabs + 1] = {
        name = "TXT_KEY_CIVVACCESS_DRAFT_TAB",
        showPanel = function()
            if type(Draft_OnDraftRulesTab) == "function" then
                Draft_OnDraftRulesTab()
            end
        end,
        onActivate = function(self)
            self.setItems(draftTabItems(), self._tabIndex)
        end,
        items = tabPlaceholder(),
    }
end

handler = BaseMenu.install(ContextPtr, {
    name = "StagingRoom",
    displayName = Text.key("TXT_KEY_CIVVACCESS_SCREEN_STAGING_ROOM"),
    priorShowHide = wrappedShowHide,
    priorInput = priorInput,
    onEscape = onStagingEscape,
    tabs = stagingTabs,
})

-- Backslash opens the chat panel. Backslash is unbound by every Civ V XML
-- so the chord is free across base / G&K / BNW, mirroring the in-game chat
-- key handled by Baseline. Documented in docs/hotkey-reference.md under
-- CivVAccess additions.
handler.bindings[#handler.bindings + 1] = {
    key = Keys.VK_OEM_5 or 220,
    mods = 0,
    description = "Open chat",
    fn = toggleChatPanel,
}
BaseMenuHelp.addScreenKey(handler, {
    keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_BACKSLASH",
    description = "TXT_KEY_CIVVACCESS_STAGING_CHAT_HELP_OPEN",
})
