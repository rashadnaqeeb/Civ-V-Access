-- Accessibility wrapper for the engine's EspionageOverview popup
-- (BUTTONPOPUP_ESPIONAGE_OVERVIEW, BNW only). TabbedShell over what the
-- engine ships as a single popup with two visual panels: tab 1 splits the
-- engine's left column (agents) and right column (cities) into two flat
-- accessible tabs, tab 3 is intrigue messages. Sortability is dropped --
-- the engine returns spies and cities in a stable order driven by rank /
-- founded order, which is reasonable as a fixed read sequence.
--
-- Engine integration: ships an override of EspionageOverview.lua (verbatim
-- BNW copy plus an include for this module). The engine's OnPopupMessage,
-- InputHandler, ShowHideHandler, RelocateAgent, RefreshAgents,
-- RefreshMyCities, RefreshTheirCities, and RefreshIntrigue stay intact;
-- TabbedShell.install layers our handler on top via the priorInput /
-- priorShowHide chain, and we re-derive every value from live engine
-- queries (GetEspionageSpies / GetEspionageCityStatus / GetIntrigueMessages)
-- so the visual panels and our speech speak from the same engine truth.
--
-- Subflows are all routed through the local pushYesNoConfirm helper, which
-- wraps the engine's Controls.ChooseConfirm overlay (Yes / No buttons) with
-- a sub-handler that pops with reactivate=true on every exit path so the
-- espionage shell re-announces. (The shared ChooseConfirmSub hardcodes
-- reactivate=false on Yes -- correct for popups that close on commit, wrong
-- for Espionage where the screen stays open after a commit.)
--   * Stage Coup (city-state agents): onYes -> Network.SendStageCoup. Coup
--     result feedback arrives later via NotificationAdded which the engine's
--     HandleNotificationAdded surfaces in Controls.NotificationPopup, and
--     speech reaches the user via the regular NotificationAnnounce pipeline.
--   * Move Agent: pushes a sub-handler with the same Your-Cities /
--     Their-Cities split as tab 2 (flat list, no per-city drill), plus a
--     "Move to Hideout" item at the top and a "Cancel" item at the
--     bottom. Eligible cities (from GetAvailableSpyRelocationCities) commit
--     immediately; when the eligible target is an enemy capital of a major
--     civ we are not at war with, the Diplomat-vs-Spy fork uses the same
--     Yes/No sub with onNo wired as a second commit (Diplomat) instead of
--     a cancel.
--   * Move to Hideout: onYes sends Network.SendMoveSpy(..., -1, -1, false).
--
-- Refresh on Events.SerialEventEspionageScreenDirty rebuilds all three
-- tabs from live engine state. The engine fires this after every commit
-- (Move, Coup, intrigue arrival, election cycle) and we listen even with
-- the screen hidden because the engine's own Refresh listener does the
-- same -- a rebuild on a hidden screen is a no-op cost.

include("CivVAccess_PopupBoot")
include("CivVAccess_TabbedShell")

local priorInput = InputHandler
local priorShowHide = ShowHideHandler

-- Vox Populi / Community Patch rebuilt espionage around network points (coup
-- gone, per-spy mission / counterspy / diplomat panels). The VP body defines
-- PopulateSelectionList as a global; probe for it (a function-presence check,
-- reliable at include time, unlike Controls which populate after init) to
-- route the Agents tab through the VP action builder in the companion include.
-- The shell, Cities/Intrigue tabs, and relocate flow stay single-source.
local isVP = type(PopulateSelectionList) == "function"
if isVP then
    include("CivVAccess_EspionageOverviewVP")
end

-- Module table for testability. Exposes the pure label / section builders so
-- the offline harness can assert the joined label and the Alt+Up/Down section
-- list stay in lockstep without standing up a real Context (the install at the
-- bottom is guarded on a real ContextPtr).
EspionageOverviewAccess = EspionageOverviewAccess or {}

local m_agentsTab
local m_citiesTab
local m_intrigueTab

-- Set true right after a user-initiated commit (Move / Hideout / Diplomat /
-- Coup) so the next SerialEventEspionageScreenDirty re-announces the active
-- row with fresh data. Row labels are baked at buildAgentsTabItems time, so
-- the natural pop+reactivate after a commit speaks the pre-commit label;
-- the rebuild that follows on dirty silently swaps items via setItems with
-- no announce. This flag plumbs the announce through. Travel / election /
-- intrigue dirties don't set the flag, so they don't re-announce.
local m_announceAfterDirty = false

-- ===== Helpers =====

local function activePlayer()
    return Players[Game.GetActivePlayer()]
end

local function plotCity(x, y)
    local plot = Map.GetPlot(x, y)
    if plot == nil then
        return nil
    end
    return plot:GetPlotCity()
end

-- Established surveillance is a TurnsLeft<0 Surveillance state per engine
-- RefreshAgents (lines 538-541 in the base file). Lift the same check so
-- the spoken activity matches what the engine prints in the visual row.
local function activityKey(agent)
    if agent.State == "TXT_KEY_SPY_STATE_SURVEILLANCE" and agent.TurnsLeft and agent.TurnsLeft < 0 then
        return "TXT_KEY_SPY_STATE_ESTABLISHED_SURVEILLANCE"
    end
    return agent.State
end

-- Compose the activity tooltip body (without trailing period). Mirrors the
-- engine's per-state cascade in RefreshAgents lines 631-672 including the
-- Counter-Intel rank+policy chance breakdown so the user hears the same
-- numbers a sighted player gets from the visual tooltip.
local function activityTooltip(agent, city)
    local rank, name = agent.Rank, agent.Name
    local cityName = (city ~= nil) and city:GetName() or ""
    local state = agent.State
    if state == "TXT_KEY_SPY_STATE_UNASSIGNED" then
        return Text.format("TXT_KEY_EO_SPY_UNASSIGNED_TT", rank, name)
    elseif state == "TXT_KEY_SPY_STATE_TRAVELLING" then
        return Text.format("TXT_KEY_EO_SPY_TRAVELLING_TT", rank, name, cityName)
    elseif state == "TXT_KEY_SPY_STATE_SURVEILLANCE" then
        return Text.format("TXT_KEY_EO_SPY_SURVEILLANCE_TT", rank, name, cityName)
    elseif state == "TXT_KEY_SPY_STATE_GATHERING_INTEL" then
        return Text.format("TXT_KEY_EO_SPY_GATHERING_INTEL_TT", rank, name, cityName)
    elseif state == "TXT_KEY_SPY_STATE_RIGGING_ELECTION" then
        return Text.format("TXT_KEY_EO_SPY_RIGGING_ELECTIONS_TT", rank, name, cityName)
    elseif state == "TXT_KEY_SPY_STATE_COUNTER_INTEL" then
        local tt = Text.format("TXT_KEY_EO_SPY_COUNTER_INTEL_TT", rank, name, cityName)
        local rankChance = 0
        if rank == "TXT_KEY_SPY_RANK_1" then
            rankChance = 10
        elseif rank == "TXT_KEY_SPY_RANK_2" then
            rankChance = 20
        end
        local policyChance = activePlayer():GetPolicyCatchSpiesModifier()
        if rankChance ~= 0 then
            tt = tt .. ". " .. Text.format("TXT_KEY_EO_SPY_COUNTER_INTEL_SPY_RANK_TT", rankChance, rank, name)
        end
        if policyChance ~= 0 then
            tt = tt .. ". " .. Text.format("TXT_KEY_EO_SPY_COUNTER_INTEL_POLICY_TT", policyChance)
        end
        local final = (33 * (100 + rankChance)) / 100
        final = (final * (100 + policyChance)) / 100
        tt = tt .. ". " .. Text.format("TXT_KEY_EO_SPY_COUNTER_INTEL_SUM_TT", final)
        return tt
    elseif state == "TXT_KEY_SPY_STATE_DEAD" then
        return Text.format("TXT_KEY_EO_SPY_BUTTON_DISABLED_SPY_DEAD_TT", rank, name)
    elseif state == "TXT_KEY_SPY_STATE_MAKING_INTRODUCTIONS" then
        return Text.format("TXT_KEY_SPY_STATE_MAKING_INTRODUCTIONS_TT", rank, name, cityName)
    elseif state == "TXT_KEY_SPY_STATE_SCHMOOZING" then
        return Text.format("TXT_KEY_SPY_STATE_SCHMOOZING_TT", rank, name, cityName)
    end
    return nil
end

-- ===== View City flow =====

-- Mirrors the engine's view-city callback (RefreshAgents lines 730-751 and
-- RefreshTheirCities lines 1303-1324). Queues Controls.EmptyPopup so other
-- popups stay off the screen while the city view is up; closes the espionage
-- popup so our handler stack stays clean while the user interacts with the
-- city screen. On ExitCityScreen we dequeue the empty popup; the espionage
-- screen is already gone, so the user has to re-open it (Ctrl+E) if they
-- want to come back.
local function viewCity(city)
    if city == nil then
        return
    end
    local function onCityScreenClosed()
        UIManager:DequeuePopup(Controls.EmptyPopup)
        Events.SerialEventExitCityScreen.Remove(onCityScreenClosed)
        UI.SetCityScreenViewingMode(false)
    end
    UIManager:QueuePopup(Controls.EmptyPopup, PopupPriority.GenericPopup + 1)
    Events.SerialEventExitCityScreen.Add(onCityScreenClosed)
    UI.SetCityScreenViewingMode(true)
    UI.DoSelectCityAtPlot(city:Plot())
    -- Close espionage popup. Engine flow keeps it queued under EmptyPopup
    -- (sighted users tab back instantly); for accessibility, leaving an
    -- input-capturing handler on the stack while the city screen is up
    -- competes with CityView's own input wrapper.
    UIManager:DequeuePopup(ContextPtr)
end

-- ===== Tab 1: Agents =====

-- Build the agent row label. Distinguishing word (rank+name) leads, location
-- and activity follow, then turns left when the engine reports a finite count.
-- KIA spies short-circuit to a single-clause line ("Recruit Pickles killed in
-- action") because none of the location / activity / turns clauses apply.
local function agentRowLabel(agent)
    local rank = Text.key(agent.Rank)
    local name = Text.key(agent.Name)
    if agent.State == "TXT_KEY_SPY_STATE_DEAD" then
        return Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_KIA", rank, name)
    end
    local city = plotCity(agent.CityX, agent.CityY)
    local where = (city ~= nil) and Text.key(city:GetName()) or Text.key("TXT_KEY_SPY_LOCATION_UNASSIGNED")
    local activity = Text.key(activityKey(agent))
    local diplomatTail = agent.IsDiplomat and Text.key("TXT_KEY_CIVVACCESS_ESPIONAGE_DIPLOMAT_TAIL") or ""
    -- VP appends the engine's single progress value (turns / mission focus /
    -- network points, whichever the spy shows) rather than vanilla's turns.
    if isVP then
        local base = Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_LINE", rank, name, where, activity)
        local progress = EspionageVP.agentRowProgress(agent)
        if progress ~= "" then
            base = base .. ", " .. progress
        end
        return base .. diplomatTail
    end
    if agent.TurnsLeft and agent.TurnsLeft > 0 then
        return Text.formatPlural(
            "TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_LINE_TURNS",
            agent.TurnsLeft,
            rank,
            name,
            where,
            activity,
            agent.TurnsLeft
        ) .. diplomatTail
    end
    return Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_LINE", rank, name, where, activity) .. diplomatTail
end

-- Forward decls so action items can call back into the move flow which in
-- turn references the tab-rebuild path. pushYesNoConfirm is forward-declared
-- because the Stage Coup action's onActivate (built inside agentActions
-- below) references it before its definition further down the file; without
-- the forward decl the call site resolves to a nil global.
local pushMoveSub
local pushYesNoConfirm
local rebuildAllTabs = function() end

-- Returns a list of action specs for an agent. Each spec is a
-- { label, tooltip?, onActivate } table. Empty list for KIA spies. Mirrors
-- the engine's per-state action gating (View City: surveillance OR
-- schmoozing on a foreign non-CS city; Stage Coup: city-state with rival
-- ally per CanSpyStageCoup; Move: always available for non-dead spies).
local function agentActions(agent)
    local actions = {}
    if agent.State == "TXT_KEY_SPY_STATE_DEAD" then
        return actions
    end
    local pPlayer = activePlayer()
    local city = plotCity(agent.CityX, agent.CityY)
    local cityOwner = city and Players[city:GetOwner()] or nil
    local isCityState = cityOwner ~= nil and cityOwner:IsMinorCiv()
    local isOwnCity = cityOwner ~= nil and city:GetOwner() == Game.GetActivePlayer()

    if city ~= nil and not isCityState and not isOwnCity then
        local canView = pPlayer:HasSpyEstablishedSurveillance(agent.AgentID) or pPlayer:IsSpySchmoozing(agent.AgentID)
        if canView then
            actions[#actions + 1] = {
                label = Text.key("TXT_KEY_EO_VIEW"),
                onActivate = function()
                    viewCity(city)
                end,
            }
        end
    end

    if city ~= nil and isCityState and pPlayer:CanSpyStageCoup(agent.AgentID) then
        local rank, name = agent.Rank, agent.Name
        local ally = Players[Players[city:GetOwner()]:GetAlly()]
        local chance = pPlayer:GetCoupChanceOfSuccess(city)
        actions[#actions + 1] = {
            label = Text.key("TXT_KEY_EO_COUP"),
            tooltip = Text.format(
                "TXT_KEY_EO_SPY_COUP_ENABLED_TT",
                rank,
                name,
                city:GetNameKey(),
                ally:GetCivilizationAdjectiveKey(),
                chance,
                rank,
                name,
                city:GetNameKey(),
                ally:GetCivilizationShortDescriptionKey(),
                rank,
                name,
                city:GetNameKey()
            ),
            onActivate = function()
                if Controls.ConfirmText ~= nil then
                    Controls.ConfirmText:LocalizeAndSetText(
                        "TXT_KEY_EO_STAGE_COUP_QUESTION",
                        rank,
                        name,
                        city:GetNameKey(),
                        ally:GetCivilizationAdjectiveKey(),
                        chance,
                        city:GetNameKey(),
                        ally:GetCivilizationDescriptionKey(),
                        city:GetNameKey(),
                        rank,
                        name,
                        city:GetNameKey()
                    )
                end
                if Controls.ChooseConfirm ~= nil then
                    Controls.ChooseConfirm:SetHide(false)
                end
                pushYesNoConfirm({
                    name = "EspionageOverview/CoupConfirm",
                    displayName = Text.format(
                        "TXT_KEY_EO_STAGE_COUP_QUESTION",
                        rank,
                        name,
                        city:GetNameKey(),
                        ally:GetCivilizationAdjectiveKey(),
                        chance,
                        city:GetNameKey(),
                        ally:GetCivilizationDescriptionKey(),
                        city:GetNameKey(),
                        rank,
                        name,
                        city:GetNameKey()
                    ),
                    popReactivateOnYes = false,
                    onYes = function()
                        Network.SendStageCoup(Game.GetActivePlayer(), agent.AgentID)
                        m_announceAfterDirty = true
                    end,
                })
            end,
        }
    end

    actions[#actions + 1] = {
        label = Text.key("TXT_KEY_EO_RELOCATE"),
        onActivate = function()
            pushMoveSub(agent)
        end,
    }
    return actions
end

local AGENT_ACTIONS_SUB_NAME = "EspionageOverview/AgentActions"

-- Sub-handler that surfaces an agent's actions as a flat choice list. Esc
-- pops the sub. Each action's activate pops the sub before invoking the
-- action's onActivate so anything the action itself pushes (Move sub, Yes/
-- No confirm) lands directly on the espionage shell -- without the pop,
-- Esc from the pushed sub would backtrack through this stale actions sub.
local function pushAgentActionsSub(agent, actions)
    local subItems = {}
    for _, a in ipairs(actions) do
        subItems[#subItems + 1] = BaseMenuItems.Choice({
            labelText = a.label,
            tooltipText = a.tooltip,
            activate = function()
                HandlerStack.removeByName(AGENT_ACTIONS_SUB_NAME, true)
                a.onActivate()
            end,
        })
    end
    subItems[#subItems + 1] = BaseMenuItems.Choice({
        labelText = Text.key("TXT_KEY_CANCEL_BUTTON"),
        activate = function()
            HandlerStack.removeByName(AGENT_ACTIONS_SUB_NAME, true)
        end,
    })
    local sub = BaseMenu.create({
        name = AGENT_ACTIONS_SUB_NAME,
        displayName = Text.format(
            "TXT_KEY_CIVVACCESS_ESPIONAGE_AGENT_ACTIONS_DISPLAY",
            Text.key(agent.Rank),
            Text.key(agent.Name)
        ),
        items = subItems,
        capturesAllInput = true,
        escapePops = true,
        escapeAnnounce = Text.key("TXT_KEY_CIVVACCESS_CANCELED"),
    })
    HandlerStack.push(sub)
end

local function buildAgentsTabItems()
    if Game.IsOption("GAMEOPTION_NO_ESPIONAGE") then
        return {
            BaseMenuItems.Text({ focusKey = "disabled", labelText = Text.key("TXT_KEY_CIVVACCESS_ESPIONAGE_DISABLED") }),
        }
    end
    local pPlayer = activePlayer()
    if pPlayer:GetNumSpies() == 0 then
        return {
            BaseMenuItems.Text({ focusKey = "notStarted", labelText = Text.key("TXT_KEY_ESPIONAGE_NOT_STARTED_YET") }),
        }
    end
    local spies = pPlayer:GetEspionageSpies()
    if #spies == 0 then
        return { BaseMenuItems.Text({ focusKey = "noSpies", labelText = Text.key("TXT_KEY_NO_MORE_SPIES") }) }
    end
    -- Each agent is a flat row, never a Group: pressing Enter fires the
    -- sole action when the agent has just one (typically Move) and pushes
    -- the actions sub when there are more than one. Actions are computed
    -- at row build time from the live spy snapshot; the dirty refresh
    -- rebuilds rows on every state change, so the captured actions stay
    -- in sync with what the engine would offer.
    local items = {}
    for _, agent in ipairs(spies) do
        local city = plotCity(agent.CityX, agent.CityY)
        local label = agentRowLabel(agent)
        -- VP replaces the vanilla hardcoded counter-intel formula with the
        -- engine's per-spy mission tooltip.
        local tooltip = isVP and EspionageVP.activityTooltip(agent, city) or activityTooltip(agent, city)
        if agent.State == "TXT_KEY_SPY_STATE_DEAD" then
            items[#items + 1] = BaseMenuItems.Text({
                focusKey = agent.AgentID,
                labelText = label,
                tooltipText = tooltip,
            })
        else
            local actions = isVP and EspionageVP.agentActions(agent) or agentActions(agent)
            if #actions == 1 then
                local only = actions[1]
                items[#items + 1] = BaseMenuItems.Choice({
                    focusKey = agent.AgentID,
                    labelText = label,
                    tooltipText = tooltip,
                    activate = only.onActivate,
                })
            elseif #actions > 1 then
                items[#items + 1] = BaseMenuItems.Choice({
                    focusKey = agent.AgentID,
                    labelText = label,
                    tooltipText = tooltip,
                    activate = function()
                        pushAgentActionsSub(agent, actions)
                    end,
                })
            else
                items[#items + 1] = BaseMenuItems.Text({
                    focusKey = agent.AgentID,
                    labelText = label,
                    tooltipText = tooltip,
                })
            end
        end
    end
    return items
end

-- ===== Tab 2: Cities =====

-- Array of non-zero espionage potential modifier entries (buildings, wonders,
-- policies) for the city row. The caller joins them for the label and lists
-- them one per section for Alt+Up/Down review. Mirrors the engine's
-- BuildPotentialModifierTT (EspionageOverview.lua lines 835-906) but drops the
-- "Change from buildings and wonders:" section titles so the row carries data,
-- not help text. Empty array when the city is gone.
local function potentialBreakdownEntries(cityInfo)
    local pPlayer = Players[cityInfo.PlayerID]
    local pCity = pPlayer:GetCityByID(cityInfo.CityID)
    if pCity == nil then
        return {}
    end
    local entries = {}
    for building in GameInfo.Buildings() do
        local buildingClass = GameInfo.BuildingClasses[building.BuildingClass]
        local mod = pCity:GetBuildingEspionageModifier(building.ID)
        local globalMod = pCity:GetBuildingGlobalEspionageModifier(building.ID)
        if pCity:IsHasBuilding(building.ID) then
            if mod and mod ~= 0 then
                entries[#entries + 1] =
                    Text.format("TXT_KEY_EO_POTENTIAL_BUILDING_MOD_ENTRY", building.Description, mod)
            end
        elseif pPlayer:GetBuildingClassCount(buildingClass.ID) > 0 then
            if globalMod and globalMod ~= 0 then
                entries[#entries + 1] =
                    Text.format("TXT_KEY_EO_POTENTIAL_WONDER_MOD_ENTRY", building.Description, globalMod)
            end
        end
    end
    local i = 0
    local policyInfo = GameInfo.Policies[i]
    while policyInfo ~= nil do
        if pPlayer:HasPolicy(i) and not pPlayer:IsPolicyBlocked(i) then
            local mod = pPlayer:GetPolicyEspionageModifier(i)
            if mod ~= 0 then
                entries[#entries + 1] =
                    Text.format("TXT_KEY_EO_POTENTIAL_POLICY_MOD_ENTRY", policyInfo.Description, mod)
            end
        end
        i = i + 1
        policyInfo = GameInfo.Policies[i]
    end
    return entries
end

-- Breakdown is meaningful only when the player has the data to compute it:
-- own cities (we always know our own buildings/policies) and foreign cities
-- with established surveillance. City-states use the rig-election clause
-- instead of a numeric potential, and unknown-potential cities have nothing
-- to break down.
local function shouldShowBreakdown(cityInfo, isCityState, spy)
    if isCityState then
        return false
    end
    if cityInfo.BasePotential <= 0 then
        return false
    end
    if cityInfo.PlayerID == Game.GetActivePlayer() then
        return true
    end
    return spy ~= nil and spy.EstablishedSurveillance
end

-- Per-city status struct enriched with CivilizationName / CivilizationNameKey
-- the engine's RefreshMyCities and RefreshTheirCities (lines 1003-1006 and
-- 1361-1378) patch on. The engine table itself omits these fields; we mirror
-- the patch at read time rather than mutate the engine table. Name is also
-- resolved here: the engine puts pCity->getNameKey() (a raw TXT_KEY) in the
-- Name field, and our mod-authored format slots do not auto-resolve, so a
-- bare concat or our %_CITY_LABEL substitute would speak the raw key.
local function enrichCityStatus(v)
    local out = {}
    for k, val in pairs(v) do
        out[k] = val
    end
    out.Name = Text.key(v.Name)
    local pPlayer = Players[v.PlayerID]
    if pPlayer:IsMinorCiv() then
        local minor = GameInfo.MinorCivilizations[pPlayer:GetMinorCivType()]
        out.CivilizationNameKey = minor.ShortDescription
        out.CivilizationName = Text.key(minor.ShortDescription)
    else
        local civInfo = GameInfo.Civilizations[pPlayer:GetCivilizationType()]
        out.CivilizationNameKey = civInfo.ShortDescription
        out.CivilizationName = Text.key(civInfo.ShortDescription)
    end
    return out
end

-- Resolve the spy / diplomat occupying a city, if any. Engine's
-- agentsByCity lookup (RefreshTheirCities lines 1135-1162) does the same
-- mapping. Returns the spy table (with AgentID, Name, IsDiplomat fields)
-- or nil.
local function agentInCity(playerID, cityID, spies)
    for _, s in ipairs(spies) do
        local plot = Map.GetPlot(s.CityX, s.CityY)
        if plot ~= nil then
            local c = plot:GetPlotCity()
            if c ~= nil and c:GetOwner() == playerID and c:GetID() == cityID then
                return s
            end
        end
    end
    return nil
end

-- Spy presence clause for a city row. "agent Pickles" / "diplomat Smith" /
-- empty when no spy is in the city. Spoken at the end of the city row so
-- the spy presence (informationally important but secondary to the city's
-- own identity) reads after civ + name + potential + population.
local function spyPresenceClause(spy)
    if spy == nil then
        return ""
    end
    local key = spy.IsDiplomat and "TXT_KEY_CIVVACCESS_ESPIONAGE_CITY_DIPLOMAT_CLAUSE"
        or "TXT_KEY_CIVVACCESS_ESPIONAGE_CITY_AGENT_CLAUSE"
    return Text.format(key, Text.key(spy.Name))
end

-- The "potential" value clause spoken on the city row. City-states get the
-- election-rig phrasing instead of a star meter (engine
-- RefreshTheirCities lines 1195-1202 hides the meter and shows the rig
-- icon for minor civs); other-civ cities without surveillance read as
-- "potential unknown"; otherwise the engine's Potential / BasePotential
-- is the value.
local function potentialClause(cityInfo, isCityState, spy)
    if isCityState then
        if spy ~= nil and spy.State == "TXT_KEY_SPY_STATE_RIGGING_ELECTION" then
            return Text.key("TXT_KEY_CIVVACCESS_ESPIONAGE_RIG_ELECTION_ACTIVE")
        end
        return Text.key("TXT_KEY_CIVVACCESS_ESPIONAGE_RIG_ELECTION_AVAILABLE")
    end
    -- VP turned the potential meter into a city-security value; speak that
    -- instead of the vanilla base/established potential.
    if isVP then
        return EspionageVP.cityPotentialClause(cityInfo)
    end
    if cityInfo.BasePotential <= 0 then
        -- Engine TXT_KEY_EO_UNKNOWN_POTENTIAL is literally "?" -- a glyph
        -- for the visual meter that would speak as the symbol name.
        return Text.key("TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_UNKNOWN")
    end
    if cityInfo.PlayerID == Game.GetActivePlayer() then
        return Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_VALUE", cityInfo.BasePotential)
    end
    if spy ~= nil and spy.EstablishedSurveillance and cityInfo.Potential > 0 then
        return Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_VALUE", cityInfo.Potential)
    end
    return Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_BASE", cityInfo.BasePotential)
end

-- City row fragments: [Civ,] City, population, +spy clause, potential. Returns
-- the leading fragment list plus the breakdown modifier entries as a separate
-- array (empty when none), so the joined label and the Alt+Up/Down section list
-- share one source and can never drift. Civ is dropped when the row sits under
-- a per-civ group (the group label already names the civ). The modifier
-- breakdown is a vanilla-potential concept; VP's security model has no
-- equivalent, so it stays empty on the VP path.
local function cityRowFragments(cityInfo, isCityState, spy, dropCiv)
    local lead = {}
    if not dropCiv then
        lead[#lead + 1] = cityInfo.CivilizationName
    end
    lead[#lead + 1] = cityInfo.Name
    lead[#lead + 1] = Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_POPULATION", cityInfo.Population)
    local spyClause = spyPresenceClause(spy)
    if spyClause ~= "" then
        lead[#lead + 1] = spyClause
    end
    lead[#lead + 1] = potentialClause(cityInfo, isCityState, spy)

    local breakdown = {}
    if not isVP and shouldShowBreakdown(cityInfo, isCityState, spy) then
        for _, entry in ipairs(potentialBreakdownEntries(cityInfo)) do
            breakdown[#breakdown + 1] = entry
        end
    end
    return lead, breakdown
end

-- City row label: lead fragments comma-joined, then the modifier breakdown as
-- one trailing detail clause. Potential is held to the end so the breakdown
-- follows it naturally; sighted players read those numbers off the
-- potential-meter tooltip and we surface the same data here since tab 2 has no
-- per-row drill anymore.
local function cityRowLabel(cityInfo, isCityState, spy, dropCiv)
    local lead, breakdown = cityRowFragments(cityInfo, isCityState, spy, dropCiv)
    if #breakdown > 0 then
        lead[#lead + 1] = Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_POTENTIAL_BREAKDOWN", table.concat(breakdown, ", "))
    end
    return table.concat(lead, ", ")
end

-- Alt+Up/Down section list for a city row: each lead fragment is its own
-- section, then each modifier breakdown entry separately, so a city with a long
-- building / wonder / policy breakdown can be walked one modifier at a time
-- instead of as the single comma-joined blob the label folds them into.
local function cityRowSections(cityInfo, isCityState, spy, dropCiv)
    local lead, breakdown = cityRowFragments(cityInfo, isCityState, spy, dropCiv)
    for _, entry in ipairs(breakdown) do
        lead[#lead + 1] = entry
    end
    return lead
end

-- City row. Eligible for View City (foreign non-city-state with established
-- surveillance, mirroring engine RefreshTheirCities lines 1289 / 1326 / 1347
-- and RefreshMyCities line 1062's ViewCityIcon:SetHide(true)) -> Choice that
-- opens the city screen on activate. Everything else is an inert Text row;
-- the engine doesn't expose a clickable view in those cases because the
-- city panel lacks spy-derived data, and we mirror that so a user pressing
-- Enter on an unviewable city doesn't get phantom feedback. dropCiv is
-- forwarded to cityRowLabel for rows nested under a per-civ group.
local function buildCityRow(cityInfo, isCityState, spies, dropCiv)
    local spy = agentInCity(cityInfo.PlayerID, cityInfo.CityID, spies)
    local key = cityInfo.PlayerID .. ":" .. cityInfo.CityID
    local label = cityRowLabel(cityInfo, isCityState, spy, dropCiv)
    local sectionsFn = function()
        return cityRowSections(cityInfo, isCityState, spy, dropCiv)
    end
    local viewable = not isCityState
        and cityInfo.PlayerID ~= Game.GetActivePlayer()
        and spy ~= nil
        and spy.EstablishedSurveillance
    if not viewable then
        return BaseMenuItems.Text({ focusKey = key, labelText = label, sectionsFn = sectionsFn })
    end
    local plot = Map.GetPlot(cityInfo.CityX, cityInfo.CityY)
    local pCity = plot and plot:GetPlotCity() or nil
    if pCity == nil then
        return BaseMenuItems.Text({ focusKey = key, labelText = label, sectionsFn = sectionsFn })
    end
    return BaseMenuItems.Choice({
        focusKey = key,
        labelText = label,
        sectionsFn = sectionsFn,
        activate = function()
            viewCity(pCity)
        end,
    })
end

local function buildCitiesTabItems()
    if Game.IsOption("GAMEOPTION_NO_ESPIONAGE") then
        return {
            BaseMenuItems.Text({ focusKey = "disabled", labelText = Text.key("TXT_KEY_CIVVACCESS_ESPIONAGE_DISABLED") }),
        }
    end
    local pPlayer = activePlayer()
    if pPlayer:GetNumSpies() == 0 then
        return {
            BaseMenuItems.Text({ focusKey = "notStarted", labelText = Text.key("TXT_KEY_ESPIONAGE_NOT_STARTED_YET") }),
        }
    end
    local activeTeam = pPlayer:GetTeam()
    local cityStatus = pPlayer:GetEspionageCityStatus()
    local spies = pPlayer:GetEspionageSpies()

    -- Split: own cities, foreign-major cities bucketed by civ (preserving
    -- engine's first-occurrence order so groups stay stable across
    -- refreshes), and city-states pooled into a single combined group.
    local yourCities = {}
    local byCiv = {}
    local civOrder = {}
    local cityStateCities = {}
    for _, v in ipairs(cityStatus) do
        local enriched = enrichCityStatus(v)
        if v.PlayerID == Game.GetActivePlayer() then
            yourCities[#yourCities + 1] = enriched
        elseif v.Team ~= activeTeam then
            local owner = Players[v.PlayerID]
            if owner:IsMinorCiv() then
                cityStateCities[#cityStateCities + 1] = enriched
            else
                local key = enriched.CivilizationNameKey
                local bucket = byCiv[key]
                if bucket == nil then
                    bucket = { civName = enriched.CivilizationName, cities = {} }
                    byCiv[key] = bucket
                    civOrder[#civOrder + 1] = key
                end
                bucket.cities[#bucket.cities + 1] = enriched
            end
        end
    end

    local items = {}
    if #yourCities > 0 then
        local yourGroupItems = {}
        for _, ci in ipairs(yourCities) do
            yourGroupItems[#yourGroupItems + 1] = buildCityRow(ci, false, spies, true)
        end
        items[#items + 1] = BaseMenuItems.Group({
            focusKey = "yourCities",
            labelText = Text.key("TXT_KEY_EO_YOUR_CITIES"),
            items = yourGroupItems,
        })
    end
    -- One drillable per foreign major civ. Group label is the civ's short
    -- description so the level-1 listing reads as Your Cities, then each
    -- foreign civ in turn, then the combined city-states group.
    for _, key in ipairs(civOrder) do
        local bucket = byCiv[key]
        local groupItems = {}
        for _, ci in ipairs(bucket.cities) do
            groupItems[#groupItems + 1] = buildCityRow(ci, false, spies, true)
        end
        items[#items + 1] = BaseMenuItems.Group({
            focusKey = key,
            labelText = bucket.civName,
            items = groupItems,
        })
    end
    if #cityStateCities > 0 then
        local csGroupItems = {}
        for _, ci in ipairs(cityStateCities) do
            csGroupItems[#csGroupItems + 1] = buildCityRow(ci, true, spies, true)
        end
        items[#items + 1] = BaseMenuItems.Group({
            focusKey = "cityStates",
            labelText = Text.key("TXT_KEY_ADVISOR_CITY_STATES_INTRO_DISPLAY"),
            items = csGroupItems,
        })
    end
    return items
end

-- ===== Tab 3: Intrigue =====

-- "Discovered by" fragment: our own spy's name for messages we found, the
-- discovering leader's name otherwise (nickname in network MP), or the unknown
-- placeholder when the discovering player no longer resolves.
local function intrigueFrom(msg)
    if msg.DiscoveringPlayer == Game.GetActivePlayer() then
        return Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_FROM_OWN", msg.SpyName or "")
    end
    local pPlayer = Players[msg.DiscoveringPlayer]
    local leader
    if pPlayer ~= nil then
        if pPlayer:GetNickName() ~= "" and Game:IsNetworkMultiPlayer() then
            leader = pPlayer:GetNickName()
        else
            leader = pPlayer:GetName()
        end
    else
        leader = Text.key("TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_FROM_UNKNOWN")
    end
    return Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_FROM_OTHER", leader)
end

local function intrigueRowLabel(msg)
    local turnText = Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_TURN", msg.Turn)
    return table.concat({ turnText, intrigueFrom(msg), msg.String or "" }, ". ")
end

-- Alt+Up/Down sections for an intrigue message: turn, then discovered-by, then
-- the message body split one section per line, so a multi-line intrigue report
-- can be reviewed a line at a time instead of as the single ". "-joined blob
-- the label folds it into.
local function intrigueRowSections(msg)
    local sections = {
        Text.format("TXT_KEY_CIVVACCESS_ESPIONAGE_INTRIGUE_TURN", msg.Turn),
        intrigueFrom(msg),
    }
    for _, line in ipairs(TextFilter.splitLines(msg.String or "")) do
        sections[#sections + 1] = line
    end
    return sections
end

local function buildIntrigueTabItems()
    if Game.IsOption("GAMEOPTION_NO_ESPIONAGE") then
        return {
            BaseMenuItems.Text({ focusKey = "disabled", labelText = Text.key("TXT_KEY_CIVVACCESS_ESPIONAGE_DISABLED") }),
        }
    end
    local pPlayer = activePlayer()
    local messages = pPlayer:GetIntrigueMessages()
    if #messages == 0 then
        return {
            BaseMenuItems.Text({ focusKey = "noIntrigue", labelText = Text.key("TXT_KEY_EO_NO_INTRIGUE_AVAILABLE") }),
        }
    end
    local items = {}
    -- GetIntrigueMessages already returns newest-first: the SDK's
    -- lGetIntrigueMessages walks m_aIntrigueNotificationMessages from
    -- size() down to 1 while writing Lua indices upward, and AddIntrigueMessage
    -- push_backs new entries, so Lua index 1 is the most recent. Iterate forward
    -- to match the engine UI's Turn-desc default.
    for _, msg in ipairs(messages) do
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = tostring(msg.Turn) .. ":" .. tostring(msg.DiscoveringPlayer) .. ":" .. tostring(msg.String),
            labelText = intrigueRowLabel(msg),
            sectionsFn = function()
                return intrigueRowSections(msg)
            end,
        })
    end
    return items
end

-- ===== Confirm subs =====

-- Yes/No confirm sub against the engine's Controls.ChooseConfirm overlay.
-- Distinct from ChooseConfirmSub which hardcodes reactivate=false on Yes
-- (correct for popups that close on commit; wrong for Espionage where the
-- screen stays open after Stage Coup / Hideout, so the underlying shell
-- needs a re-announce). Yes / No / Esc all pop with reactivate=true by
-- default so the user lands back on a freshly-announced espionage shell;
-- callers that route a button to a Network.Send commit pass
-- popReactivateOnYes / popReactivateOnNo = false so the natural pop
-- doesn't speak the pre-commit row label and the dirty re-announce that
-- follows is the only thing the user hears. Esc and No (when no onNo is
-- supplied) speak "canceled" first.
pushYesNoConfirm = function(opts)
    local subName = opts.name
    local popReactivateOnYes = opts.popReactivateOnYes
    if popReactivateOnYes == nil then
        popReactivateOnYes = true
    end
    local popReactivateOnNo = opts.popReactivateOnNo
    if popReactivateOnNo == nil then
        popReactivateOnNo = true
    end
    local sub = BaseMenu.create({
        name = subName,
        displayName = opts.displayName,
        capturesAllInput = true,
        escapePops = true,
        escapeAnnounce = Text.key("TXT_KEY_CIVVACCESS_CANCELED"),
        items = {
            BaseMenuItems.Button({
                controlName = "Yes",
                textKey = opts.yesKey or "TXT_KEY_YES_BUTTON",
                activate = function()
                    local ok, err = pcall(opts.onYes)
                    if not ok then
                        Log.error(subName .. " onYes failed: " .. tostring(err))
                    end
                    HandlerStack.removeByName(subName, popReactivateOnYes)
                end,
            }),
            BaseMenuItems.Button({
                controlName = "No",
                textKey = opts.noKey or "TXT_KEY_NO_BUTTON",
                activate = function()
                    if opts.onNo ~= nil then
                        local ok, err = pcall(opts.onNo)
                        if not ok then
                            Log.error(subName .. " onNo failed: " .. tostring(err))
                        end
                    else
                        SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_CANCELED"))
                    end
                    HandlerStack.removeByName(subName, popReactivateOnNo)
                end,
            }),
        },
    })
    sub.onDeactivate = function()
        if Controls.ChooseConfirm ~= nil then
            Controls.ChooseConfirm:SetHide(true)
        end
    end
    HandlerStack.push(sub)
end

-- Diplomat-vs-Spy fork. Engine flow (RefreshTheirCities lines 1412-1435)
-- shows a two-button picker for major-civ capitals when not at war: Yes
-- commits as Diplomat, No commits as Spy. Reuses pushYesNoConfirm with
-- onNo as a second commit (rather than the default cancel). Esc cancels
-- the picker entirely without sending.
local function pushDiplomatPicker(agentId, targetPlayerID, targetCityID, onCommitted)
    if Controls.ConfirmText ~= nil then
        Controls.ConfirmText:LocalizeAndSetText("TXT_KEY_SPY_BE_DIPLOMAT")
    end
    if Controls.ChooseConfirm ~= nil then
        Controls.ChooseConfirm:SetHide(false)
    end
    local function commit(isDiplomat)
        Network.SendMoveSpy(Game.GetActivePlayer(), agentId, targetPlayerID, targetCityID, isDiplomat)
        m_announceAfterDirty = true
        onCommitted()
    end
    pushYesNoConfirm({
        name = "EspionageOverview/DiplomatPicker",
        displayName = Text.key("TXT_KEY_SPY_BE_DIPLOMAT"),
        yesKey = "TXT_KEY_DIPLOMAT_PICKER_DIPLOMAT",
        noKey = "TXT_KEY_DIPLOMAT_PICKER_SPY",
        popReactivateOnYes = false,
        popReactivateOnNo = false,
        onYes = function()
            commit(true)
        end,
        onNo = function()
            commit(false)
        end,
    })
end

-- Hideout confirm. Engine RefreshAgents lines 333-355 shows the same
-- ChooseConfirm overlay; we reuse it and route Yes -> SendMoveSpy(..., -1, -1).
local function pushHideoutConfirm(agentId, agent, onCommitted)
    if Controls.ConfirmText ~= nil then
        Controls.ConfirmText:LocalizeAndSetText("TXT_KEY_EO_MOVE_SPY_TO_HIDEOUT_CHECK", agent.Rank, agent.Name)
    end
    if Controls.ChooseConfirm ~= nil then
        Controls.ChooseConfirm:SetHide(false)
    end
    pushYesNoConfirm({
        name = "EspionageOverview/HideoutConfirm",
        displayName = Text.format("TXT_KEY_EO_MOVE_SPY_TO_HIDEOUT_CHECK", agent.Rank, agent.Name),
        popReactivateOnYes = false,
        onYes = function()
            Network.SendMoveSpy(Game.GetActivePlayer(), agentId, -1, -1, false)
            m_announceAfterDirty = true
            onCommitted()
        end,
    })
end

-- Build the relocate picker's items. Layout matches tab 2: Hideout and
-- Cancel sit at the top, then Your Cities, then one drillable per foreign
-- major civ, then a combined City-States drillable. Eligible destinations
-- (from GetAvailableSpyRelocationCities) commit on activate; ineligible
-- cities speak as read-only Text rows so the user hears their existence,
-- not just the eligible set.
local function buildMoveSubItems(agent)
    local pPlayer = activePlayer()
    local available = pPlayer:GetAvailableSpyRelocationCities(agent.AgentID) or {}
    local availableLookup = {}
    for _, v in ipairs(available) do
        availableLookup[v.PlayerID .. ":" .. v.CityID] = true
    end
    local cityStatus = pPlayer:GetEspionageCityStatus()
    local spies = pPlayer:GetEspionageSpies()
    local activeTeam = pPlayer:GetTeam()
    local pMyTeam = Teams[Game.GetActiveTeam()]
    local items = {}

    items[#items + 1] = BaseMenuItems.Text({
        labelText = Text.key("TXT_KEY_MOVE_SPY_HIDEOUT_BUTTON"),
        onActivate = function()
            pushHideoutConfirm(agent.AgentID, agent, function()
                HandlerStack.removeByName("EspionageOverview/Move", true)
            end)
        end,
    })

    -- Per-row item builder. Civ is dropped on every move-flow row: own
    -- cities sit under Your Cities, foreign-major rows sit under a per-civ
    -- group, and city-states sit under the combined City-States group, so
    -- the group label always names the civ. Eligible -> Choice that
    -- commits via SendMoveSpy (or pushes the diplomat picker for capitals
    -- of major civs we're not at war with); ineligible -> inert Text.
    local function buildCityItem(ci, isCityState)
        local key = ci.PlayerID .. ":" .. ci.CityID
        local spy = agentInCity(ci.PlayerID, ci.CityID, spies)
        local label = cityRowLabel(ci, isCityState, spy, true)
        local sectionsFn = function()
            return cityRowSections(ci, isCityState, spy, true)
        end
        if not availableLookup[key] then
            return BaseMenuItems.Text({ labelText = label, sectionsFn = sectionsFn })
        end
        local plot = Map.GetPlot(ci.CityX, ci.CityY)
        local pCity = plot and plot:GetPlotCity() or nil
        -- The diplomat fork applies only when relocating a spy to a foreign
        -- major-civ capital we're at peace with. Own capitals reach this
        -- branch (peace-with-self trivially holds and we're a major civ),
        -- but sending yourself a diplomat is meaningless and the engine
        -- no-ops it -- skip the picker so the move commits as a regular spy.
        local needsDiplomatChoice = false
        if pCity ~= nil and pCity:IsCapital() and ci.PlayerID ~= Game.GetActivePlayer() then
            local owner = Players[ci.PlayerID]
            if not owner:IsMinorCiv() and not pMyTeam:IsAtWar(pCity:GetTeam()) then
                needsDiplomatChoice = true
            end
        end
        return BaseMenuItems.Choice({
            labelText = label,
            sectionsFn = sectionsFn,
            activate = function()
                if needsDiplomatChoice then
                    pushDiplomatPicker(agent.AgentID, ci.PlayerID, ci.CityID, function()
                        HandlerStack.removeByName("EspionageOverview/Move", true)
                    end)
                    return
                end
                Network.SendMoveSpy(Game.GetActivePlayer(), agent.AgentID, ci.PlayerID, ci.CityID, false)
                m_announceAfterDirty = true
                -- reactivate=false: the natural reactivate would speak the
                -- pre-move row label (items are baked at build time).
                -- The dirty handler's post-commit re-announce, after
                -- rebuildAllTabs, is the only speech the user hears.
                HandlerStack.removeByName("EspionageOverview/Move", false)
            end,
        })
    end

    -- Bucket cities the same way buildCitiesTabItems does so the move flow
    -- shares tab 2's drillable layout: own, per-foreign-civ in first-
    -- occurrence order, and a combined city-states pool.
    local yourCities = {}
    local byCiv = {}
    local civOrder = {}
    local cityStateCities = {}
    for _, v in ipairs(cityStatus) do
        local enriched = enrichCityStatus(v)
        if v.PlayerID == Game.GetActivePlayer() then
            yourCities[#yourCities + 1] = enriched
        elseif v.Team ~= activeTeam then
            local owner = Players[v.PlayerID]
            if owner:IsMinorCiv() then
                cityStateCities[#cityStateCities + 1] = enriched
            else
                local key = enriched.CivilizationNameKey
                local bucket = byCiv[key]
                if bucket == nil then
                    bucket = { civName = enriched.CivilizationName, cities = {} }
                    byCiv[key] = bucket
                    civOrder[#civOrder + 1] = key
                end
                bucket.cities[#bucket.cities + 1] = enriched
            end
        end
    end

    -- Track the first city group so the cursor lands on a destination
    -- list rather than on the Hideout / Cancel action buttons at the top.
    local firstGroupIdx
    if #yourCities > 0 then
        local yourGroupItems = {}
        for _, ci in ipairs(yourCities) do
            yourGroupItems[#yourGroupItems + 1] = buildCityItem(ci, false)
        end
        items[#items + 1] = BaseMenuItems.Group({
            labelText = Text.key("TXT_KEY_EO_YOUR_CITIES"),
            items = yourGroupItems,
        })
        firstGroupIdx = firstGroupIdx or #items
    end
    for _, key in ipairs(civOrder) do
        local bucket = byCiv[key]
        local groupItems = {}
        for _, ci in ipairs(bucket.cities) do
            groupItems[#groupItems + 1] = buildCityItem(ci, false)
        end
        items[#items + 1] = BaseMenuItems.Group({
            labelText = bucket.civName,
            items = groupItems,
        })
        firstGroupIdx = firstGroupIdx or #items
    end
    if #cityStateCities > 0 then
        local csGroupItems = {}
        for _, ci in ipairs(cityStateCities) do
            csGroupItems[#csGroupItems + 1] = buildCityItem(ci, true)
        end
        items[#items + 1] = BaseMenuItems.Group({
            labelText = Text.key("TXT_KEY_ADVISOR_CITY_STATES_INTRO_DISPLAY"),
            items = csGroupItems,
        })
        firstGroupIdx = firstGroupIdx or #items
    end
    return items, firstGroupIdx
end

pushMoveSub = function(agent)
    local items, initialIndex = buildMoveSubItems(agent)
    local sub = BaseMenu.create({
        name = "EspionageOverview/Move",
        displayName = Text.format(
            "TXT_KEY_CIVVACCESS_ESPIONAGE_MOVE_DISPLAY",
            Text.key(agent.Rank),
            Text.key(agent.Name)
        ),
        preamble = Text.format("TXT_KEY_MOVE_SPY_INSTRUCTIONS", agent.Rank, agent.Name),
        items = items,
        initialIndex = initialIndex,
        capturesAllInput = true,
        escapePops = true,
        escapeAnnounce = Text.key("TXT_KEY_CIVVACCESS_CANCELED"),
    })
    HandlerStack.push(sub)
end

-- ===== Module exports for tests =====

EspionageOverviewAccess.cityRowLabel = cityRowLabel
EspionageOverviewAccess.cityRowSections = cityRowSections
EspionageOverviewAccess.intrigueRowLabel = intrigueRowLabel
EspionageOverviewAccess.intrigueRowSections = intrigueRowSections

-- ===== Install =====

if type(ContextPtr) == "table" and type(ContextPtr.SetShowHideHandler) == "function" then
    local function makeTab(tabName)
        return TabbedShell.menuTab({
            tabName = tabName,
            menuSpec = {
                displayName = Text.key("TXT_KEY_EO_TITLE"),
                items = {},
            },
        })
    end
    m_agentsTab = makeTab("TXT_KEY_CIVVACCESS_ESPIONAGE_TAB_AGENTS")
    m_citiesTab = makeTab("TXT_KEY_CIVVACCESS_ESPIONAGE_TAB_CITIES")
    m_intrigueTab = makeTab("TXT_KEY_CIVVACCESS_ESPIONAGE_TAB_INTRIGUE")

    rebuildAllTabs = function()
        m_agentsTab.menu().setItems(buildAgentsTabItems())
        m_citiesTab.menu().setItems(buildCitiesTabItems())
        m_intrigueTab.menu().setItems(buildIntrigueTabItems())
    end

    -- Hand the VP action builder the shared helpers it leans on: the relocate
    -- flow, the city-view helper, the active-player / plot-city lookups, and
    -- the tab rebuild used after a mission/counterspy commit.
    if isVP then
        EspionageVP.install({
            activePlayer = activePlayer,
            plotCity = plotCity,
            viewCity = viewCity,
            pushMoveSub = pushMoveSub,
            rebuildAllTabs = rebuildAllTabs,
            -- Dismiss the overview popup so a read-only foreign screen (tech /
            -- policy), which the engine queues behind this still-open popup, can
            -- surface immediately. Same DequeuePopup viewCity uses.
            closeOverview = function()
                UIManager:DequeuePopup(ContextPtr)
            end,
        })
    end

    TabbedShell.install(ContextPtr, {
        name = "EspionageOverview",
        displayName = Text.key("TXT_KEY_EO_TITLE"),
        tabs = { m_agentsTab, m_citiesTab, m_intrigueTab },
        initialTabIndex = 1,
        priorInput = priorInput,
        priorShowHide = priorShowHide,
        onShow = function(handler)
            -- _initialized survives the hide only on a Ctrl+I pedia round
            -- trip (from a Diplomat / Trade Deals sub, which install seats us
            -- back beneath); keep the place the user opened them from.
            if not handler._initialized then
                rebuildAllTabs()
            end
        end,
    })

    -- Refresh on dirty. Engine fires this after every spy-state mutation
    -- (Move / Coup / intrigue arrival / election cycle / per-turn travel
    -- progression). Registered on every Context include rather than
    -- gated by an install-once flag because load-from-game wipes this
    -- Context's env (Architecture Gotchas in CLAUDE.md).
    Events.SerialEventEspionageScreenDirty.Add(function()
        if ContextPtr:IsHidden() then
            return
        end
        local ok, err = pcall(rebuildAllTabs)
        if not ok then
            Log.error("EspionageOverview dirty refresh failed: " .. tostring(err))
        end
        -- Post-commit re-announce. Always clear the flag so a stale set
        -- from a flow that skipped its dirty doesn't leak into the next
        -- non-commit dirty (election cycle, intrigue, travel). Only re-
        -- announce when the shell is the active handler -- when dirty
        -- fires synchronously from inside Network.Send, the commit's sub
        -- (Move / Hideout / Diplomat / Coup) is still on top and the
        -- natural pop+reactivate that follows will pick up the freshly
        -- rebuilt items on its own.
        if m_announceAfterDirty then
            m_announceAfterDirty = false
            local active = HandlerStack.active()
            if active ~= nil and active.name == "EspionageOverview" and type(active.onActivate) == "function" then
                local ok2, err2 = pcall(active.onActivate)
                if not ok2 then
                    Log.error("EspionageOverview post-commit re-announce failed: " .. tostring(err2))
                end
            end
        end
    end)
end
