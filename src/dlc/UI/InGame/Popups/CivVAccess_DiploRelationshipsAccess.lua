-- DiploRelationships accessibility. The Relations tab of DiploOverview is
-- our seat for the F4 Diplomatic Overview's two-table view of met civs.
-- Visually the sighted screen renders Relations on its own panel and
-- Global Politics on a separate panel; the access mod folds Global into
-- the Majors table here so all data about a major civ is reachable from
-- one row.
--
--   Majors  BaseTable. One row per met major civ. Columns left to right:
--           Your relationship (stance + active treaties), Foreign
--           relations (their third-party state), Gold, Resources, Era,
--           Policies, Wonders, Score. Row label: leader-of-civ + team
--           suffix + pending-deal phrase only when one exists. Enter on
--           any data cell opens trade.
--
--   Minors  BaseTable. One row per met city-state. Columns left to right:
--           Relationship (bonuses currently flowing), Trait and
--           personality, Influence, Allied with, Contender (VP only),
--           Protected by, Quests, Nearby resources. Row label: CS name + engine status text +
--           bullyable suffix when not implied by status. Enter on any
--           data cell opens BUTTONPOPUP_CITY_STATE_DIPLO.
--
-- Exports column is intentionally absent: Mercantile unique luxuries get
-- placed on the city plot via setResourceType (CvMinorCivAI.cpp:2427),
-- so the nearby-resources scan picks them up; for non-Mercantile CS,
-- exports is just nearby gated by Friends / Allies status, with no
-- distinct content.
--
-- Tab cycling within the shell flips between Majors and Minors without a
-- sighted-tab change (both tabs visually live on Relations). When the
-- shell would wrap forward off Minors or backward off Majors, the
-- onCycleEdge hook fires showDeals, which hides this Context and shows
-- the Deals Context. Coming back from Deals, the bridge stages
-- relationsLanding so the shell lands on the right tab (Majors when
-- arriving via forward Tab from Deals, Minors when arriving via
-- Shift+Tab) -- onShow consumes the flag.
--
-- Sighted Global Politics tab is no longer surfaced in our cycle; its
-- data folds into Majors columns. CivVAccess_DiploGlobalRelationshipsAccess
-- is reduced to a minimal bridge that routes Tab back to Relations if a
-- sighted user navigates the underlying panel.

include("CivVAccess_PopupBoot")
include("CivVAccess_TabbedShell")
include("CivVAccess_BaseTableCore")
include("CivVAccess_DiploCommon")

local priorInput = InputHandler
local priorShowHide = ShowHideHandler

-- ===== Shared helpers =================================================

local function metMajors(iUs, pUsTeam)
    local out = {}
    for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        local p = Players[i]
        if i ~= iUs and p:IsAlive() and pUsTeam:IsHasMet(p:GetTeam()) then
            out[#out + 1] = i
        end
    end
    return out
end

local function metMinors(iUs, pUsTeam)
    local out = {}
    for i = GameDefines.MAX_MAJOR_CIVS, GameDefines.MAX_CIV_PLAYERS - 1 do
        local p = Players[i]
        if p ~= nil and p:IsAlive() and pUsTeam:IsHasMet(p:GetTeam()) then
            out[#out + 1] = i
        end
    end
    return out
end

local function noneCell()
    return Text.key("TXT_KEY_CIVVACCESS_DIPLO_NONE")
end

-- ===== Major civ helpers ==============================================

-- Pending-deal fragment. Outgoing dominates incoming for the player's
-- attention; the engine surfaces both via UI.ProposedDealExists.
local function pendingDealPhrase(iUs, iOther)
    if UI.ProposedDealExists(iUs, iOther) then
        return Text.key("TXT_KEY_CIVVACCESS_DIPLO_PROPOSAL_OUTGOING")
    end
    if UI.ProposedDealExists(iOther, iUs) then
        return Text.key("TXT_KEY_CIVVACCESS_DIPLO_PROPOSAL_INCOMING")
    end
    return nil
end

-- Teammate-research phrase. Same-team civs don't have war / denounce /
-- approach state with us, so the row's state slot reads as their current
-- research instead. Mirrors base DiploList.lua:341-348.
local function teammateResearch(pOther)
    if Game.IsOption(GameOptionTypes.GAMEOPTION_NO_SCIENCE) then
        return nil
    end
    local tech = pOther:GetCurrentResearch()
    if tech == -1 or GameInfo.Technologies[tech] == nil then
        return nil
    end
    return Text.format("TXT_KEY_CIVVACCESS_DIPLO_RESEARCHING", Text.key(GameInfo.Technologies[tech].Description))
end

-- Stance phrase: war / they-denouncing / liberated / we-denounced /
-- backstabbed branch first; falls through to the AI's approach guess
-- which the base UI computes but never displays (statusString is
-- assigned and dropped). On a same-team civ the slot reads as their
-- current research.
local function stancePhrase(iUs, pUs, pUsTeam, iOther, pOther)
    if pOther:GetTeam() == pUs:GetTeam() then
        return teammateResearch(pOther)
    end
    if pUsTeam:IsAtWar(pOther:GetTeam()) then
        return Text.key("TXT_KEY_DIPLO_MAJOR_CIV_DIPLO_STATE_WAR")
    end
    if pUs:IsDenouncedPlayer(iOther) then
        if pOther:IsFriendDenouncedUs(iUs) or pOther:IsFriendDeclaredWarOnUs(iUs) then
            return Text.key("TXT_KEY_DIPLO_YOU_HAVE_BACKSTABBED")
        end
        return Text.key("TXT_KEY_DIPLO_YOU_HAVE_DENOUNCED")
    end
    if pOther:IsDenouncingPlayer(iUs) then
        return Text.key("TXT_KEY_DIPLO_MAJOR_CIV_DIPLO_STATE_DENOUNCING")
    end
    if pOther:WasResurrectedThisTurnBy(iUs) then
        return Text.key("TXT_KEY_DIPLO_MAJOR_CIV_DIPLO_STATE_LIBERATED")
    end
    local approach = pUs:GetApproachTowardsUsGuess(iOther)
    local key
    if approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_WAR then
        key = "TXT_KEY_WAR_CAPS"
    elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_HOSTILE then
        key = "TXT_KEY_DIPLO_MAJOR_CIV_DIPLO_STATE_HOSTILE"
    elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_GUARDED then
        key = "TXT_KEY_DIPLO_MAJOR_CIV_DIPLO_STATE_GUARDED"
    elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_AFRAID then
        key = "TXT_KEY_DIPLO_MAJOR_CIV_DIPLO_STATE_AFRAID"
    elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_FRIENDLY then
        key = "TXT_KEY_DIPLO_MAJOR_CIV_DIPLO_STATE_FRIENDLY"
    elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_NEUTRAL then
        key = "TXT_KEY_DIPLO_MAJOR_CIV_DIPLO_STATE_NEUTRAL"
    end
    return key and Text.key(key) or nil
end

-- Row label: leader name (or nickname for human in MP, mirroring base) +
-- civ short name + team suffix when team has multiple members + pending-
-- deal phrase only when one exists. Stance lives in the Your-relationship
-- cell where the user navigates to read it together with active treaties.
local function majorRowLabel(iOther)
    local iUs = Game.GetActivePlayer()
    local pOther = Players[iOther]
    local pOtherTeam = Teams[pOther:GetTeam()]

    local civName = Text.key(GameInfo.Civilizations[pOther:GetCivilizationType()].ShortDescription)
    local nameLine
    if pOther:IsHuman() and pOther:GetNickName() ~= "" then
        nameLine = Text.format("TXT_KEY_CIVVACCESS_DIPLO_LEADER_OF_CIV", pOther:GetNickName(), civName)
    else
        nameLine = Text.format("TXT_KEY_CIVVACCESS_DIPLO_LEADER_OF_CIV", pOther:GetName(), civName)
    end

    local parts = { nameLine }
    if pOtherTeam:GetNumMembers() > 1 then
        parts[#parts + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_TEAM", pOtherTeam:GetID() + 1)
    end
    parts[#parts + 1] = pendingDealPhrase(iUs, iOther)
    return Text.joinNonEmpty(parts)
end

-- Active treaty fragments for the Your-relationship cell. Returns a list
-- (possibly empty) so the caller can prepend the stance word and join.
-- Mirrors today's relationshipStrings + the trade-agreement-available
-- branch from tradeFragments.
local function treatyFragments(iOther)
    local iUs = Game.GetActivePlayer()
    local pUs = Players[iUs]
    local pUsTeam = Teams[pUs:GetTeam()]
    local pOther = Players[iOther]
    local pOtherTeam = Teams[pOther:GetTeam()]
    local out = {}

    local embassyInTheirCapital = pUsTeam:HasEmbassyAtTeam(pOther:GetTeam())
    local embassyInOurCapital = pOtherTeam:HasEmbassyAtTeam(pUs:GetTeam())
    if embassyInOurCapital and embassyInTheirCapital then
        out[#out + 1] = Text.key("TXT_KEY_DIPLO_RELATION_EMBASSY_SHARED")
    elseif embassyInOurCapital then
        out[#out + 1] = Text.key("TXT_KEY_DIPLO_RELATION_EMBASSY_YOUR")
    elseif embassyInTheirCapital then
        out[#out + 1] = Text.key("TXT_KEY_DIPLO_RELATION_EMBASSY_THEIR")
    end

    local theirBordersOpenToUs = pOtherTeam:IsAllowsOpenBordersToTeam(pUs:GetTeam())
    local ourBordersOpenToThem = pUsTeam:IsAllowsOpenBordersToTeam(pOther:GetTeam())
    if theirBordersOpenToUs and ourBordersOpenToThem then
        out[#out + 1] = Text.key("TXT_KEY_DIPLO_RELATION_OPEN_BORDERS_SHARED")
    elseif ourBordersOpenToThem then
        out[#out + 1] = Text.key("TXT_KEY_DIPLO_RELATION_OPEN_BORDERS_YOUR")
    elseif theirBordersOpenToUs then
        out[#out + 1] = Text.key("TXT_KEY_DIPLO_RELATION_OPEN_BORDERS_THEIR")
    end

    if pUsTeam:IsDefensivePact(pOther:GetTeam()) then
        out[#out + 1] = Text.key("TXT_KEY_DIPLO_DEF_PACT")
    end
    if pUsTeam:IsHasResearchAgreement(pOther:GetTeam()) then
        out[#out + 1] = Text.key("TXT_KEY_DIPLO_RESCH_AGREEMENT")
    end

    return out
end

-- Valence buckets for opinion modifiers, strongest bonus to strongest
-- penalty. GetOpinionTable returns each modifier already wrapped in a
-- [COLOR_*] tag keyed on the modifier's hidden score (the only
-- positive/negative signal the engine exposes; CvLuaPlayer.cpp
-- lGetOpinionTable), so we bucket on that tag and label each section
-- accordingly. The raw score never reaches Lua, so the colour tiers are
-- the finest granularity recoverable. The engine inverts sign against
-- valence: a positive-text tag is a relationship bonus, a negative one a
-- penalty. VP emits nine tiers (it adds the intense and moderate cuts);
-- vanilla emits only five of these colours (full positive/negative, fading
-- positive/negative, grey), which map to the same labels they always had,
-- so vanilla speech is unchanged. The intense and moderate labels only
-- surface under VP.
local OPINION_BUCKETS = {
    { color = "COLOR_INTENSE_POSITIVE_TEXT", label = "TXT_KEY_CIVVACCESS_DIPLO_OPINION_EXTREMELY_PLEASED" },
    { color = "COLOR_POSITIVE_TEXT", label = "TXT_KEY_CIVVACCESS_DIPLO_OPINION_VERY_PLEASED" },
    { color = "COLOR_MODERATE_POSITIVE_TEXT", label = "TXT_KEY_CIVVACCESS_DIPLO_OPINION_MODERATELY_PLEASED" },
    { color = "COLOR_FADING_POSITIVE_TEXT", label = "TXT_KEY_CIVVACCESS_DIPLO_OPINION_PLEASED" },
    { color = "COLOR_GREY", label = "TXT_KEY_CIVVACCESS_DIPLO_OPINION_NEUTRAL" },
    { color = "COLOR_FADING_NEGATIVE_TEXT", label = "TXT_KEY_CIVVACCESS_DIPLO_OPINION_DISPLEASED" },
    { color = "COLOR_MODERATE_NEGATIVE_TEXT", label = "TXT_KEY_CIVVACCESS_DIPLO_OPINION_MODERATELY_DISPLEASED" },
    { color = "COLOR_NEGATIVE_TEXT", label = "TXT_KEY_CIVVACCESS_DIPLO_OPINION_VERY_DISPLEASED" },
    { color = "COLOR_INTENSE_NEGATIVE_TEXT", label = "TXT_KEY_CIVVACCESS_DIPLO_OPINION_EXTREMELY_DISPLEASED" },
}
local OPINION_NEUTRAL_BUCKET = 5
local OPINION_BUCKET_BY_COLOR = {}
for i, b in ipairs(OPINION_BUCKETS) do
    OPINION_BUCKET_BY_COLOR[b.color] = i
end

-- Relationship breakdown: the AI's opinion modifiers toward us, grouped by
-- valence into "very pleased by" / "slightly pleased by" / "neutral about"
-- / "slightly displeased about" / "very displeased about" sections, in that
-- order, empty sections omitted. Same modifier list base DiploList's
-- GetMoodInfo and the leader-head tooltip show. Skipped for teammates (no
-- diplomacy with us) and at war (the engine collapses the table to a lone
-- "at war" entry the stance word already carries). Empty table (genuinely
-- neutral AI, no modifiers) adds nothing.
-- The per-valence breakdown lines ("very pleased by: ...", "neutral about:
-- ...", ...), strongest bonus to strongest penalty, empty buckets omitted.
-- Returns an array (possibly empty). The shared source for both the joined
-- one-line cell (relationshipBreakdown) and the Alt+Up/Down section list, so
-- the reviewer walks the same buckets that are spoken.
local function relationshipBreakdownLines(iUs, pUs, pUsTeam, iOther, pOther)
    if pOther:GetTeam() == pUs:GetTeam() then
        return {}
    end
    if pUsTeam:IsAtWar(pOther:GetTeam()) then
        return {}
    end
    local opinions = pOther:GetOpinionTable(iUs)
    if opinions == nil or #opinions == 0 then
        return {}
    end

    local grouped = {}
    for i = 1, #OPINION_BUCKETS do
        grouped[i] = {}
    end
    for _, entry in ipairs(opinions) do
        local color = entry:match("^%[(COLOR_[A-Z_]+)%]")
        local idx = (color and OPINION_BUCKET_BY_COLOR[color]) or OPINION_NEUTRAL_BUCKET
        local list = grouped[idx]
        list[#list + 1] = entry
    end

    local lines = {}
    for i, bucket in ipairs(OPINION_BUCKETS) do
        if #grouped[i] > 0 then
            lines[#lines + 1] = Text.format(bucket.label, table.concat(grouped[i], ", "))
        end
    end
    return lines
end

local function relationshipBreakdown(iUs, pUs, pUsTeam, iOther, pOther)
    local lines = relationshipBreakdownLines(iUs, pUs, pUsTeam, iOther, pOther)
    if #lines == 0 then
        return nil
    end
    return Text.format("TXT_KEY_CIVVACCESS_DIPLO_RELATIONSHIP_BREAKDOWN", table.concat(lines, ", "))
end

-- Vassalage between us and the other civ, with tenure, for the Your-
-- relationship cell. Driven by the EngineData seam, so it is empty on
-- vanilla (no vassalage system) and self-gates. The third-party side of
-- their vassalage lives in the foreign-relations cell.
local function vassalageWithUs(pUs, pOther)
    local ourTeamId = pUs:GetTeam()
    local otherTeamId = pOther:GetTeam()
    local usInfo = EngineData.vassalInfo(Teams[ourTeamId])
    if usInfo.isVassal and usInfo.master == otherTeamId then
        return Text.formatPlural("TXT_KEY_CIVVACCESS_DIPLO_YOU_ARE_VASSAL", usInfo.tenure, usInfo.tenure)
    end
    local otherInfo = EngineData.vassalInfo(Teams[otherTeamId])
    if otherInfo.isVassal and otherInfo.master == ourTeamId then
        return Text.formatPlural("TXT_KEY_CIVVACCESS_DIPLO_THEY_ARE_VASSAL", otherInfo.tenure, otherInfo.tenure)
    end
    return nil
end

-- Your-relationship cell: stance word first (war / denouncing / hostile /
-- guarded / friendly / etc.), then vassalage with us, then active treaties,
-- then the opinion breakdown. Stance is non-nil for every reachable branch
-- except same-team-with-NO_SCIENCE; the rest can be empty. Empty cell falls
-- back to "none".
local function yourRelationshipCell(iOther)
    local iUs = Game.GetActivePlayer()
    local pUs = Players[iUs]
    local pUsTeam = Teams[pUs:GetTeam()]
    local pOther = Players[iOther]

    local parts = { stancePhrase(iUs, pUs, pUsTeam, iOther, pOther) }
    parts[#parts + 1] = vassalageWithUs(pUs, pOther)
    for _, t in ipairs(treatyFragments(iOther)) do
        parts[#parts + 1] = t
    end
    parts[#parts + 1] = relationshipBreakdown(iUs, pUs, pUsTeam, iOther, pOther)
    local joined = Text.joinNonEmpty(parts)
    if joined == nil or joined == "" then
        return noneCell()
    end
    return joined
end

-- Section list for Alt+Up/Down review of the Your-relationship cell. Same
-- pieces as yourRelationshipCell, but each treaty and each valence-bucket
-- line is its own section instead of being comma-joined into one blob, so a
-- long relationship (treaties plus a full opinion breakdown) can be walked a
-- bucket at a time. Stance and vassalage lead, matching the spoken order.
local function yourRelationshipSections(iOther)
    local iUs = Game.GetActivePlayer()
    local pUs = Players[iUs]
    local pUsTeam = Teams[pUs:GetTeam()]
    local pOther = Players[iOther]

    local out = {}
    local function add(s)
        if s ~= nil and s ~= "" then
            out[#out + 1] = s
        end
    end
    add(stancePhrase(iUs, pUs, pUsTeam, iOther, pOther))
    add(vassalageWithUs(pUs, pOther))
    for _, t in ipairs(treatyFragments(iOther)) do
        add(t)
    end
    for _, line in ipairs(relationshipBreakdownLines(iUs, pUs, pUsTeam, iOther, pOther)) do
        add(line)
    end
    if #out == 0 then
        out[#out + 1] = noneCell()
    end
    return out
end

-- Numeric rank for sorting Your-relationship best-to-worst. Mirrors the
-- branch order in stancePhrase so a new stance added there should get a
-- rank here. Same-team is best (permanent ally); war is worst. Treaty
-- count rides as a sub-stance tiebreaker so within one stance, more
-- treaties sort higher; the engine caps treaties well under 10 so the
-- stance band stays intact.
local function yourRelationshipRank(iOther)
    local iUs = Game.GetActivePlayer()
    local pUs = Players[iUs]
    local pUsTeam = Teams[pUs:GetTeam()]
    local pOther = Players[iOther]
    local stance
    if pOther:GetTeam() == pUs:GetTeam() then
        stance = 100
    elseif pUsTeam:IsAtWar(pOther:GetTeam()) then
        stance = 0
    elseif pUs:IsDenouncedPlayer(iOther) then
        if pOther:IsFriendDenouncedUs(iUs) or pOther:IsFriendDeclaredWarOnUs(iUs) then
            stance = 5
        else
            stance = 10
        end
    elseif pOther:IsDenouncingPlayer(iUs) then
        stance = 20
    elseif pOther:WasResurrectedThisTurnBy(iUs) then
        stance = 80
    else
        local approach = pUs:GetApproachTowardsUsGuess(iOther)
        if approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_WAR then
            stance = 0
        elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_HOSTILE then
            stance = 30
        elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_GUARDED then
            stance = 40
        elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_AFRAID then
            stance = 50
        elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_NEUTRAL then
            stance = 60
        elseif approach == MajorCivApproachTypes.MAJOR_CIV_APPROACH_FRIENDLY then
            stance = 70
        else
            stance = 60
        end
    end
    return stance * 10 + #treatyFragments(iOther)
end

-- Render a third-party display name. Mirrors base DiploGlobalRelationships
-- thirdName branches: TXT_KEY_YOU for self, nickname for human, civ
-- short description for AI.
local function thirdPartyName(iThird, iUs)
    if iThird == iUs then
        return Text.key("TXT_KEY_YOU")
    end
    local p = Players[iThird]
    if p:IsHuman() then
        return p:GetNickName()
    end
    return Text.key(p:GetCivilizationShortDescription())
end

-- Turns until pOther's DoF with iThird expires. The engine retires a DoF
-- when its counter reaches the game speed's RelationshipDuration
-- (CvDiplomacyAI DoCounters); the sighted Global Relations tab computes
-- against the flat DOF_EXPIRATION_TIME define instead, which understates
-- the time left on Epic and Marathon. Speak the number the engine uses.
local function dofTurnsLeft(pOther, iThird)
    local duration = GameInfo.GameSpeeds[Game.GetGameSpeedType()].RelationshipDuration
    return duration - pOther:GetDoFCounter(iThird)
end

-- Display name for a team via a representative member player, for the
-- third-party vassalage fragments. Returns nil when we haven't met the team
-- (and it isn't ours), so unmet third-party vassalage stays silent rather
-- than leaking an unmet civ. Only major teams form vassalage, so the scan
-- is over majors.
local function teamDisplayName(teamId, iUs, pUsTeam)
    if not (teamId == pUsTeam:GetID() or pUsTeam:IsHasMet(teamId)) then
        return nil
    end
    for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        local p = Players[i]
        if p ~= nil and p:IsAlive() and p:GetTeam() == teamId then
            return thirdPartyName(i, iUs)
        end
    end
    return nil
end

-- Foreign-relations cell: pOther's wars with other met majors, their
-- third-party vassalage, their DoFs, their third-party defensive pacts
-- (Community Patch / VP only), their denouncements (with backstab variant),
-- and CS alliances. Distinct from Your-relationship -- this is what they
-- have with everyone besides us. Empty case: "none".
local function foreignRelationsList(iOther)
    local iUs = Game.GetActivePlayer()
    local pUs = Players[iUs]
    local pUsTeam = Teams[pUs:GetTeam()]
    local pOther = Players[iOther]
    local pOtherTeam = Teams[pOther:GetTeam()]
    local out = {}

    -- Wars with other majors (excluding us; at-war-with-us already shows
    -- in the row label's stance). VP's TXT_KEY_AT_WAR_WITH carries a war-score
    -- argument vanilla's does not; the seam returns the score under VP and nil
    -- on vanilla, so the score slot is filled only when the engine wants it.
    for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        if i ~= iOther and i ~= iUs then
            local p = Players[i]
            if p ~= nil and p:IsAlive() and pUsTeam:IsHasMet(p:GetTeam()) and pOtherTeam:IsAtWar(p:GetTeam()) then
                local score = EngineData.warScore(pOther, i)
                if score ~= nil then
                    out[#out + 1] = Text.format("TXT_KEY_AT_WAR_WITH", thirdPartyName(i, iUs), score)
                else
                    out[#out + 1] = Text.format("TXT_KEY_AT_WAR_WITH", thirdPartyName(i, iUs))
                end
            end
        end
    end

    -- Third-party vassalage (VP). Their master, and their vassals, both
    -- excluding us -- the us-vs-them case lives in the Your-relationship
    -- cell. Empty on vanilla (the seam returns no vassalage).
    local otherVassalInfo = EngineData.vassalInfo(pOtherTeam)
    if otherVassalInfo.isVassal and otherVassalInfo.master ~= nil and otherVassalInfo.master ~= pUs:GetTeam() then
        local name = teamDisplayName(otherVassalInfo.master, iUs, pUsTeam)
        if name ~= nil then
            out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_VASSAL_OF", name)
        end
    end
    local vassalNames = {}
    for _, tid in ipairs(otherVassalInfo.vassals) do
        if tid ~= pUs:GetTeam() then
            local name = teamDisplayName(tid, iUs, pUsTeam)
            if name ~= nil then
                vassalNames[#vassalNames + 1] = name
            end
        end
    end
    if #vassalNames > 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_HAS_VASSALS", table.concat(vassalNames, ", "))
    end

    -- DoFs with anyone (incl. us).
    for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        if i ~= iOther then
            local p = Players[i]
            if p ~= nil and p:IsAlive() then
                local met = pUsTeam:IsHasMet(p:GetTeam()) or i == iUs
                if met and pOther:IsDoF(i) then
                    out[#out + 1] = Text.format("TXT_KEY_DIPLO_FRIENDS_WITH", thirdPartyName(i, iUs))
                        .. ", "
                        .. Text.format("TXT_KEY_DECLARE_WAR_DEALS_TURNS_LEFT", dofTurnsLeft(pOther, i))
                end
            end
        end
    end

    -- Third-party defensive pacts (Community Patch / VP only -- vanilla's
    -- Global Relations panel does not surface these). Our own pact with them
    -- already shows in the Your-relationship cell's treaties.
    if Game.IsCustomModOption ~= nil then
        for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
            if i ~= iOther and i ~= iUs then
                local p = Players[i]
                if
                    p ~= nil
                    and p:IsAlive()
                    and pUsTeam:IsHasMet(p:GetTeam())
                    and pOtherTeam:IsDefensivePact(p:GetTeam())
                then
                    out[#out + 1] = Text.format("TXT_KEY_DIPLO_DP_WITH_CBP", thirdPartyName(i, iUs))
                end
            end
        end
    end

    -- Denouncements toward anyone, with backstab variant.
    for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        if i ~= iOther then
            local p = Players[i]
            if p ~= nil and p:IsAlive() then
                local met = pUsTeam:IsHasMet(p:GetTeam()) or i == iUs
                if met and (pOther:IsDenouncedPlayer(i) or p:IsFriendDeclaredWarOnUs(iOther)) then
                    local name = thirdPartyName(i, iUs)
                    if p:IsFriendDenouncedUs(iOther) or p:IsFriendDeclaredWarOnUs(iOther) then
                        out[#out + 1] = Text.format("TXT_KEY_DIPLO_BACKSTABBED", name)
                    else
                        out[#out + 1] = Text.format("TXT_KEY_DIPLO_DENOUNCED", name)
                    end
                end
            end
        end
    end

    -- CS alliances with pOther.
    for i = GameDefines.MAX_MAJOR_CIVS, GameDefines.MAX_CIV_PLAYERS - 1 do
        local p = Players[i]
        if p ~= nil and p:IsAlive() then
            local met = pUsTeam:IsHasMet(p:GetTeam()) or i == iUs
            if met and p:IsAllies(iOther) then
                out[#out + 1] = Text.format("TXT_KEY_ALLIED_WITH", Text.key(p:GetCivilizationShortDescription()))
            end
        end
    end

    return out
end

local function foreignRelationsCell(iOther)
    local out = foreignRelationsList(iOther)
    if #out == 0 then
        return noneCell()
    end
    return table.concat(out, ", ")
end

-- Each foreign relation (a war, vassalage, DoF, defensive pact, denouncement,
-- or CS alliance) as its own review section; "none" when there are none.
local function foreignRelationsSections(iOther)
    local out = foreignRelationsList(iOther)
    if #out == 0 then
        return { noneCell() }
    end
    return out
end

-- Gold cell: gold-on-hand plus per-turn rate. The cell is sortable on
-- gold-on-hand only; sorting on per-turn rate would need a second column.
local function goldCellValues(iOther)
    local iUs = Game.GetActivePlayer()
    local g_Deal = UI.GetScratchDeal()
    local gold = g_Deal:GetGoldAvailable(iOther, -1) or 0
    local gpt = Players[iOther]:CalculateGoldRate() or 0
    return gold, gpt
end

local function goldCell(iOther)
    local gold, gpt = goldCellValues(iOther)
    return Text.format("TXT_KEY_CIVVACCESS_DIPLO_GOLD_CELL", tostring(gold), tostring(gpt))
end

-- Tradeable strategics + luxuries that pOther could trade to us right now.
-- Returns two arrays so resourcesCell can format them and the sort helper
-- can count them without re-running the scan logic in two places.
local function tradeableResources(iOther)
    local iUs = Game.GetActivePlayer()
    local g_Deal = UI.GetScratchDeal()
    local strategic, luxury = {}, {}
    for row in GameInfo.Resources() do
        local rid = row.ID
        if g_Deal:IsPossibleToTradeItem(iOther, iUs, TradeableItems.TRADE_ITEM_RESOURCES, rid, 1) then
            local count = Players[iOther]:GetNumResourceAvailable(rid, false)
            local entry = Text.format("TXT_KEY_CIVVACCESS_DIPLO_RES_COUNT", Text.key(row.Description), tostring(count))
            if row.ResourceClassType == "RESOURCECLASS_LUXURY" then
                luxury[#luxury + 1] = entry
            else
                strategic[#strategic + 1] = entry
            end
        end
    end
    return strategic, luxury
end

local function resourcesCell(iOther)
    local strategic, luxury = tradeableResources(iOther)
    local out = {}
    if #strategic > 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_STRATEGIC_LIST", table.concat(strategic, ", "))
    end
    if #luxury > 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_LUXURY_LIST", table.concat(luxury, ", "))
    end
    if #out == 0 then
        return noneCell()
    end
    return table.concat(out, ", ")
end

local function tradeableResourceCount(iOther)
    local strategic, luxury = tradeableResources(iOther)
    return #strategic + #luxury
end

local function eraCell(iOther)
    return Text.key(GameInfo.Eras[Players[iOther]:GetCurrentEra()].Description)
end

-- Per-branch policy counts. Empty case: "none".
local function policiesCell(iOther)
    local pOther = Players[iOther]
    local items = {}
    for branch in GameInfo.PolicyBranchTypes() do
        local count = 0
        for policy in GameInfo.Policies() do
            if policy.PolicyBranchType == branch.Type and pOther:HasPolicy(policy.ID) then
                count = count + 1
            end
        end
        if count > 0 then
            items[#items + 1] =
                Text.format("TXT_KEY_CIVVACCESS_DIPLO_POLICY_COUNT", Text.key(branch.Description), tostring(count))
        end
    end
    if #items == 0 then
        return noneCell()
    end
    return table.concat(items, ", ")
end

local function policyTotalCount(iOther)
    local pOther = Players[iOther]
    local total = 0
    for policy in GameInfo.Policies() do
        if pOther:HasPolicy(policy.ID) then
            total = total + 1
        end
    end
    return total
end

-- Wonders: world wonders (BuildingClass.MaxGlobalInstances > 0) the civ
-- has built. Empty case: "none".
local function wondersList(iOther)
    local pOther = Players[iOther]
    local names = {}
    for building in GameInfo.Buildings() do
        local bc = GameInfo.BuildingClasses[building.BuildingClass]
        if bc.MaxGlobalInstances > 0 and pOther:CountNumBuildings(building.ID) > 0 then
            names[#names + 1] = Text.key(building.Description)
        end
    end
    return names
end

local function wondersCell(iOther)
    local names = wondersList(iOther)
    if #names == 0 then
        return noneCell()
    end
    return table.concat(names, ", ")
end

local function scoreCell(iOther)
    return tostring(Players[iOther]:GetScore())
end

-- Civilopedia entry for a major: the leader article. Every column on the
-- Majors tab uses this so Ctrl+I always lands on the same place
-- regardless of which cell the user is reading -- the row IS the civ /
-- leader, and per-cell-specific articles (era, score, gold) either don't
-- exist as concepts or are too generic to be useful.
local function leaderPedia(iOther)
    return Text.key(GameInfo.Leaders[Players[iOther]:GetLeaderType()].Description)
end

-- ===== Major civ activate =============================================

-- Mirrors base LeaderSelected: skip when our turn isn't active or the
-- network layer is processing, so we don't initiate a trade the engine
-- would immediately reject.
local function activateMajor(iOther)
    if not Players[Game.GetActivePlayer()]:IsTurnActive() or Game.IsProcessingMessages() then
        return
    end
    DiploCommon.openTradeWith(iOther)
end

-- MP-only declare-war column. War against an AI flows through the leader
-- head's WarButton, which LeaderHeadRootAccess already surfaces; but in MP
-- the leader head never opens for human civs, and the engine's per-human
-- WarButton lives inside DiploList (unwrapped). Adding the column here gives
-- a single uniform path against any major in an MP session. Activation fires
-- BUTTONPOPUP_DECLAREWARMOVE (same popup the LeaderHead path uses), already
-- covered by CivVAccess_DeclareWarPopupAccess.
local function canDeclareWarOn(iOther)
    local pUsTeam = Teams[Players[Game.GetActivePlayer()]:GetTeam()]
    local iOtherTeam = Players[iOther]:GetTeam()
    return not pUsTeam:IsAtWar(iOtherTeam) and pUsTeam:CanDeclareWar(iOtherTeam)
end

local function declareWarCell(iOther)
    if not canDeclareWarOn(iOther) then
        return noneCell()
    end
    return Text.key("TXT_KEY_CIVVACCESS_DIPLO_COL_DECLARE_WAR")
end

local function declareWarActivate(iOther)
    if not Players[Game.GetActivePlayer()]:IsTurnActive() or Game.IsProcessingMessages() then
        return
    end
    if not canDeclareWarOn(iOther) then
        return
    end
    UI.AddPopup({
        Type = ButtonPopupTypes.BUTTONPOPUP_DECLAREWARMOVE,
        Data1 = Players[iOther]:GetTeam(),
        Option1 = true,
    })
end

-- ===== Minor civ helpers ==============================================

-- Personality word. Four of them on vanilla and VP, ten on LekMod, which is
-- why the mapping from what GetPersonality returns to a name lives in the
-- EngineData seam. Empty when the engine names none.
local function personalityWord(iOther)
    local key = EngineData.minorPersonalityTextKey(iOther)
    if key == nil then
        return ""
    end
    return Text.key(key)
end

-- Bonuses currently flowing from this CS to us (Friends / Allies grants).
-- Engine getters return 0 outside the relevant tier and for traits that
-- don't apply, so a non-friend CS adds nothing and an allied CS adds
-- only what the trait actually grants. Mirrors GetCityStateStatusToolTip
-- bFullInfo branch.
local function minorBonusFragments(iOther)
    local iUs = Game.GetActivePlayer()
    local pOther = Players[iOther]
    local out = {}
    local culture = pOther:GetMinorCivCurrentCultureBonus(iUs)
    if culture ~= 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_BONUS_CULTURE", culture)
    end
    local foodCap = math.floor(pOther:GetCurrentCapitalFoodBonus(iUs) / 100)
    if foodCap ~= 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_BONUS_FOOD_CAPITAL", foodCap)
    end
    local foodOther = math.floor(pOther:GetCurrentOtherCityFoodBonus(iUs) / 100)
    if foodOther ~= 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_BONUS_FOOD_OTHER", foodOther)
    end
    local science = math.floor(pOther:GetCurrentScienceFriendshipBonusTimes100(iUs) / 100)
    if science ~= 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_BONUS_SCIENCE", science)
    end
    local happiness = pOther:GetMinorCivCurrentHappinessBonus(iUs)
    if happiness ~= 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_BONUS_HAPPINESS", happiness)
    end
    local faith = pOther:GetMinorCivCurrentFaithBonus(iUs)
    if faith ~= 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_BONUS_FAITH", faith)
    end
    -- Average interval between gifts (base plus half the random spread),
    -- followed by the live countdown where the engine exposes one (VP's
    -- status tooltip shows both). Skipped when the player has turned gifts
    -- off from this CS, since the estimate stays nonzero then.
    local spawn = pOther:GetCurrentSpawnEstimate(iUs)
    if spawn ~= 0 and not pOther:IsMinorCivUnitSpawningDisabled(iUs) then
        out[#out + 1] = Text.formatPlural("TXT_KEY_CIVVACCESS_DIPLO_BONUS_MILITARY", spawn, spawn)
        local left = EngineData.minorUnitGiftTurnsLeft(iOther, iUs)
        if left ~= nil then
            out[#out + 1] = Text.formatPlural("TXT_KEY_CIVVACCESS_DIPLO_BONUS_MILITARY_NEXT", left, left)
        end
    end
    return out
end

-- Relationship cell: everything currently flowing because of the
-- relationship. Yield bonuses (culture, food, science, faith, happiness,
-- military spawn estimate) prefixed with "bonus:", plus the strategics
-- and luxuries the CS exports when we are its ally. The yield-bonus
-- engine getters (GetMinorCivCurrentCultureBonus, GetCurrentCapitalFoodBonus,
-- ...) filter on IsFriends / IsAllies internally so they return 0 for a
-- neutral or below CS. The export query (pOther:GetResourceExport) does
-- NOT filter -- it returns whatever pOther is currently exporting to its
-- ally, which is some other major when pOther is neutral toward us. Gate
-- the export loop on IsAllies(iUs) so only resources actually flowing to
-- us appear. Empty case is silent rather than "none": the row label
-- already names the CS and its status, so an empty cell on a neutral CS
-- reads naturally as "no bonuses, no exports flowing right now" without
-- an explicit filler word.
local function relationshipCell(iOther)
    local iUs = Game.GetActivePlayer()
    local pOther = Players[iOther]
    local out = {}

    local bonuses = minorBonusFragments(iOther)
    if #bonuses > 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_BONUS_LIST", table.concat(bonuses, ", "))
    end

    if pOther:IsAllies(iUs) then
        local strategic, luxury = {}, {}
        for row in GameInfo.Resources() do
            local rid = row.ID
            local count = pOther:GetResourceExport(rid)
            if count > 0 and Game.GetResourceUsageType(rid) ~= ResourceUsageTypes.RESOURCEUSAGE_BONUS then
                local entry =
                    Text.format("TXT_KEY_CIVVACCESS_DIPLO_RES_COUNT", Text.key(row.Description), tostring(count))
                if row.ResourceClassType == "RESOURCECLASS_LUXURY" then
                    luxury[#luxury + 1] = entry
                else
                    strategic[#strategic + 1] = entry
                end
            end
        end
        if #strategic > 0 then
            out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_STRATEGIC_LIST", table.concat(strategic, ", "))
        end
        if #luxury > 0 then
            out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_LUXURY_LIST", table.concat(luxury, ", "))
        end
    end

    return table.concat(out, ", ")
end

-- Numeric rank for sorting the Relationship cell best-to-worst. Allied
-- and Friend are the tiers where bonuses actually flow; Neutral and
-- below carry no bonuses but stay above War. Influence column already
-- sorts by raw influence value; this column groups by tier so the
-- Allies cluster together regardless of small influence differences.
local function minorRelationshipRank(iOther)
    local iUs = Game.GetActivePlayer()
    local pUsTeam = Teams[Players[iUs]:GetTeam()]
    local pOther = Players[iOther]
    if pUsTeam:IsAtWar(pOther:GetTeam()) then
        return 0
    end
    if pOther:IsAllies(iUs) then
        return 4
    end
    if pOther:IsFriends(iUs) then
        return 3
    end
    local inf = pOther:GetMinorCivFriendshipWithMajor(iUs)
    if inf >= GameDefines.FRIENDSHIP_THRESHOLD_NEUTRAL then
        return 2
    end
    return 1
end

-- Trait and personality cell. Trait first (the type that determines what
-- the relationship would grant), personality second (the modifier on
-- influence behavior). Trait is always present; personality always
-- present.
local function traitPersonalityCell(iOther)
    local trait = GetCityStateTraitText(iOther) or ""
    local personality = personalityWord(iOther)
    return Text.format("TXT_KEY_CIVVACCESS_DIPLO_TRAIT_PERSONALITY_CELL", trait, personality)
end

-- Influence cell: current value (signed) + per-turn rate (when nonzero) +
-- anchor (when not equal to current) + threshold gap to the next
-- relationship state. _TO_FRIENDS below the friends threshold,
-- _TO_ALLIES between thresholds, no gap when at or above allies (the
-- "X to displace" number lives on the Allied-with cell).
local function influenceCell(iOther)
    local iUs = Game.GetActivePlayer()
    local pOther = Players[iOther]
    local out = {}

    local inf = pOther:GetMinorCivFriendshipWithMajor(iUs)
    out[#out + 1] = string.format("%+d", inf)

    local perTurn = math.floor(pOther:GetFriendshipChangePerTurnTimes100(iUs) / 100)
    if perTurn ~= 0 then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_PER_TURN", string.format("%+d", perTurn))
    end

    local anchor = pOther:GetMinorCivFriendshipAnchorWithMajor(iUs)
    if anchor ~= inf then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_ANCHOR", string.format("%+d", anchor))
    end

    local friends = GameDefines.FRIENDSHIP_THRESHOLD_FRIENDS
    local allies = GameDefines.FRIENDSHIP_THRESHOLD_ALLIES
    if inf < friends then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_TO_FRIENDS", tostring(friends - inf))
    elseif inf < allies then
        out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_DIPLO_INFLUENCE_TO_ALLIES", tostring(allies - inf))
    end

    return table.concat(out, ", ")
end

-- Allied-with cell. "you" if we are the ally, "<civ>, X needed to
-- displace" for a non-us ally we can name, "unmet civilization, X
-- needed to displace" for an ally we haven't met (engine still tracks
-- the influence so the displacement value is meaningful even without a
-- name), "nobody" only when no ally exists. The displacement value
-- mirrors CityStateStatusHelper's iInfUntilAllied: ally inf - our inf + 1
-- (need to surpass, not match). Floored at 1 since a value of 0 means
-- the relationship would have already flipped this turn.
local function alliedWithCell(iOther)
    local iUs = Game.GetActivePlayer()
    local pUs = Players[iUs]
    local pUsTeam = Teams[pUs:GetTeam()]
    local pOther = Players[iOther]
    local iAlly = pOther:GetAlly()
    if iAlly == nil or iAlly == -1 then
        return Text.key("TXT_KEY_CIVVACCESS_DIPLO_NOBODY")
    end
    if iAlly == iUs then
        return Text.key("TXT_KEY_CIVVACCESS_DIPLO_ALLY_IS_YOU")
    end
    local allyInf = pOther:GetMinorCivFriendshipWithMajor(iAlly)
    local ourInf = pOther:GetMinorCivFriendshipWithMajor(iUs)
    local need = allyInf - ourInf + 1
    if need < 1 then
        need = 1
    end
    local pAlly = Players[iAlly]
    if not pUsTeam:IsHasMet(pAlly:GetTeam()) then
        return Text.format("TXT_KEY_CIVVACCESS_DIPLO_ALLY_UNMET_DISPLACE", tostring(need))
    end
    return Text.format(
        "TXT_KEY_CIVVACCESS_DIPLO_ALLY_AND_DISPLACE",
        Text.key(pAlly:GetCivilizationShortDescription()),
        tostring(need)
    )
end

-- The CS's runner-up suitor: the highest-influence major that is not the
-- current ally. VP surfaces this on its city-state screens (GetContenderInfo);
-- we re-derive it so the cell carries a clean name and the column sorts on
-- the raw influence. Returns (influence, playerId), playerId -1 when no major
-- holds positive influence besides the ally. Mirrors VP's computation (the
-- 0 floor, the strict >, the ally exclusion).
local function contenderInfo(iOther)
    local pOther = Players[iOther]
    local iAlly = pOther:GetAlly()
    local best, bestPlayer = 0, -1
    for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        if i ~= iAlly then
            local inf = pOther:GetMinorCivFriendshipWithMajor(i)
            if inf > best then
                best = inf
                bestPlayer = i
            end
        end
    end
    return best, bestPlayer
end

-- Contender cell: the runner-up suitor's name and influence. "nobody" when
-- no major contends, "unmet civilization" when the contender is one we have
-- not met (the influence is still meaningful), the civ name (or "you")
-- otherwise.
local function contenderCell(iOther)
    local iUs = Game.GetActivePlayer()
    local inf, iContender = contenderInfo(iOther)
    if iContender == -1 then
        return Text.key("TXT_KEY_CIVVACCESS_DIPLO_NOBODY")
    end
    if iContender == iUs then
        return Text.format("TXT_KEY_CIVVACCESS_DIPLO_CONTENDER", Text.key("TXT_KEY_YOU"), tostring(inf))
    end
    local pContender = Players[iContender]
    if not Teams[Players[iUs]:GetTeam()]:IsHasMet(pContender:GetTeam()) then
        return Text.format("TXT_KEY_CIVVACCESS_DIPLO_CONTENDER_UNMET", tostring(inf))
    end
    return Text.format(
        "TXT_KEY_CIVVACCESS_DIPLO_CONTENDER",
        Text.key(pContender:GetCivilizationShortDescription()),
        tostring(inf)
    )
end

-- Majors with an active pledge to protect this CS. Same per-major pledge
-- flag on vanilla, LekMod, and VP; the sighted game shows it in the Declare
-- War popup's "Under protection of" list and, on VP, the CS popup's
-- "Protected By" row.
local function protectorIds(iOther)
    local out = {}
    for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        local p = Players[i]
        if p:IsAlive() and p:IsProtectingMinor(iOther) then
            out[#out + 1] = i
        end
    end
    return out
end

-- Protected-by cell: "you" first when we hold a pledge, then met protectors
-- by name, then a count of unmet protectors (named like the Allied-with
-- cell's unmet ally, never dropped), "nobody" when no major has pledged.
local function protectedByCell(iOther)
    local iUs = Game.GetActivePlayer()
    local pUsTeam = Teams[Players[iUs]:GetTeam()]
    local names = {}
    local unmet = 0
    if Players[iUs]:IsProtectingMinor(iOther) then
        names[1] = Text.key("TXT_KEY_YOU")
    end
    for _, i in ipairs(protectorIds(iOther)) do
        if i ~= iUs then
            local p = Players[i]
            if pUsTeam:IsHasMet(p:GetTeam()) then
                names[#names + 1] = Text.key(p:GetCivilizationShortDescription())
            else
                unmet = unmet + 1
            end
        end
    end
    if unmet > 0 then
        names[#names + 1] = Text.formatPlural("TXT_KEY_CIVVACCESS_DIPLO_PROTECTORS_UNMET", unmet, unmet)
    end
    if #names == 0 then
        return Text.key("TXT_KEY_CIVVACCESS_DIPLO_NOBODY")
    end
    return table.concat(names, ", ")
end

-- Raw active-quest tooltip (the [NEWLINE]-delimited block of threatening-
-- barbarians, proxy-war, and per-quest description / reward lines), or nil
-- when there is nothing to show. Suppressed at war (matches base
-- DiploList.lua:627). Shared by the flattened cell and its section review.
local function questsRaw(iOther)
    local iUs = Game.GetActivePlayer()
    local pOther = Players[iOther]
    if Teams[Players[iUs]:GetTeam()]:IsAtWar(pOther:GetTeam()) then
        return nil
    end
    local hasQuests = pOther:GetMinorCivNumDisplayedQuestsForPlayer(iUs) > 0
    local hasBarbs = pOther:IsThreateningBarbariansEventActiveForPlayer(iUs)
    local hasProxy = pOther:IsProxyWarActiveForMajor(iUs)
    if not hasQuests and not hasBarbs and not hasProxy then
        return nil
    end
    local raw = GetActiveQuestToolTip(iUs, iOther)
    if raw == nil or raw == "" then
        return nil
    end
    return raw
end

-- Quests cell: comma-flattened active-quest tooltip.
local function questsCell(iOther)
    local raw = questsRaw(iOther)
    if raw == nil then
        return noneCell()
    end
    return (raw:gsub("%[NEWLINE%]", ", "))
end

-- Alt+Up/Down review of the quests cell: one section per quest description /
-- reward line. The flattened getCell joins the lines with commas and so has
-- no [NEWLINE] for buildSections to split on; hand back the discrete lines.
-- Mirrors the city-state diplo popup's Quests row, where the same per-quest
-- split falls out of the [NEWLINE]-delimited label for free.
local function questsSections(iOther)
    local raw = questsRaw(iOther)
    if raw == nil then
        return { noneCell() }
    end
    return TextFilter.splitLines(raw)
end

local function questCount(iOther)
    local iUs = Game.GetActivePlayer()
    local pOther = Players[iOther]
    return pOther:GetMinorCivNumDisplayedQuestsForPlayer(iUs)
end

-- Nearby resources: range-5 scan around CS capital, owned-by-CS or
-- close-and-unowned, non-bonus.
local function nearbyResourcesCell(iOther)
    local pOther = Players[iOther]
    local pCapital = pOther:GetCapitalCity()
    if pCapital == nil then
        return noneCell()
    end
    local activeTeam = Game.GetActiveTeam()
    local cx, cy = pCapital:GetX(), pCapital:GetY()
    local items = {}
    local seen = {}
    local iRange, iCloseRange = 5, 2
    for dx = -iRange, iRange do
        for dy = -iRange, iRange do
            local plot = Map.GetPlotXY(cx, cy, dx, dy)
            if plot ~= nil then
                local owner = plot:GetOwner()
                if owner == iOther or owner == -1 then
                    local dist = Map.PlotDistance(cx, cy, plot:GetX(), plot:GetY())
                    if dist <= iRange and (dist <= iCloseRange or owner == iOther) then
                        local rid = plot:GetResourceType(activeTeam)
                        if
                            rid ~= -1
                            and Game.GetResourceUsageType(rid) ~= ResourceUsageTypes.RESOURCEUSAGE_BONUS
                            and not seen[rid]
                        then
                            seen[rid] = true
                            items[#items + 1] = Text.format(
                                "TXT_KEY_CIVVACCESS_DIPLO_RES_COUNT",
                                Text.key(GameInfo.Resources[rid].Description),
                                tostring(plot:GetNumResource())
                            )
                        end
                    end
                end
            end
        end
    end
    if #items == 0 then
        return noneCell()
    end
    return table.concat(items, ", ")
end

-- Row label: CS name + engine status text + bullyable suffix when not
-- already implied by status. Engine status surfaces "Afraid" only for
-- low-influence relationships, so a positive-influence bullyable case
-- still earns the suffix.
local function minorRowLabel(iOther)
    local iUs = Game.GetActivePlayer()
    local pOther = Players[iOther]
    local civInfo = GameInfo.MinorCivilizations[pOther:GetMinorCivType()]
    local parts = { Text.key(civInfo.Description) }
    local status = GetCityStateStatusText(iUs, iOther)
    if status ~= nil and status ~= "" then
        parts[#parts + 1] = status
    end
    if
        pOther:CanMajorBullyGold(iUs)
        and pOther:GetMinorCivFriendshipWithMajor(iUs) >= GameDefines.FRIENDSHIP_THRESHOLD_NEUTRAL
    then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_DIPLO_BULLYABLE")
    end
    return Text.joinNonEmpty(parts)
end

-- Civilopedia entry for a minor: the city-state article. Default fallback
-- for every column on the Minors tab. The Trait/Personality column
-- additionally honours the trait-specific concept article when the trait
-- has one (every shipped MinorCivTrait does today).
local function minorCivPedia(iOther)
    return Text.key(GameInfo.MinorCivilizations[Players[iOther]:GetMinorCivType()].Description)
end

-- CS trait → concept article. Each base / G&K / BNW trait has its own
-- pedia article describing what the trait grants at Friends and Allies
-- tier. Personalities have no dedicated article; the Trait/Personality
-- cell pedias to the trait's article (the more decision-relevant of the
-- two), with a fallback to the city-state pedia entry when a future
-- modded trait isn't in this map.
local TRAIT_PEDIA = {
    MINOR_TRAIT_CULTURED = "TXT_KEY_CITYSTATE_CULTURED_HEADING3_TITLE",
    MINOR_TRAIT_MARITIME = "TXT_KEY_CITYSTATE_MARITIME_HEADING3_TITLE",
    MINOR_TRAIT_MILITARISTIC = "TXT_KEY_CITYSTATE_MILITARISTIC_HEADING3_TITLE",
    MINOR_TRAIT_MERCANTILE = "TXT_KEY_CONCEPT_CITY_STATE_MERCANTILE_DESCRIPTION",
    MINOR_TRAIT_RELIGIOUS = "TXT_KEY_CONCEPT_CITY_STATE_RELIGIOUS_DESCRIPTION",
}

local function traitPersonalityPedia(iOther)
    local civInfo = GameInfo.MinorCivilizations[Players[iOther]:GetMinorCivType()]
    return TRAIT_PEDIA[civInfo.MinorCivTrait] or Text.key(civInfo.Description)
end

-- F4 opens DiploOverview at PopupPriority.InGameUtmost, which sits above
-- CityStateDiplo's PopupPriority. Without closing first the new popup
-- queues behind us and ShowHide doesn't fire until DiploOverview is
-- dequeued. Close DiploOverview so the CS popup surfaces immediately.
local function activateMinor(iOther)
    civvaccess_shared.DiploOverview.close()
    Events.SerialEventGameMessagePopup({
        Type = ButtonPopupTypes.BUTTONPOPUP_CITY_STATE_DIPLO,
        Data1 = iOther,
    })
end

-- ===== Tab construction ===============================================

local function buildMajorColumns()
    local cols = {
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_YOUR_RELATIONSHIP",
            getCell = yourRelationshipCell,
            getCellSections = yourRelationshipSections,
            sortKey = yourRelationshipRank,
            enterAction = activateMajor,
            pediaName = leaderPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_FOREIGN_RELATIONS",
            getCell = foreignRelationsCell,
            getCellSections = foreignRelationsSections,
            enterAction = activateMajor,
            pediaName = leaderPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_GOLD",
            getCell = goldCell,
            sortKey = function(iOther)
                local gold = goldCellValues(iOther)
                return gold
            end,
            enterAction = activateMajor,
            pediaName = leaderPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_RESOURCES",
            getCell = resourcesCell,
            sortKey = tradeableResourceCount,
            enterAction = activateMajor,
            pediaName = leaderPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_ERA",
            getCell = eraCell,
            sortKey = function(iOther)
                return Players[iOther]:GetCurrentEra()
            end,
            enterAction = activateMajor,
            pediaName = leaderPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_POLICIES",
            getCell = policiesCell,
            sortKey = policyTotalCount,
            enterAction = activateMajor,
            pediaName = leaderPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_WONDERS",
            getCell = wondersCell,
            sortKey = function(iOther)
                return #wondersList(iOther)
            end,
            enterAction = activateMajor,
            pediaName = leaderPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_SCORE",
            getCell = scoreCell,
            sortKey = function(iOther)
                return Players[iOther]:GetScore()
            end,
            enterAction = activateMajor,
            pediaName = leaderPedia,
        },
    }
    if Game.IsGameMultiPlayer() then
        cols[#cols + 1] = {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_DECLARE_WAR",
            getCell = declareWarCell,
            enterAction = declareWarActivate,
            pediaName = leaderPedia,
        }
    end
    return cols
end

local function buildMinorColumns()
    local cols = {
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_RELATIONSHIP",
            getCell = relationshipCell,
            sortKey = minorRelationshipRank,
            enterAction = activateMinor,
            pediaName = minorCivPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_TRAIT_PERSONALITY",
            getCell = traitPersonalityCell,
            enterAction = activateMinor,
            pediaName = traitPersonalityPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_INFLUENCE",
            getCell = influenceCell,
            sortKey = function(iOther)
                return Players[iOther]:GetMinorCivFriendshipWithMajor(Game.GetActivePlayer())
            end,
            enterAction = activateMinor,
            pediaName = minorCivPedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_ALLIED_WITH",
            getCell = alliedWithCell,
            enterAction = activateMinor,
            pediaName = minorCivPedia,
        },
    }
    -- Contender column (VP only -- gated on the helper VP's CityStateStatus
    -- helper defines; vanilla has no contender concept). Sits after Allied
    -- with: the contender is the runner-up to the named ally.
    if GetContenderInfo ~= nil then
        cols[#cols + 1] = {
            name = "TXT_KEY_CIVVACCESS_DIPLO_COL_CONTENDER",
            getCell = contenderCell,
            sortKey = function(iOther)
                local inf = contenderInfo(iOther)
                return inf
            end,
            enterAction = activateMinor,
            pediaName = minorCivPedia,
        }
    end
    cols[#cols + 1] = {
        name = "TXT_KEY_CIVVACCESS_DIPLO_COL_PROTECTED_BY",
        getCell = protectedByCell,
        sortKey = function(iOther)
            return #protectorIds(iOther)
        end,
        enterAction = activateMinor,
        pediaName = minorCivPedia,
    }
    cols[#cols + 1] = {
        name = "TXT_KEY_CIVVACCESS_DIPLO_COL_QUESTS",
        getCell = questsCell,
        getCellSections = questsSections,
        sortKey = questCount,
        enterAction = activateMinor,
        pediaName = minorCivPedia,
    }
    cols[#cols + 1] = {
        name = "TXT_KEY_CIVVACCESS_DIPLO_COL_NEARBY",
        getCell = nearbyResourcesCell,
        enterAction = activateMinor,
        pediaName = minorCivPedia,
    }
    return cols
end

local function buildMajorsTab()
    return BaseTable.create({
        tabName = "TXT_KEY_CIVVACCESS_DIPLO_MAJORS_GROUP",
        columns = buildMajorColumns(),
        rebuildRows = function()
            local iUs = Game.GetActivePlayer()
            return metMajors(iUs, Teams[Players[iUs]:GetTeam()])
        end,
        rowLabel = majorRowLabel,
        -- Rows are player IDs; met civs come and go (meet, eliminate).
        rowKey = function(iPlayer)
            return iPlayer
        end,
    })
end

local function buildMinorsTab()
    return BaseTable.create({
        tabName = "TXT_KEY_CIVVACCESS_DIPLO_MINORS_GROUP",
        columns = buildMinorColumns(),
        rebuildRows = function()
            local iUs = Game.GetActivePlayer()
            return metMinors(iUs, Teams[Players[iUs]:GetTeam()])
        end,
        rowLabel = minorRowLabel,
        -- Rows are player IDs; met civs come and go (meet, eliminate).
        rowKey = function(iPlayer)
            return iPlayer
        end,
    })
end

-- ===== Install ========================================================

TabbedShell.install(ContextPtr, {
    name = "DiploRelationships",
    displayName = Text.key("TXT_KEY_DIPLOMACY_OVERVIEW"),
    tabs = {
        buildMajorsTab(),
        buildMinorsTab(),
    },
    initialTabIndex = 1,
    priorInput = priorInput,
    priorShowHide = priorShowHide,
    shouldActivate = DiploCommon.shouldActivate,
    -- Consume a staged landing index from the bridge (set by Deals when
    -- Tab / Shift+Tab fires showRelations) so we land on Majors when
    -- entering forward and Minors when entering backward. Default 1
    -- (Majors) when no flag is set, matching F4-from-cold.
    onShow = function(handler)
        local landing = (civvaccess_shared.DiploOverview or {}).relationsLanding
        if type(landing) == "number" and landing >= 1 and landing <= #handler._tabs then
            handler._activeIdx = landing
            handler.rebuildExposed()
        end
        if civvaccess_shared.DiploOverview ~= nil then
            civvaccess_shared.DiploOverview.relationsLanding = nil
        end
    end,
    -- Esc closes the F4 popup. The shell's install handler routes
    -- unbound Esc to onEscape before falling through to priorInput;
    -- DiploOverview's parent InputHandler can't see our keys (Civ V
    -- doesn't bubble unhandled keys back to a parent Context), so the
    -- explicit close is the only path out.
    onEscape = function()
        civvaccess_shared.DiploOverview.close()
        return true
    end,
    -- Tab / Shift+Tab off the edge fires showDeals. The shell pops via
    -- the subsequent ShowHide; the Deals wrapper pushes when its panel
    -- becomes visible.
    onCycleEdge = function(_direction)
        civvaccess_shared.DiploOverview.showDeals()
        return true
    end,
    -- Suppress Scanner's "map mode" reactivation in the gap between this
    -- shell hiding (because of showDeals) and the Deals wrapper pushing.
    -- The bridge raises _switching around the base OnX call.
    suppressReactivateOnHide = function()
        return civvaccess_shared.DiploOverview._switching == true
    end,
})
