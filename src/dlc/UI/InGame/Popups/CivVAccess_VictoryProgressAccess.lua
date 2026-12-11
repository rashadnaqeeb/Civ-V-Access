-- Victory Progress accessibility (F8 / Who is winning). Wraps the engine
-- VictoryProgress popup as a two-tab TabbedShell:
--
--   Score      -- BaseTable, one row per major civ ever alive. Columns are
--                 the score components the engine surfaces in the DiploList
--                 hover tooltip (DLC/Expansion2/UI/InGame/DiploList.lua):
--                 Total, Cities, Population, Land, Wonders, Tech, Future
--                 Tech, Policies, Great Works, Religion, plus Scenario1-4
--                 in a WB or supported scenario. Tech / Future Tech /
--                 Policies / Religion columns drop when their respective
--                 game options disable the system. Default order is Total
--                 descending (the vanilla F8 ranking); Enter on any header
--                 cycles sort. Civs that lost their capital append
--                 ", capital lost" to the row label so the speech mirrors
--                 vanilla's gray-out + sword overlay.
--   Victories  -- BaseMenu list. Leads with a flat turns-remaining row when
--                 the time victory is enabled (omitted when disabled), then
--                 four drillable Group items (Domination, Science,
--                 Diplomatic, Cultural). The four groups are unchanged from
--                 the prior landing page; turns remaining displaces the
--                 dropped "My Score" group, whose score components moved to
--                 the table.
--
-- Initial tab is Score. F8 toggles the popup shut from either tab,
-- matching the engine's own Data1==1 toggle behavior. Esc closes the
-- popup outright (priorInput chain).
--
-- Engine integration: ships an override of VictoryProgress.lua (verbatim
-- BNW copy + an include for this module). The engine's OnPopup, OnBack,
-- ShowHideHandler, InputHandler, and GameplaySetActivePlayer wiring stay
-- intact; TabbedShell.install layers our handler on top via priorInput /
-- priorShowHide chains.

include("CivVAccess_PopupBoot")
include("CivVAccess_TabbedShell")
include("CivVAccess_BaseTableCore")
include("CivVAccess_OverviewCivLabels")
include("CivVAccess_ScenarioRegistry")

local priorInput = InputHandler
local priorShowHide = ShowHideHandler

VictoryProgressAccess = VictoryProgressAccess or {}

-- ===== Player / team helpers ==========================================

local activePlayerId = OverviewCivLabels.activePlayerId
local activeTeamId = OverviewCivLabels.activeTeamId
local isMP = OverviewCivLabels.isMP
local playerHasMet = OverviewCivLabels.playerHasMet
local civDisplayName = OverviewCivLabels.civDisplayName

-- Strip trailing colon + whitespace so engine label strings ("Delegates you
-- Control:") concatenate cleanly into "Label, value" speech lines.
local function stripColon(s)
    if s == nil then
        return ""
    end
    return (s):gsub(":%s*$", "")
end

-- Civilopedia search string for a civ row's leader article. Nil when the
-- target has no useful pedia entry: the active player (the user's own
-- leader) and unmet civs (placeholder name, no concrete leader to look
-- up). Mirrors WhosWinningPopupAccess's hookup convention.
local function leaderPediaNameFor(pPlayer)
    if pPlayer:GetID() == activePlayerId() then
        return nil
    end
    if not playerHasMet(pPlayer) then
        return nil
    end
    return Text.key(GameInfo.Leaders[pPlayer:GetLeaderType()].Description)
end

-- Iterator over major civs that have ever been alive in the game (returns
-- (id, pPlayer) pairs). Vanilla VictoryProgress filters every list by
-- IsMinorCiv==false and IsEverAlive==true; we centralize that.
local function eachMajorEverAlive()
    local i = -1
    return function()
        while true do
            i = i + 1
            if i >= GameDefines.MAX_CIV_PLAYERS then
                return nil
            end
            local p = Players[i]
            if p ~= nil and not p:IsMinorCiv() and p:IsEverAlive() then
                return i, p
            end
        end
    end
end

-- ===== Score table =====================================================

-- Default rebuild order: Total descending. BaseTable's sort cycle starts in
-- the "no sort" state, so without this the rows would land in player-id
-- order on first open. Pre-sorting matches the vanilla F8 ranking the user
-- expects when opening the screen, and Enter on any header still overrides.
local function rebuildScoreRows()
    local rows = {}
    for _, p in eachMajorEverAlive() do
        rows[#rows + 1] = p
    end
    table.sort(rows, function(a, b)
        return b:GetScore() < a:GetScore()
    end)
    return rows
end

local function scoreRowLabel(pPlayer)
    local name = civDisplayName(pPlayer)
    if pPlayer:IsHasLostCapital() then
        return Text.format("TXT_KEY_CIVVACCESS_VP_ROW_LOST", name)
    end
    return name
end

-- Compose one column from the (header key, score accessor) pair. Every
-- column is sortable on its raw int and routes Ctrl+I to the row's leader
-- pedia (the row's identity, not the column's concept -- F8 cells only
-- read meaningfully against a specific civ).
local function scoreColumn(nameKey, scoreFn)
    return {
        name = nameKey,
        getCell = function(p)
            return tostring(scoreFn(p))
        end,
        sortKey = function(p)
            return scoreFn(p)
        end,
        pediaName = leaderPediaNameFor,
    }
end

-- ===== Host kick column (network MP only) =============================
--
-- Far-right host-action column, mirroring DiploRelationships' MP declare-war
-- column. Present only when the local player is the multiplayer host; the
-- cell offers "kick" only against a connected human who isn't the local
-- player, and activation hits Matchmaking.KickPlayer -- the same call the
-- engine's own ConfirmKick modal makes on Accept. A two-press confirm guards
-- the destructive action: the first Enter on a kick cell arms that player and
-- speaks the prompt, a second Enter on the same player commits the kick. The
-- armed target is a single slot, reset on every screen open, so arming a
-- different row (or reopening the screen) clears any prior arm.
local m_armedKickId = nil

local function noneCell()
    return Text.key("TXT_KEY_CIVVACCESS_DIPLO_NONE")
end

-- Host may kick a connected human other than themselves. Mirrors MPList's
-- allowKick = IsHost and not local and IsActiveHuman, where IsActiveHuman is
-- "connected, or a non-observer human" -- the latter catches a human whose
-- connection record briefly lags.
local function canKick(pPlayer)
    if not Game.IsNetworkMultiPlayer() or not Matchmaking.IsHost() then
        return false
    end
    local id = pPlayer:GetID()
    if id == activePlayerId() then
        return false
    end
    return Network.IsPlayerConnected(id) or (pPlayer:IsHuman() and not pPlayer:IsObserver())
end

local function kickCell(pPlayer)
    if not canKick(pPlayer) then
        return noneCell()
    end
    return Text.key("TXT_KEY_CIVVACCESS_VP_COL_KICK")
end

local function kickActivate(pPlayer)
    if not canKick(pPlayer) then
        m_armedKickId = nil
        return
    end
    local id = pPlayer:GetID()
    local name = civDisplayName(pPlayer)
    if m_armedKickId == id then
        m_armedKickId = nil
        Matchmaking.KickPlayer(id)
        SpeechPipeline.speakInterrupt(Text.format("TXT_KEY_CIVVACCESS_VP_KICK_DONE", name))
    else
        m_armedKickId = id
        SpeechPipeline.speakInterrupt(Text.format("TXT_KEY_CIVVACCESS_VP_KICK_CONFIRM", name))
    end
end

local function buildScoreColumns()
    local cols = {
        scoreColumn("TXT_KEY_CIVVACCESS_VP_COL_TOTAL", function(p)
            return p:GetScore()
        end),
        scoreColumn("TXT_KEY_VP_CITIES", function(p)
            return p:GetScoreFromCities()
        end),
        scoreColumn("TXT_KEY_VP_POPULATION", function(p)
            return p:GetScoreFromPopulation()
        end),
        scoreColumn("TXT_KEY_VP_LAND", function(p)
            return p:GetScoreFromLand()
        end),
        scoreColumn("TXT_KEY_VP_WONDERS", function(p)
            return p:GetScoreFromWonders()
        end),
    }
    -- Vox Populi adds three score components (city-state alliances, military
    -- power, and -- when the option is on -- vassals). Without them the
    -- component columns do not sum to Total under VP. Columns only exist on
    -- the CP/VP path, so the VP-only getters are never reached on vanilla.
    if Game.IsCustomModOption ~= nil then
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_CITYSTATES", function(p)
            return p:GetScoreFromMinorAllies()
        end)
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_MILITARY", function(p)
            return p:GetScoreFromMilitarySize()
        end)
    end
    if not Game.IsOption(GameOptionTypes.GAMEOPTION_NO_SCIENCE) then
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_TECH", function(p)
            return p:GetScoreFromTechs()
        end)
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_FUTURE_TECH", function(p)
            return p:GetScoreFromFutureTech()
        end)
    end
    if not Game.IsOption(GameOptionTypes.GAMEOPTION_NO_POLICIES) then
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_POLICIES", function(p)
            return p:GetScoreFromPolicies()
        end)
    end
    cols[#cols + 1] = scoreColumn("TXT_KEY_VP_GREAT_WORKS", function(p)
        return p:GetScoreFromGreatWorks()
    end)
    if not Game.IsOption(GameOptionTypes.GAMEOPTION_NO_RELIGION) then
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_RELIGION", function(p)
            return p:GetScoreFromReligion()
        end)
    end
    if Game.IsCustomModOption ~= nil and Game.IsOption(GameOptionTypes.GAMEOPTION_ENABLE_VASSALAGE) then
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_VASSALS", function(p)
            return p:GetScoreFromVassals()
        end)
    end
    -- The scenario's own score categories: the stock screen shows them for a
    -- World Builder scenario, and Conquest of the New World Deluxe's copy
    -- always.
    if ScenarioRegistry.inScenario() then
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_SCENARIO1", function(p)
            return p:GetScoreFromScenario1()
        end)
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_SCENARIO2", function(p)
            return p:GetScoreFromScenario2()
        end)
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_SCENARIO3", function(p)
            return p:GetScoreFromScenario3()
        end)
        cols[#cols + 1] = scoreColumn("TXT_KEY_VP_SCENARIO4", function(p)
            return p:GetScoreFromScenario4()
        end)
    end
    -- Far-right host action: kick, network-MP host only. Re-evaluated on each
    -- screen open (see the install onShow), so a mid-game host migration adds
    -- or drops the column correctly. Per-cell canKick re-checks live so AI /
    -- self / disconnected rows read "none".
    if Game.IsNetworkMultiPlayer() and Matchmaking.IsHost() then
        cols[#cols + 1] = {
            name = "TXT_KEY_CIVVACCESS_VP_COL_KICK",
            getCell = kickCell,
            enterAction = kickActivate,
            pediaName = leaderPediaNameFor,
        }
    end
    return cols
end

local function buildScoreTab()
    return BaseTable.create({
        tabName = "TXT_KEY_CIVVACCESS_VP_TAB_SCORE",
        columns = buildScoreColumns(),
        rebuildRows = rebuildScoreRows,
        rowLabel = scoreRowLabel,
        -- Rows re-sort by live score and drop kicked players.
        rowKey = function(pPlayer)
            return pPlayer:GetID()
        end,
    })
end

-- ===== Time line =======================================================

local function remainingTurns()
    local r = Game.GetMaxTurns() - Game.GetElapsedGameTurns()
    if r < 0 then
        r = 0
    end
    return r
end

-- ===== Domination section ==============================================

-- Domination state in one pass: who is credited with each major's original
-- capital, the leading dominator, and whether anyone has lost control of
-- their capital. Credit comes from EngineData.dominationController -- the
-- current holder on vanilla, the master / city-state ally on VP (vassal and
-- city-state-held capitals redirect up). Counting credited capitals is the
-- canonical control metric, so it absorbs VP's vassal-and-ally attribution
-- without replicating the engine's per-team aggregation. domWinner (the
-- capitals needed to win) is computed only under VP, where the leading line
-- speaks capitals remaining; vanilla speaks capitals held.
local function dominationState()
    local capitalOwner = {}
    local creditedCount = {}
    local totalCapitals = 0
    local anyoneLostControl = false

    for iPlayer = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        local p = Players[iPlayer]
        if p ~= nil and not p:IsMinorCiv() and p:IsEverAlive() then
            totalCapitals = totalCapitals + 1
            if p:IsHasLostCapital() or EngineData.vassalInfo(Teams[p:GetTeam()]).isVassal then
                anyoneLostControl = true
            end
        end
    end

    -- Credit each original capital wherever it now sits (a major or, under
    -- VP, a city-state can hold one) to the player the engine counts as its
    -- controller.
    for iHolder = 0, GameDefines.MAX_CIV_PLAYERS - 1 do
        local holder = Players[iHolder]
        if holder ~= nil and holder:IsAlive() then
            for pCity in holder:Cities() do
                if pCity:IsOriginalMajorCapital() then
                    local credited = EngineData.dominationController(pCity)
                    capitalOwner[pCity:GetOriginalOwner()] = credited
                    creditedCount[credited] = (creditedCount[credited] or 0) + 1
                end
            end
        end
    end

    -- Leading team: most credited capitals, biased toward solo conquerors
    -- (subtract team size) as the engine's own tiebreak does. A team holding
    -- only its own capital does not lead.
    local teamCredited, teamMembers, teamAPlayer = {}, {}, {}
    for iPlayer = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        local p = Players[iPlayer]
        if p ~= nil and not p:IsMinorCiv() and p:IsEverAlive() then
            local t = p:GetTeam()
            teamMembers[t] = (teamMembers[t] or 0) + 1
            teamAPlayer[t] = iPlayer
            teamCredited[t] = (teamCredited[t] or 0) + (creditedCount[iPlayer] or 0)
        end
    end
    local leadingTeam, leadingHeld, leadingMembers, leadingPlayer = -1, 0, 0, -1
    for t, credited in pairs(teamCredited) do
        if (credited - teamMembers[t]) > (leadingHeld - leadingMembers) then
            leadingTeam, leadingHeld, leadingMembers, leadingPlayer = t, credited, teamMembers[t], teamAPlayer[t]
        end
    end

    local domWinner = nil
    if Game.IsCustomModOption ~= nil then
        local pct = GameDefines.VICTORY_DOMINATION_CONTROL_PERCENT or 100
        domWinner = math.floor(totalCapitals * pct / 100)
        if domWinner > totalCapitals then
            domWinner = totalCapitals
        end
        if domWinner < 2 then
            domWinner = 2
        end
    end

    return {
        capitalOwner = capitalOwner,
        creditedCount = creditedCount,
        leadingTeam = leadingTeam,
        leadingNumCapitals = leadingHeld,
        leadingNumPlayersOnTeam = leadingMembers,
        leadingPlayer = leadingPlayer,
        anyoneLostCapital = anyoneLostControl,
        totalCapitals = totalCapitals,
        domWinner = domWinner,
    }
end

-- Leading-team summary string. Returns nil for the rare case (vanilla's
-- "weird circumstance" branch) where someone lost a capital but no team is
-- ahead -- vanilla hides the label there; we omit the row. The leading keys
-- read "needs N more capitals" under VP and "controls N capitals" on
-- vanilla, so the number is remaining-to-win under VP, held on vanilla.
local function dominationLeadingLine(state)
    if state.leadingTeam == -1 then
        if state.anyoneLostCapital then
            return nil
        end
        return Text.key("TXT_KEY_VP_DIPLO_NEW_CAPITALS_REMAINING")
    end
    local n = state.leadingNumCapitals
    if state.domWinner ~= nil then
        n = math.max(state.domWinner - state.leadingNumCapitals, 0)
    end
    if state.leadingNumPlayersOnTeam > 1 then
        return Text.format("TXT_KEY_VP_DIPLO_CAPITALS_TEAM_LEADING", state.leadingTeam + 1, n)
    end
    if state.leadingPlayer == activePlayerId() then
        return Text.format("TXT_KEY_VP_DIPLO_CAPITALS_ACTIVE_PLAYER_LEADING", n)
    end
    local pLeader = Players[state.leadingPlayer]
    local activeT = Teams[activeTeamId()]
    if pLeader:GetNickName() ~= "" and pLeader:IsHuman() then
        return Text.format("TXT_KEY_VP_DIPLO_CAPITALS_PLAYER_LEADING", pLeader:GetNickName(), n)
    end
    if not activeT:IsHasMet(pLeader:GetTeam()) then
        return Text.format("TXT_KEY_VP_DIPLO_CAPITALS_UNMET_PLAYER_LEADING", n)
    end
    return Text.format("TXT_KEY_VP_DIPLO_CAPITALS_PLAYER_LEADING", pLeader:GetName(), n)
end

-- Per-civ capital sentence. Picks one of vanilla's TT_* tooltip strings
-- based on (active-player? known? has lost capital? known dominator?)
-- combinations. The TT_* strings already read as full sentences so we use
-- them directly -- same content vanilla shows in its hover tooltip.
local function dominationCivSentence(pPlayer, dominatingPlayerId)
    local iPlayer = pPlayer:GetID()
    local hasMetSubject = playerHasMet(pPlayer)

    -- Vassalage (VP) takes precedence over the conquest sentences: a vassal
    -- physically keeps its capital, so a "controlled by the master" sentence
    -- would mislead. The seam reports no vassalage on vanilla, so this is
    -- inert there. The master is named by its team leader.
    local vinfo = EngineData.vassalInfo(Teams[pPlayer:GetTeam()])
    if vinfo.isVassal and vinfo.master ~= nil then
        local masterPlayer = Players[Teams[vinfo.master]:GetLeaderID()]
        if iPlayer == activePlayerId() then
            return Text.format("TXT_KEY_CIVVACCESS_VP_DOM_YOU_ARE_VASSAL", civDisplayName(masterPlayer))
        end
        if masterPlayer:GetID() == activePlayerId() then
            return Text.format("TXT_KEY_CIVVACCESS_VP_DOM_YOUR_VASSAL", civDisplayName(pPlayer))
        end
        return Text.format("TXT_KEY_CIVVACCESS_VP_DOM_VASSAL_OF", civDisplayName(pPlayer), civDisplayName(masterPlayer))
    end

    -- The subject's original capital wherever it now sits -- a conqueror, or
    -- under VP a city-state holding it for an ally. nil only if every copy
    -- was razed; vanilla returns "no capital" sentences in that case.
    local function findOriginalCapital()
        for iH = 0, GameDefines.MAX_CIV_PLAYERS - 1 do
            local h = Players[iH]
            if h ~= nil and h:IsAlive() then
                for pCity in h:Cities() do
                    if pCity:IsOriginalMajorCapital() and pCity:GetOriginalOwner() == iPlayer then
                        return pCity
                    end
                end
            end
        end
        return nil
    end

    if dominatingPlayerId == nil then
        if iPlayer == activePlayerId() then
            return Text.key("TXT_KEY_VP_DIPLO_TT_YOU_NO_CAPITAL")
        end
        if hasMetSubject then
            local name
            if isMP() and pPlayer:GetNickName() ~= "" then
                name = pPlayer:GetNickName()
            else
                name = pPlayer:GetName()
            end
            return Text.format("TXT_KEY_VP_DIPLO_TT_KNOWN_NO_CAPITAL", name)
        end
        return Text.key("TXT_KEY_VP_DIPLO_TT_UNKNOWN_NO_CAPITAL")
    end

    local pDominator = Players[dominatingPlayerId]
    local iDominator = pDominator:GetID()
    local dominatorMet = Teams[pDominator:GetTeam()]:IsHasMet(activeTeamId()) or isMP()

    -- Subject still holds their own original capital.
    if iPlayer == iDominator then
        if not hasMetSubject then
            return Text.key("TXT_KEY_VP_DIPLO_TT_UNMET_CONTROLS_THEIR_CAPITAL")
        end
        local capital = findOriginalCapital()
        local capName = capital ~= nil and capital:GetNameKey() or ""
        if iPlayer == activePlayerId() then
            return Text.format("TXT_KEY_VP_DIPLO_TT_YOU_CONTROL_YOUR_CAPITAL", capName)
        end
        local subjectName
        if isMP() and pPlayer:GetNickName() ~= "" then
            subjectName = pPlayer:GetNickName()
        else
            subjectName = pPlayer:GetName()
        end
        return Text.format("TXT_KEY_VP_DIPLO_TT_SOMEONE_CONTROLS_THEIR_CAPITAL", subjectName, capName)
    end

    -- Subject's original capital is held by someone else.
    local capital = findOriginalCapital()
    local capName = capital ~= nil and capital:GetNameKey() or ""
    if hasMetSubject and dominatorMet then
        if iPlayer == activePlayerId() then
            local domName
            if isMP() and pDominator:GetNickName() ~= "" then
                domName = pDominator:GetNickName()
            else
                domName = pDominator:GetName()
            end
            return Text.format("TXT_KEY_VP_DIPLO_TT_OTHER_PLAYER_CONTROLS_YOUR_CAPITAL", domName, capName)
        end
        if iDominator == activePlayerId() then
            return Text.format(
                "TXT_KEY_VP_DIPLO_TT_YOU_CONTROL_OTHER_PLAYER_CAPITAL",
                capName,
                pPlayer:GetCivilizationShortDescriptionKey()
            )
        end
        local domName
        if isMP() and pDominator:GetNickName() ~= "" then
            domName = pDominator:GetNickName()
        else
            domName = pDominator:GetName()
        end
        return Text.format(
            "TXT_KEY_VP_DIPLO_TT_OTHER_PLAYER_CONTROLS_OTHER_PLAYER_CAPITAL",
            domName,
            capName,
            pPlayer:GetCivilizationShortDescriptionKey()
        )
    end
    if hasMetSubject and not dominatorMet then
        return Text.format(
            "TXT_KEY_VP_DIPLO_TT_UNMET_PLAYER_CONTROLS_OTHER_PLAYER_CAPITAL",
            capName,
            pPlayer:GetCivilizationShortDescriptionKey()
        )
    end
    if dominatorMet then
        local domName
        if isMP() and pDominator:GetNickName() ~= "" then
            domName = pDominator:GetNickName()
        else
            domName = pDominator:GetName()
        end
        return Text.format("TXT_KEY_VP_DIPLO_TT_OTHER_PLAYER_CONTROLS_UNMET_PLAYER_CAPITAL", domName)
    end
    return Text.key("TXT_KEY_VP_DIPLO_TT_UNMET_PLAYER_CONTROLS_UNMET_PLAYER_CAPITAL")
end

-- Count of capitals held by each major civ (the post-conquest aggregate
-- vanilla doesn't surface but we sort by since the user asked for sort
-- order matching the section's metric).
local function capitalsHeldByPlayer(state, iPlayer)
    local count = 0
    for ownedBy in pairs(state.capitalOwner) do
        if state.capitalOwner[ownedBy] == iPlayer then
            count = count + 1
        end
    end
    return count
end

-- Append a "(team N)" suffix when the civ is on a multi-member team, so
-- the speech distinguishes teammates the way vanilla's grid does with the
-- "Team 1" labels under each icon.
local function appendTeamSuffix(line, pPlayer)
    local pTeam = Teams[pPlayer:GetTeam()]
    if pTeam:GetNumMembers() <= 1 then
        return line
    end
    return line .. ", " .. Text.format("TXT_KEY_CIVVACCESS_VP_TEAM_SUFFIX", pPlayer:GetTeam() + 1)
end

local function buildDominationItems()
    local sectionPedia = "TXT_KEY_VICTORY_DOMINATION_HEADING3_TITLE"
    if not PreGame.IsVictory(GameInfo.Victories["VICTORY_DOMINATION"].ID) then
        return {
            BaseMenuItems.Text({
                labelText = Text.key("TXT_KEY_VP_DOMINATION_VICTORY_DISABLED"),
                pediaName = sectionPedia,
            }),
        }
    end
    local state = dominationState()
    local items = {}
    local leading = dominationLeadingLine(state)
    if leading ~= nil and leading ~= "" then
        items[#items + 1] = BaseMenuItems.Text({ labelText = leading, pediaName = sectionPedia })
    end

    -- Sort: civs whose original capital is currently held by themselves go
    -- last (they aren't conquering anyone); among "leaders," sort by total
    -- capitals held descending. For civs whose capital is held by another
    -- player, fall through to order by player ID as a stable tiebreak.
    local rows = {}
    for id, _ in eachMajorEverAlive() do
        rows[#rows + 1] = id
    end
    table.sort(rows, function(a, b)
        local heldA = capitalsHeldByPlayer(state, a)
        local heldB = capitalsHeldByPlayer(state, b)
        if heldA ~= heldB then
            return heldA > heldB
        end
        return a < b
    end)

    for _, id in ipairs(rows) do
        local pPlayer = Players[id]
        local sentence = dominationCivSentence(pPlayer, state.capitalOwner[id])
        sentence = appendTeamSuffix(sentence, pPlayer)
        items[#items + 1] = BaseMenuItems.Text({
            labelText = sentence,
            pediaName = leaderPediaNameFor(pPlayer) or sectionPedia,
        })
    end
    return items
end

-- ===== Science section =================================================

-- Apollo prereq tech set, computed once at file-load (the dependency tree
-- doesn't change mid-game). Mirrors vanilla's recursive GetPreReqs walk.
local g_TechPreReqList = {}
local g_TechPreReqSet = {}

local function collectPrereqs(techType)
    if g_TechPreReqSet[techType] ~= nil then
        return
    end
    g_TechPreReqSet[techType] = true
    g_TechPreReqList[#g_TechPreReqList + 1] = techType
    for row in GameInfo.Technology_PrereqTechs({ TechType = techType }) do
        collectPrereqs(row.PrereqTech)
    end
end

if GameInfo.Projects ~= nil and GameInfo.Projects["PROJECT_APOLLO_PROGRAM"] ~= nil then
    collectPrereqs(GameInfo.Projects["PROJECT_APOLLO_PROGRAM"].TechPrereq)
end

local function activeTeamPrereqsResearched()
    local pTeam = Teams[activeTeamId()]
    local got = 0
    for _, t in ipairs(g_TechPreReqList) do
        local tech = GameInfo.Technologies[t]
        if tech ~= nil and pTeam:IsHasTech(tech.ID) then
            got = got + 1
        end
    end
    return got, #g_TechPreReqList
end

-- Engine project thresholds: 3 boosters, 1 cockpit, 1 stasis chamber, 1
-- engine in BNW vanilla (see XML Project_VictoryThresholds). Re-query
-- per call so a Mod altering thresholds is honored.
local function projectThreshold(typeKey)
    local row = GameInfo.Project_VictoryThresholds({ ProjectType = typeKey })()
    return row ~= nil and row.Threshold or 0
end

local function teamPartCount(pTeam, projTypeKey)
    local proj = GameInfoTypes[projTypeKey]
    if proj == nil or proj == -1 then
        return 0, 0
    end
    local threshold = projectThreshold(projTypeKey)
    local built = pTeam:GetProjectCount(proj)
    if built > threshold then
        built = threshold
    end
    return built, threshold
end

-- Array of built-spaceship-part fragments ("2 boosters", "cockpit", ...), one
-- per built component, empty when none. Booster count is always announced as
-- a number; cockpit / chamber / engine are present-or-absent (their threshold
-- is 1 in vanilla so a count word would be redundant). The shared source for
-- the comma-joined summary and the per-part Alt+Up/Down section list.
local function partsBuiltList(pTeam)
    local parts = {}
    local boosters = teamPartCount(pTeam, "PROJECT_SS_BOOSTER")
    if boosters > 0 then
        parts[#parts + 1] = Text.formatPlural("TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_BOOSTERS", boosters, boosters)
    end
    local cockpit = teamPartCount(pTeam, "PROJECT_SS_COCKPIT")
    if cockpit > 0 then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_COCKPIT")
    end
    local chamber = teamPartCount(pTeam, "PROJECT_SS_STASIS_CHAMBER")
    if chamber > 0 then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_CHAMBER")
    end
    local engine = teamPartCount(pTeam, "PROJECT_SS_ENGINE")
    if engine > 0 then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_VP_SCIENCE_PART_ENGINE")
    end
    return parts
end

-- Comma-joined list of built parts ("2 boosters, cockpit"), or nil if none.
local function partsBuiltSummary(pTeam)
    local parts = partsBuiltList(pTeam)
    if #parts == 0 then
        return nil
    end
    return table.concat(parts, ", ")
end

-- Returns (apolloBuilt, totalParts) for sort comparison. totalParts counts
-- threshold-clamped parts (so a hypothetical mod allowing extras doesn't
-- make a player out-rank a fully-built spaceship just by spamming).
-- Each teamPartCount call returns (built, threshold); we want only built,
-- so capture into a named local instead of relying on Lua's implicit
-- multi-return truncation in an arithmetic context.
local function teamApolloAndParts(pTeam)
    local apolloProj = GameInfoTypes["PROJECT_APOLLO_PROGRAM"]
    local apolloBuilt = apolloProj ~= nil and apolloProj ~= -1 and pTeam:GetProjectCount(apolloProj) >= 1
    local boosters = teamPartCount(pTeam, "PROJECT_SS_BOOSTER")
    local cockpit = teamPartCount(pTeam, "PROJECT_SS_COCKPIT")
    local chamber = teamPartCount(pTeam, "PROJECT_SS_STASIS_CHAMBER")
    local engine = teamPartCount(pTeam, "PROJECT_SS_ENGINE")
    return apolloBuilt, boosters + cockpit + chamber + engine
end

local function scienceCivLine(pPlayer)
    local pTeam = Teams[pPlayer:GetTeam()]
    local apollo, _ = teamApolloAndParts(pTeam)
    local name = civDisplayName(pPlayer)
    if not apollo then
        return Text.format("TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_NO_APOLLO", name)
    end
    local parts = partsBuiltSummary(pTeam)
    if parts == nil then
        return Text.format("TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_APOLLO_BARE", name)
    end
    return Text.format("TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_APOLLO_PARTS", name, parts)
end

-- Alt+Up/Down sections for a science per-civ row. Only the Apollo-plus-parts
-- form is multi-fragment, so it splits into the civ name then each built part
-- on its own section, letting the user walk a long parts list one component at
-- a time. The no-Apollo and bare-Apollo forms are single short lines, so they
-- return nil and the reviewer falls back to the spoken string verbatim.
local function scienceCivSections(pPlayer)
    local pTeam = Teams[pPlayer:GetTeam()]
    local apollo = teamApolloAndParts(pTeam)
    if not apollo then
        return nil
    end
    local parts = partsBuiltList(pTeam)
    if #parts == 0 then
        return nil
    end
    local sections = { civDisplayName(pPlayer) }
    for _, part in ipairs(parts) do
        sections[#sections + 1] = part
    end
    return sections
end

local function buildScienceItems()
    local sectionPedia = "TXT_KEY_VICTORY_SCIENCE_HEADING3_TITLE"
    if not PreGame.IsVictory(GameInfo.Victories["VICTORY_SPACE_RACE"].ID) then
        return {
            BaseMenuItems.Text({
                labelText = Text.key("TXT_KEY_VP_SCIENCE_VICTORY_DISABLED"),
                pediaName = sectionPedia,
            }),
        }
    end

    local items = {}

    -- Active team's progress: mirrors vanilla's main panel. Pre-Apollo
    -- shows prereq fraction; post-Apollo shows the parts list (we omit
    -- a "no parts" line there since it duplicates the per-civ row that
    -- follows for the active player anyway).
    local pTeam = Teams[activeTeamId()]
    local apolloProj = GameInfoTypes["PROJECT_APOLLO_PROGRAM"]
    if apolloProj ~= nil and apolloProj ~= -1 then
        if pTeam:GetProjectCount(apolloProj) >= 1 then
            local parts = partsBuiltSummary(pTeam)
            if parts == nil then
                items[#items + 1] = BaseMenuItems.Text({
                    labelText = Text.key("TXT_KEY_CIVVACCESS_VP_SCIENCE_ROW_APOLLO_BARE_SELF"),
                    pediaName = sectionPedia,
                })
            else
                items[#items + 1] = BaseMenuItems.Text({
                    labelText = Text.format("TXT_KEY_CIVVACCESS_VP_SCIENCE_SELF_PARTS", parts),
                    pediaName = sectionPedia,
                })
            end
        else
            local got, total = activeTeamPrereqsResearched()
            items[#items + 1] = BaseMenuItems.Text({
                labelText = Text.formatPlural("TXT_KEY_CIVVACCESS_VP_SCIENCE_PREREQ_PROGRESS", total, got, total),
                pediaName = sectionPedia,
            })
        end

        -- Count of teams that have built Apollo. Mirrors vanilla's
        -- TXT_KEY_VP_DIPLO_PROJECT_PLAYERS_COMPLETE line under the icon.
        local numApollo = 0
        for _, v in pairs(Teams) do
            if v.GetProjectCount and v:GetProjectCount(apolloProj) >= 1 then
                numApollo = numApollo + 1
            end
        end
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.format(
                "TXT_KEY_VP_DIPLO_PROJECT_PLAYERS_COMPLETE",
                numApollo,
                "TXT_KEY_PROJECT_APOLLO_PROGRAM"
            ),
            pediaName = sectionPedia,
        })
    end

    -- Per-civ rows sorted by Apollo first, then parts count, then player ID
    -- as stable tiebreak. Mirrors vanilla CompareSpaceRace.
    local rows = {}
    for id, _ in eachMajorEverAlive() do
        rows[#rows + 1] = id
    end
    table.sort(rows, function(a, b)
        local apolloA, partsA = teamApolloAndParts(Teams[Players[a]:GetTeam()])
        local apolloB, partsB = teamApolloAndParts(Teams[Players[b]:GetTeam()])
        if apolloA ~= apolloB then
            return apolloA
        end
        if partsA ~= partsB then
            return partsA > partsB
        end
        return a < b
    end)
    for _, id in ipairs(rows) do
        local pPlayer = Players[id]
        items[#items + 1] = BaseMenuItems.Text({
            labelText = scienceCivLine(pPlayer),
            pediaName = leaderPediaNameFor(pPlayer) or sectionPedia,
            sectionsFn = function()
                return scienceCivSections(pPlayer)
            end,
        })
    end

    return items
end

-- ===== Diplomatic section ==============================================

local function buildDiplomaticItems()
    local sectionPedia = "TXT_KEY_VICTORY_DIPLOMATIC_HEADING3_TITLE"
    local victoryInfo = GameInfo.Victories["VICTORY_DIPLOMATIC"]
    if victoryInfo == nil or not PreGame.IsVictory(victoryInfo.ID) then
        return {
            BaseMenuItems.Text({
                labelText = Text.key("TXT_KEY_VP_DIPLO_VICTORY_DISABLED"),
                pediaName = sectionPedia,
            }),
        }
    end

    -- Already won? Vanilla collapses to a single line.
    if Game.GetVictory() == victoryInfo.ID then
        local pTeam = Teams[Game.GetWinner()]
        local pLeader = Players[pTeam:GetLeaderID()]
        local name
        if isMP() and pLeader:GetNickName() ~= "" and pLeader:IsHuman() then
            name = pLeader:GetNickName()
        else
            name = Text.key(pLeader:GetNameKey())
        end
        return {
            BaseMenuItems.Text({
                labelText = Text.format("TXT_KEY_VP_DIPLO_SOMEONE_WON", name),
                pediaName = leaderPediaNameFor(pLeader) or sectionPedia,
            }),
        }
    end

    -- Three states with distinct speech, diverging from vanilla which
    -- conflates the first two and shows "0 of 12 delegates" against a
    -- mechanic that doesn't yet exist:
    --   1. No League exists -> just the inactive line. Voting hasn't
    --      started, so delegate counts would be misleading noise.
    --   2. League exists, UN not active -> inactive line + delegates,
    --      since voting is live in the World Congress phase even though
    --      the UN-specific World Leader proposal isn't unlocked yet.
    --   3. UN active -> active line + turns until next victory session
    --      + delegates.
    local items = {}
    local pLeague = nil
    if Game.GetNumActiveLeagues() > 0 then
        pLeague = Game.GetActiveLeague()
    end

    if pLeague == nil then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.key("TXT_KEY_VP_DIPLO_UN_INACTIVE"),
            pediaName = sectionPedia,
        })
        return items
    end

    if Game.IsUnitedNationsActive() then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.key("TXT_KEY_VP_DIPLO_UN_ACTIVE"),
            pediaName = sectionPedia,
        })
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.format(
                "TXT_KEY_CIVVACCESS_VP_LABEL_VALUE",
                stripColon(Text.key("TXT_KEY_VP_DIPLO_TURNS_UNTIL_SESSION")),
                pLeague:GetTurnsUntilVictorySession()
            ),
            pediaName = sectionPedia,
        })
    else
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.key("TXT_KEY_VP_DIPLO_UN_INACTIVE"),
            pediaName = sectionPedia,
        })
    end

    items[#items + 1] = BaseMenuItems.Text({
        labelText = Text.format(
            "TXT_KEY_CIVVACCESS_VP_LABEL_VALUE",
            stripColon(Text.key("TXT_KEY_VP_DIPLO_DELEGATES_CONTROLLED")),
            pLeague:CalculateStartingVotesForMember(activePlayerId())
        ),
        pediaName = sectionPedia,
    })
    items[#items + 1] = BaseMenuItems.Text({
        labelText = Text.format(
            "TXT_KEY_CIVVACCESS_VP_LABEL_VALUE",
            stripColon(Text.key("TXT_KEY_VP_DIPLO_DELEGATES_NEEDED")),
            Game.GetVotesNeededForDiploVictory()
        ),
        pediaName = sectionPedia,
    })

    return items
end

-- ===== Cultural section ================================================

local function influencePercentOf(otherPlayerId)
    local p = Players[activePlayerId()]
    local other = Players[otherPlayerId]
    local culture = other:GetJONSCultureEverGenerated()
    if culture <= 0 then
        return 0
    end
    return (p:GetInfluenceOn(otherPlayerId) / culture) * 100
end

-- Public-opinion status line (VP only): the active player's opinion under
-- their adopted ideology, carrying the cultural-victory framing VP's screen
-- shows (the _VC string variants). Returns nil pre-ideology, and on vanilla
-- where this screen surfaces neither the opinion nor those keys.
local function publicOpinionLine()
    if Game.IsCustomModOption == nil then
        return nil
    end
    local pActive = Players[activePlayerId()]
    if pActive:GetLateGamePolicyTree() == PolicyBranchTypes.NO_POLICY_BRANCH_TYPE then
        return nil
    end
    local op = pActive:GetPublicOpinionType()
    local key = "TXT_KEY_CO_PUBLIC_OPINION_UNKNOWN_VC"
    if op == PublicOpinionTypes.PUBLIC_OPINION_CONTENT then
        key = "TXT_KEY_CO_PUBLIC_OPINION_CONTENT_VC"
    elseif op == PublicOpinionTypes.PUBLIC_OPINION_DISSIDENTS then
        key = "TXT_KEY_CO_PUBLIC_OPINION_DISSIDENTS_VC"
    elseif op == PublicOpinionTypes.PUBLIC_OPINION_CIVIL_RESISTANCE then
        key = "TXT_KEY_CO_PUBLIC_OPINION_CIVIL_RESISTANCE_VC"
    elseif op == PublicOpinionTypes.PUBLIC_OPINION_REVOLUTIONARY_WAVE then
        key = "TXT_KEY_CO_PUBLIC_OPINION_REVOLUTIONARY_WAVE_VC"
    end
    return Text.key(key)
end

local function buildCulturalItems()
    local sectionPedia = "TXT_KEY_VICTORY_CULTURAL_HEADING3_TITLE"
    local cultureVictory = GameInfo.Victories["VICTORY_CULTURAL"]
    if cultureVictory == nil or not PreGame.IsVictory(cultureVictory.ID) then
        return {
            BaseMenuItems.Text({
                labelText = Text.key("TXT_KEY_VP_CULTURE_VICTORY_DISABLED"),
                pediaName = sectionPedia,
            }),
        }
    end

    -- Vanilla's cultural grid excludes the active player (you don't influence
    -- yourself). Sort the rest by influence percent descending so the closest-
    -- to-Influential opponents are first.
    local rows = {}
    for id, _ in eachMajorEverAlive() do
        if id ~= activePlayerId() then
            rows[#rows + 1] = id
        end
    end
    table.sort(rows, function(a, b)
        return influencePercentOf(a) > influencePercentOf(b)
    end)

    local items = {}
    -- Lead with the active player's public opinion under their ideology
    -- (VP), then the per-civ influence rows.
    local opinion = publicOpinionLine()
    if opinion ~= nil then
        items[#items + 1] = BaseMenuItems.Text({ labelText = opinion, pediaName = sectionPedia })
    end
    for _, id in ipairs(rows) do
        local pOther = Players[id]
        local pct = influencePercentOf(id)
        local key
        if playerHasMet(pOther) then
            key = "TXT_KEY_VP_CULTURE_INFLUENCE"
        else
            key = "TXT_KEY_VP_CULTURE_INFLUENCE_UNMET"
        end
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.format(key, pct, pOther:GetCivilizationShortDescriptionKey()),
            pediaName = leaderPediaNameFor(pOther) or sectionPedia,
        })
    end
    return items
end

-- ===== Victories tab ===================================================

-- pediaKey routes Ctrl+I to the section's matching Civilopedia concept
-- article. The text-key form is what searchableTextKeyList is indexed by
-- (CivilopediaScreen.lua:283 indexes Concepts by Description).
local function sectionGroup(buttonKey, builder, pediaKey)
    return BaseMenuItems.Group({
        labelText = Text.key(buttonKey),
        cached = false,
        itemsFn = builder,
        pediaName = pediaKey,
    })
end

local function buildVictoriesItems()
    local items = {}
    -- Turns remaining leads the tab when the time victory is enabled. When
    -- disabled, the row is omitted -- the lack of a turns line is the
    -- indicator, and "Time Victory Disabled" as a standalone row was no
    -- richer than absence.
    if PreGame.IsVictory(GameInfo.Victories["VICTORY_TIME"].ID) then
        items[#items + 1] = BaseMenuItems.Text({
            labelFn = function()
                return Text.format(
                    "TXT_KEY_CIVVACCESS_VP_LABEL_VALUE",
                    stripColon(Text.key("TXT_KEY_VP_TURNS")),
                    remainingTurns()
                )
            end,
            pediaName = "TXT_KEY_SCORE_TIMETOVICTORY_HEADING2_TITLE",
        })
    end
    items[#items + 1] = sectionGroup(
        "TXT_KEY_CIVVACCESS_VP_BUTTON_DOMINATION",
        buildDominationItems,
        "TXT_KEY_VICTORY_DOMINATION_HEADING3_TITLE"
    )
    items[#items + 1] = sectionGroup(
        "TXT_KEY_CIVVACCESS_VP_BUTTON_SCIENCE",
        buildScienceItems,
        "TXT_KEY_VICTORY_SCIENCE_HEADING3_TITLE"
    )
    items[#items + 1] = sectionGroup(
        "TXT_KEY_CIVVACCESS_VP_BUTTON_DIPLOMATIC",
        buildDiplomaticItems,
        "TXT_KEY_VICTORY_DIPLOMATIC_HEADING3_TITLE"
    )
    items[#items + 1] = sectionGroup(
        "TXT_KEY_CIVVACCESS_VP_BUTTON_CULTURAL",
        buildCulturalItems,
        "TXT_KEY_VICTORY_CULTURAL_HEADING3_TITLE"
    )
    return items
end

-- Hoisted so the install onShow can call setItems(buildVictoriesItems()) on
-- each screen open and refresh per-section state (turns remaining, capital
-- ownership, league activity, influence percents).
local m_victoriesTab

local function buildVictoriesTab()
    m_victoriesTab = TabbedShell.menuTab({
        tabName = "TXT_KEY_CIVVACCESS_VP_TAB_VICTORIES",
        menuSpec = {
            displayName = Text.key("TXT_KEY_CIVVACCESS_VP_TAB_VICTORIES"),
            items = buildVictoriesItems(),
        },
    })
    return m_victoriesTab
end

-- ===== Module exports for tests ========================================

VictoryProgressAccess.scoreRowLabel = scoreRowLabel
VictoryProgressAccess.buildScoreColumns = buildScoreColumns
VictoryProgressAccess.canKick = canKick
VictoryProgressAccess.kickActivate = kickActivate
VictoryProgressAccess.resetKickArm = function()
    m_armedKickId = nil
end
VictoryProgressAccess.rebuildScoreRows = rebuildScoreRows
VictoryProgressAccess.civDisplayName = civDisplayName
VictoryProgressAccess.dominationState = dominationState
VictoryProgressAccess.dominationLeadingLine = dominationLeadingLine
VictoryProgressAccess.dominationCivSentence = dominationCivSentence
VictoryProgressAccess.partsBuiltSummary = partsBuiltSummary
VictoryProgressAccess.partsBuiltList = partsBuiltList
VictoryProgressAccess.scienceCivLine = scienceCivLine
VictoryProgressAccess.scienceCivSections = scienceCivSections
VictoryProgressAccess.influencePercentOf = influencePercentOf
VictoryProgressAccess.remainingTurns = remainingTurns
VictoryProgressAccess.buildVictoriesItems = buildVictoriesItems
VictoryProgressAccess.stripColon = stripColon

-- ===== Install =========================================================

if type(ContextPtr) == "table" and type(ContextPtr.SetShowHideHandler) == "function" then
    local scoreTab = buildScoreTab()
    local victoriesTab = buildVictoriesTab()

    -- F8 toggles the screen shut while open, matching the engine's own
    -- Data1==1 toggle behavior. Append to each tab's bindings so the chord
    -- works regardless of which tab the cursor is on. Shell-level binding
    -- isn't exposed; per-tab is the documented extension point and matches
    -- the F6 / TechTree pattern.
    local function toggleClose()
        UIManager:DequeuePopup(ContextPtr)
    end
    local f8Binding = {
        key = Keys.VK_F8,
        mods = 0,
        help = {
            keyLabel = "TXT_KEY_CIVVACCESS_FKEY_HELP_KEY_F8",
            description = "TXT_KEY_CIVVACCESS_HELP_DESC_CLOSE",
        },
        fn = toggleClose,
    }
    scoreTab.bindings[#scoreTab.bindings + 1] = f8Binding
    victoriesTab.bindings[#victoriesTab.bindings + 1] = f8Binding

    TabbedShell.install(ContextPtr, {
        name = "VictoryProgress",
        displayName = Text.key("TXT_KEY_VP_TITLE"),
        tabs = { scoreTab, victoriesTab },
        initialTabIndex = 1,
        priorInput = priorInput,
        priorShowHide = priorShowHide,
        -- Refresh tab 2 menu items on every open. Per-section content
        -- (turns remaining, capital ownership, league state, influence
        -- percents) updates between turns; without this rebuild each open
        -- the items would freeze at install state. Tab 1 (BaseTable) self-
        -- refreshes via rebuildRows on every nav event.
        onShow = function(handler)
            -- Clear any armed kick so a stale first-press from a prior open
            -- can never commit on the next Enter.
            m_armedKickId = nil
            -- Re-evaluate the host-only kick column each open so a mid-game
            -- host migration is reflected without waiting for a Context reload.
            scoreTab.refreshColumns(buildScoreColumns())
            -- _initialized survives the hide only on a Ctrl+I pedia round
            -- trip; rebuilding then would collapse a drill-in to the
            -- section heading.
            if m_victoriesTab ~= nil and not handler._initialized then
                m_victoriesTab.menu().setItems(buildVictoriesItems())
            end
        end,
    })
end
