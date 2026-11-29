-- Empire-status readouts. Bare T/R/G/H/F/P/I speak one-line headlines drawn
-- from the engine's TopPanel readouts plus adjacent surfaces (TechPanel for
-- active research, CultureOverview for the influential-civ count). Shift +
-- R/G/H/F/P/I read the additive content of the corresponding TopPanel
-- tooltip, skipping segments the bare key already covered. Shift+T is
-- intentionally absent: the bare T already speaks the Maya long-form date,
-- which is the only thing CurrentDate's tooltip would have added.
--
-- Composition rules per bare readout:
--   T - turn and date; appends unit-supply over-cap when the maintenance mod
--       is non-zero (the panel's UnitSupplyString icon), then strategic-
--       resource shortages (GetNumResourceAvailable < 0) as a per-resource
--       "no <name>" list. Shortages live on T because they bear on the
--       turn-level question of what units can still be built this turn.
--   R - turns-to-completion plus tech name plus science per turn, trailing
--       the player's current era. Falls back to a no-research / just-
--       finished branch when GetCurrentResearch is -1, mirroring TechPanel's
--       eRecentTech display. The era trails so the often-unchanging word
--       lands last; user can stop listening once the varying head is heard.
--       Omitted on the science-off branch since "Science off, Ancient Era"
--       reads awkwardly against a hard feature-disabled message.
--   G - GPT plus total plus trade-route slot count.
--   H - empire happiness (happy / unhappy / very unhappy), the count of
--       luxuries currently providing happiness (any resource with
--       GetHappinessFromLuxury > 0), then golden-age state, whether active
--       (turns remaining) or progressing (current of threshold).
--   F - faith per turn and total.
--   P - culture per turn and turns-to-next-policy (computed from
--       GetNextPolicyCost / GetJONSCulture / GetTotalJONSCulturePerTurn).
--   I - tourism per turn plus influential-civ count. Names the denominator
--       (e.g. "5 of 7 civs") only when within two of victory; otherwise
--       speaks the raw count.
--
-- Detail readouts mirror the engine *TipHandler functions in TopPanel.lua
-- segment for segment, reusing engine TXT_KEY_TP_* keys verbatim so the
-- spoken text matches what sighted players see in the tooltip. The only
-- segments dropped are the headline duplicates: TXT_KEY_TP_SCIENCE for R,
-- TXT_KEY_TP_AVAILABLE_GOLD plus TXT_KEY_TP_TOTAL_INCOME for G, the total
-- happiness plus golden-age headline lines for H, TXT_KEY_TP_FAITH_ACCUMULATED
-- for F, TXT_KEY_NEXT_POLICY_TURN_LABEL for P, and the within-reach
-- TOURISM_TOOLTIP_3 only when bare I would have spoken the same X-of-Y
-- phrasing. Section breaks (engine [NEWLINE][NEWLINE]) become ". " and item
-- breaks ([NEWLINE]) become ", " so the screen reader gets a sentence cue
-- between source / expense / trailer blocks instead of a comma run-on.
--
-- All readouts honour the engine's "off" game options (NO_SCIENCE,
-- NO_HAPPINESS, NO_RELIGION, NO_POLICIES). Each function is a pure formatter
-- that re-queries the engine on every call - no caching, per project rule.

EmpireStatus = {}

local MOD_NONE = 0
local MOD_SHIFT = 1

-- Section label keys for newDetail.section() transitions where the
-- engine's first item doesn't already anchor the topic. TXT_KEY_HELP and
-- TXT_KEY_EO_INCOME are engine-provided; the rest are mod-authored.
local LABEL_HELP = "TXT_KEY_HELP"
local LABEL_INCOME = "TXT_KEY_EO_INCOME"
local LABEL_GOLDEN_AGE = "TXT_KEY_CIVVACCESS_SECTION_GOLDEN_AGE"
local LABEL_RELIGIONS = "TXT_KEY_CIVVACCESS_SECTION_RELIGIONS"
local LABEL_GREAT_PEOPLE = "TXT_KEY_CIVVACCESS_SECTION_GREAT_PEOPLE"
local LABEL_INFLUENCE = "TXT_KEY_CIVVACCESS_SECTION_INFLUENCE"

-- Policies adopted before the ideology-tenet cost tiers are worth explaining.
-- Mirrors the threshold the Community Patch culture tooltip uses to start
-- showing its own tier explainer.
local TENET_EXPLAINER_POLICIES = 17

local speak = SpeechPipeline.speakInterrupt

-- Concatenate non-empty trailing clauses with ", ". Used by every readout
-- that may suffix the headline with conditional context.
local function joinClauses(...)
    local parts = {}
    for i = 1, select("#", ...) do
        local v = select(i, ...)
        if v ~= nil and v ~= "" then
            parts[#parts + 1] = v
        end
    end
    return table.concat(parts, ", ")
end

-- Unit-supply over-cap clause. Empty when the maintenance mod is zero,
-- which is the same condition the panel uses to hide its UnitSupplyString
-- icon. Surfaces only as a trailing clause on the turn line.
local function supplyClause(player)
    if player:GetUnitProductionMaintenanceMod() == 0 then
        return nil
    end
    local over = player:GetNumUnitsOutOfSupply()
    return Text.format("TXT_KEY_CIVVACCESS_STATUS_SUPPLY_OVER", over)
end

-- Strategic-resource shortage list. A resource is short when
-- GetNumResourceAvailable returns negative (using more than we have, e.g.
-- units built before a luxury swap, or a city losing the source). We only
-- name the resource - not the deficit number - because the player checks
-- shortage state to decide whether to act, not to do arithmetic in their
-- head. Trailing clause on the turn line so the player learns about
-- supply problems with the same key that says how much time is left.
local function shortageClause(player)
    local team = Teams[player:GetTeam()]
    local teamTechs = team:GetTeamTechs()
    local names = {}
    for resource in GameInfo.Resources() do
        if Game.GetResourceUsageType(resource.ID) == ResourceUsageTypes.RESOURCEUSAGE_STRATEGIC then
            local techReveal = GameInfoTypes[resource.TechReveal]
            if techReveal == nil or teamTechs:HasTech(techReveal) then
                local available = player:GetNumResourceAvailable(resource.ID, true)
                if available < 0 then
                    names[#names + 1] =
                        Text.format("TXT_KEY_CIVVACCESS_STATUS_SHORTAGE_ITEM", Text.key(resource.Description))
                end
            end
        end
    end
    if #names == 0 then
        return nil
    end
    return table.concat(names, ", ")
end

-- Networked-MP "still playing" trailing clause: the comma-joined names of
-- humans whose turn is active and not yet ended this cycle, with the local
-- player surfaced as "you" so a user who pressed T before remembering to
-- end their own turn sees themselves in the list. Mirrors the inverse of
-- MPList's row-dimming condition (alive, human, IsTurnActive, not yet
-- HasReceivedNetTurnComplete). Humans only: AI turn-ends aren't a thing
-- the user can wait on, same reasoning the per-turn-end announcer in
-- CivVAccess_MultiplayerTurnEnd uses to skip them. Silent (nil) in
-- single-player, hot seat, and once everyone -- self included -- is done.
local function stillPlayingClause()
    if not Game:IsNetworkMultiPlayer() then
        return nil
    end
    local activeID = Game.GetActivePlayer()
    local names = {}
    for i = 0, GameDefines.MAX_MAJOR_CIVS - 1 do
        local p = Players[i]
        -- For remotes, Network.IsPlayerConnected weeds out human slots
        -- whose original player dropped and are now being driven by the
        -- AI; we don't want to claim they're "still playing" when in
        -- fact the AI is happily taking their turns. For self the check
        -- is redundant and unsafe (the local player must be in the list
        -- whenever they themselves owe an end-turn click; that's the
        -- whole point of the clause), so skip it on i == activeID.
        if
            p:IsHuman()
            and p:IsAlive()
            and not p:IsObserver()
            and (i == activeID or Network.IsPlayerConnected(i))
            and p:IsTurnActive()
            and not p:HasReceivedNetTurnComplete()
        then
            if i == activeID then
                names[#names + 1] = Text.key("TXT_KEY_YOU")
            else
                names[#names + 1] = p:GetNickName()
            end
        end
    end
    if #names == 0 then
        return nil
    end
    return Text.format("TXT_KEY_CIVVACCESS_STATUS_STILL_PLAYING", table.concat(names, ", "))
end

-- Multiplayer end-turn timer remaining time. Present only when the
-- end-turn-timer game option is on; the value is mirrored live from
-- Events.EndTurnTimerUpdate by CivVAccess_MPTurnPanelAccess (the engine
-- exposes no pull API for it), so reading civvaccess_shared here reads the
-- freshest pushed frame, not a cached snapshot. The mirror is nil unless it
-- is the local player's own active turn (the wrapper gates it there, so the
-- T-line never reports another player's sequential-turn countdown), the
-- option is off, or the timer is paused at a turn boundary.
--
-- Spoken as the largest two non-zero units (hours/minutes, minutes/seconds,
-- or just seconds), mirroring base MPTurnPanel's h/m/s ladder. Each unit
-- fragment is pluralized on its own count; a zero lower unit collapses to the
-- one-unit form so the line never speaks a "0 seconds" slot.
local function timerUnit(count, key)
    return Text.formatPlural(key, count, count)
end

local function timerClause()
    if not Game.IsOption(GameOptionTypes.GAMEOPTION_END_TURN_TIMER_ENABLED) then
        return nil
    end
    local secs = civvaccess_shared.turnTimerSeconds
    if secs == nil then
        return nil
    end
    if secs >= 3600 then
        local hours = math.floor(secs / 3600)
        local mins = math.floor((secs % 3600) / 60)
        local h = timerUnit(hours, "TXT_KEY_CIVVACCESS_TURN_TIMER_HOURS")
        if mins == 0 then
            return Text.format("TXT_KEY_CIVVACCESS_TURN_TIMER_LEFT", h)
        end
        return Text.format(
            "TXT_KEY_CIVVACCESS_TURN_TIMER_LEFT_TWO",
            h,
            timerUnit(mins, "TXT_KEY_CIVVACCESS_TURN_TIMER_MINUTES")
        )
    elseif secs >= 60 then
        local mins = math.floor(secs / 60)
        local rem = secs % 60
        local m = timerUnit(mins, "TXT_KEY_CIVVACCESS_TURN_TIMER_MINUTES")
        if rem == 0 then
            return Text.format("TXT_KEY_CIVVACCESS_TURN_TIMER_LEFT", m)
        end
        return Text.format(
            "TXT_KEY_CIVVACCESS_TURN_TIMER_LEFT_TWO",
            m,
            timerUnit(rem, "TXT_KEY_CIVVACCESS_TURN_TIMER_SECONDS")
        )
    end
    return Text.format("TXT_KEY_CIVVACCESS_TURN_TIMER_LEFT", timerUnit(secs, "TXT_KEY_CIVVACCESS_TURN_TIMER_SECONDS"))
end

-- Turns left before a scenario's turn limit, the count the scenario's own
-- on-screen counter shows (the American Civil War map presets 50, Conquest of
-- the New World Deluxe's setup sets 150). Ordinary games carry a limit too,
-- derived from the game speed when time victory is on, so the clause is gated
-- to a scenario with a real limit. Counted the way the engine ends the game
-- and F8's turns row reads it.
local function scenarioTurnsClause()
    if not ScenarioRegistry.inScenario() or Game.GetMaxTurns() <= 0 then
        return nil
    end
    local remaining = Game.GetMaxTurns() - Game.GetElapsedGameTurns()
    if remaining < 0 then
        return nil
    end
    return Text.formatPlural("TXT_KEY_CIVVACCESS_SCENARIO_TURNS_REMAINING", remaining, remaining)
end

-- Turn and date. Reuses the Turn-module path (TXT_KEY_TP_TURN_COUNTER plus
-- TXT_KEY_TIME_BC / TXT_KEY_TIME_AD) so the spoken format matches what
-- Turn.lua emits at ActivePlayerTurnStart - one consistent calendar shape
-- across every surface that speaks the date.
local function turnLine()
    local turn = Text.format("TXT_KEY_TP_TURN_COUNTER", Game.GetGameTurn())
    local year = Game.GetGameTurnYear()
    local dateKey
    if year < 0 then
        dateKey = "TXT_KEY_TIME_BC"
    else
        dateKey = "TXT_KEY_TIME_AD"
    end
    local date = Text.format(dateKey, math.abs(year))

    local player = Players[Game.GetActivePlayer()]
    -- Maya calendar (Dlc_06 Babylon -> Maya scenario civ). Speak the long
    -- form because the screen shows a glyph, and the tooltip is the
    -- spoken-out long form of the date.
    local maya = nil
    if player:IsUsingMayaCalendar() then
        maya = player:GetMayaCalendarString()
    end
    return joinClauses(
        turn,
        date,
        maya,
        scenarioTurnsClause(),
        supplyClause(player),
        shortageClause(player),
        stillPlayingClause(),
        timerClause()
    )
end

-- Player's current era as its localized display name (engine TXT_KEY_ERA_*
-- already bakes in the word "Era"). Trailing clause on the research line.
local function eraClause(player)
    local eraInfo = GameInfo.Eras[player:GetCurrentEra()]
    return Text.key(eraInfo.Description)
end

-- Research: TechPanel's "what am I researching" merged with TopPanel's
-- science rate. Mirrors TechPanel.OnTechPanelUpdated's three-state cascade
-- (current research / just-finished / nothing chosen) so the spoken line
-- describes the same state the visible tech-panel icon does.
local function researchLine()
    if Game.IsOption(GameOptionTypes.GAMEOPTION_NO_SCIENCE) then
        return Text.key("TXT_KEY_CIVVACCESS_STATUS_RESEARCH_OFF")
    end
    local player = Players[Game.GetActivePlayer()]
    local rate = player:GetScience()
    local era = eraClause(player)
    local currentTech = player:GetCurrentResearch()
    if currentTech ~= -1 then
        local turns = player:GetResearchTurnsLeft(currentTech, true)
        local techInfo = GameInfo.Technologies[currentTech]
        local techName = Text.key(techInfo.Description)
        return joinClauses(
            Text.formatPlural("TXT_KEY_CIVVACCESS_STATUS_RESEARCH_ACTIVE", turns, turns, techName, rate),
            era
        )
    end
    local team = Teams[player:GetTeam()]
    local lastTech = team:GetTeamTechs():GetLastTechAcquired()
    if lastTech ~= -1 then
        local techInfo = GameInfo.Technologies[lastTech]
        local techName = Text.key(techInfo.Description)
        return joinClauses(Text.format("TXT_KEY_CIVVACCESS_STATUS_RESEARCH_DONE", techName, rate), era)
    end
    return joinClauses(Text.format("TXT_KEY_CIVVACCESS_STATUS_RESEARCH_NONE", rate), era)
end

-- Gold: GPT, total, trade-route slot use. The panel's negative-GPT visual
-- cue (red text) becomes the "minus" prefix in
-- TXT_KEY_CIVVACCESS_STATUS_GOLD_NEGATIVE so the sign is the first word.
-- Strategic-resource shortages live on the bare T line (turnLine) instead
-- of here, since they bear on what units can be built this turn.
local function goldLine()
    local player = Players[Game.GetActivePlayer()]
    local total = player:GetGold()
    local rate = player:CalculateGoldRate()
    local used = player:GetNumInternationalTradeRoutesUsed()
    local avail = player:GetNumInternationalTradeRoutesAvailable()
    if rate < 0 then
        return Text.formatPlural("TXT_KEY_CIVVACCESS_STATUS_GOLD_NEGATIVE", avail, -rate, total, used, avail)
    end
    return Text.formatPlural("TXT_KEY_CIVVACCESS_STATUS_GOLD_POSITIVE", avail, rate, total, used, avail)
end

-- Golden-age points gained per turn under VP's GAP model, in engine
-- hundredths: the three flat sources times 100 plus the already-times-100
-- city GAP, mirroring the composition VP's TopPanel displays next to the
-- progress meter. Callers floor /100 for display (the panel's
-- FormatIntegerTimes100) or keep the precision for the turns-until math.
-- VP-balance branches only; the getters are absent on vanilla.
local function gapPerTurnTimes100(player)
    return (player:GetHappinessForGAP() + player:GetGAPFromReligion() + player:GetGAPFromTraits()) * 100
        + player:GetGAPFromCitiesTimes100()
end

-- Happiness with golden age always trailing. User asked for fixed ordering
-- so the player's ear locks onto the same shape every press, regardless of
-- whether a golden age is currently running. The per-turn GAP rate rides the
-- progress form on every engine that surfaces one (VP and LekMod, via the
-- seam); vanilla returns no rate, and a zero rate adds no clause.
local function goldenAgeClause(player)
    local turns = player:GetGoldenAgeTurns()
    if turns > 0 then
        return Text.formatPlural("TXT_KEY_CIVVACCESS_STATUS_GA_ACTIVE", turns, turns)
    end
    local cur = player:GetGoldenAgeProgressMeter()
    local threshold = player:GetGoldenAgeProgressThreshold()
    local progress = Text.format("TXT_KEY_CIVVACCESS_STATUS_GA_PROGRESS", cur, threshold)
    local rate = EngineData.goldenAgePerTurn(player)
    if rate == nil or rate == 0 then
        return progress
    end
    if rate > 0 then
        return joinClauses(progress, Text.format("TXT_KEY_CIVVACCESS_STATUS_GA_RATE", rate))
    end
    return joinClauses(progress, Text.format("TXT_KEY_CIVVACCESS_STATUS_GA_RATE_NEGATIVE", -rate))
end

-- Per-luxury inventory: name + total copies for every luxury currently
-- providing happiness. Filters by GetHappinessFromLuxury > 0 so we list
-- only luxuries actually contributing (excludes lost sources, traded-
-- away inventory, unconnected resources). GetNumResourceAvailable with
-- include-imports=true reports total copies the player has access to,
-- which is the "how many do I have" reading. Empty when no luxuries
-- are connected so the headline doesn't grow a trailing clause.
local function luxuryInventoryClause(player)
    local items = {}
    for resource in GameInfo.Resources() do
        if player:GetHappinessFromLuxury(resource.ID) > 0 then
            local count = player:GetNumResourceAvailable(resource.ID, true)
            items[#items + 1] =
                Text.format("TXT_KEY_CIVVACCESS_STATUS_LUXURY_INVENTORY_ITEM", Text.key(resource.Description), count)
        end
    end
    if #items == 0 then
        return nil
    end
    return table.concat(items, ", ")
end

-- Spoken word per happinessSummary state tier. The bottom three mirror
-- the engine's empire-state getters; the top three are VP's top-panel
-- color tiers (the approval model's vocabulary -- vanilla's surplus model
-- formats through the STATUS_HAPPY / _UNHAPPY keys instead, which carry
-- the number).
local TIER_KEYS = {
    ecstatic = "TXT_KEY_CIVVACCESS_STATUS_TIER_ECSTATIC",
    happy = "TXT_KEY_CIVVACCESS_STATUS_TIER_HAPPY",
    content = "TXT_KEY_CIVVACCESS_STATUS_TIER_CONTENT",
    unhappy = "TXT_KEY_CIVVACCESS_STATUS_TIER_UNHAPPY",
    veryUnhappy = "TXT_KEY_CIVVACCESS_STATUS_TIER_VERY_UNHAPPY",
    superUnhappy = "TXT_KEY_CIVVACCESS_STATUS_TIER_SUPER_UNHAPPY",
}

local function happinessLine()
    if Game.IsOption(GameOptionTypes.GAMEOPTION_NO_HAPPINESS) then
        return Text.key("TXT_KEY_CIVVACCESS_STATUS_HAPPINESS_OFF")
    end
    local player = Players[Game.GetActivePlayer()]
    local s = EngineData.happinessSummary(player)
    local happinessClause
    if s.mode == "approval" then
        -- VP balance: the percent leads (the most-varying number), then
        -- the tier word the screen encodes as the percent's color, then
        -- the citizen counts the panel shows beside it.
        happinessClause = joinClauses(
            Text.format("TXT_KEY_CIVVACCESS_STATUS_APPROVAL", s.value),
            Text.key(TIER_KEYS[s.state]),
            Text.formatPlural(
                "TXT_KEY_CIVVACCESS_STATUS_CITIZEN_COUNTS",
                s.unhappyCitizens,
                s.happyCitizens,
                s.unhappyCitizens
            )
        )
    elseif s.state == "veryUnhappy" then
        happinessClause = Text.format("TXT_KEY_CIVVACCESS_STATUS_VERY_UNHAPPY", -s.value)
    elseif s.state == "unhappy" then
        happinessClause = Text.format("TXT_KEY_CIVVACCESS_STATUS_UNHAPPY", -s.value)
    else
        happinessClause = Text.format("TXT_KEY_CIVVACCESS_STATUS_HAPPY", s.value)
    end
    return joinClauses(happinessClause, goldenAgeClause(player), luxuryInventoryClause(player))
end

local function faithLine()
    if Game.IsOption(GameOptionTypes.GAMEOPTION_NO_RELIGION) then
        return Text.key("TXT_KEY_CIVVACCESS_STATUS_FAITH_OFF")
    end
    local player = Players[Game.GetActivePlayer()]
    return Text.format("TXT_KEY_CIVVACCESS_STATUS_FAITH", player:GetTotalFaithPerTurn(), player:GetFaith())
end

-- Policy / culture: turns-to-next-policy is computed here rather than
-- spoken as a raw progress fraction because the player's actual question
-- is "how many turns until I can pick another". Math.ceil so a fractional
-- turn always rounds up - matches how the engine's tooltip rounds.
local function policyLine()
    if Game.IsOption(GameOptionTypes.GAMEOPTION_NO_POLICIES) then
        return Text.key("TXT_KEY_CIVVACCESS_STATUS_POLICY_OFF")
    end
    local player = Players[Game.GetActivePlayer()]
    local rate = player:GetTotalJONSCulturePerTurn()
    local cost = player:GetNextPolicyCost()
    if cost <= 0 then
        return Text.format("TXT_KEY_CIVVACCESS_STATUS_POLICY_NONE_LEFT", rate)
    end
    local stored = player:GetJONSCulture()
    local needed = cost - stored
    if needed < 0 then
        needed = 0
    end
    local turns
    if rate <= 0 then
        -- No culture coming in. The engine displays "never" by hiding the
        -- counter; we say "no culture" so the rate=0 case is audible
        -- instead of speaking a misleading turn count.
        return Text.format("TXT_KEY_CIVVACCESS_STATUS_POLICY_STALLED", stored, cost)
    end
    turns = math.ceil(needed / rate)
    return Text.formatPlural("TXT_KEY_CIVVACCESS_STATUS_POLICY", turns, rate, turns)
end

-- Influential-civ count for cultural-victory tracking. Iterates the major-
-- civ slots, filters to alive non-minor others, and counts those at
-- INFLUENCE_LEVEL_INFLUENTIAL or higher (Influential plus Dominant).
-- Within-reach threshold (gap <= 2) names the denominator so the player
-- hears the exact gap to a culture victory; below that it speaks a count
-- only.
local function influentialStats(player, activeID)
    local count = 0
    local total = 0
    for i = 0, GameDefines.MAX_CIV_PLAYERS - 1 do
        local other = Players[i]
        if other ~= nil and i ~= activeID and other:IsAlive() and not other:IsMinorCiv() then
            total = total + 1
            local lvl = player:GetInfluenceLevel(i)
            if lvl ~= nil and lvl >= InfluenceLevelTypes.INFLUENCE_LEVEL_INFLUENTIAL then
                count = count + 1
            end
        end
    end
    return count, total
end

local function tourismLine()
    local activeID = Game.GetActivePlayer()
    local player = Players[activeID]
    local rate = EngineData.tourism(player)
    local count, total = influentialStats(player, activeID)
    if count == 0 then
        return Text.format("TXT_KEY_CIVVACCESS_STATUS_TOURISM", rate)
    end
    if total - count <= 2 then
        return Text.formatPlural("TXT_KEY_CIVVACCESS_STATUS_TOURISM_WITHIN_REACH", total, rate, count, total)
    end
    return Text.formatPlural("TXT_KEY_CIVVACCESS_STATUS_TOURISM_INFLUENTIAL", count, rate, count)
end

-- Detail builder. Items are joined with ", " inside a section, sections
-- with ". " between them. Pass a label to section() to prefix the next
-- non-empty section with "{Label}: " so the listener hears an explicit
-- topic transition; sections whose first item is already a topic-labeled
-- engine sentence (e.g. TXT_KEY_TP_UNHAPPINESS_TOTAL leads with "X total
-- Unhappiness from all sources") leave the label unset and rely on the
-- engine's own anchor. Empty sections are pruned so a conditional block
-- leaves no orphan delimiter.
local function newDetail()
    local sections = { { items = {}, label = nil } }
    local self = {}
    function self.section(label)
        local cur = sections[#sections]
        if #cur.items > 0 then
            sections[#sections + 1] = { items = {}, label = label }
        else
            cur.label = label
        end
    end
    function self.add(s)
        if s == nil or s == "" then
            return
        end
        local cur = sections[#sections]
        cur.items[#cur.items + 1] = s
    end
    -- Engine TXT_KEY_TP_* strings end in their own punctuation - most in
    -- ".", a few in ":". Stripping it here lets the joiners (", " between
    -- items, ". " between sections) read cleanly; otherwise we produce
    -- ".," and ".." runs in the spoken stream.
    local function trimTail(s)
        return (s:gsub("[%s%.;:]+$", ""))
    end
    function self.compose()
        local parts = {}
        for _, sec in ipairs(sections) do
            if #sec.items > 0 then
                local cleaned = {}
                for _, item in ipairs(sec.items) do
                    local t = trimTail(item)
                    if t ~= "" then
                        cleaned[#cleaned + 1] = t
                    end
                end
                local body = table.concat(cleaned, ", ")
                if sec.label ~= nil and sec.label ~= "" then
                    parts[#parts + 1] = sec.label .. ": " .. body
                else
                    parts[#parts + 1] = body
                end
            end
        end
        return table.concat(parts, ". ")
    end
    return self
end

local function noBasicHelp()
    return OptionsManager ~= nil and OptionsManager.IsNoBasicHelp ~= nil and OptionsManager.IsNoBasicHelp()
end

-- Per-city cost percent, as text. The Community Patch engines carry these to
-- hundredths, so the raw number can be 3.75; mirroring their own
-- FormatCityCostPercentHundredths keeps the spoken value at the tooltip's
-- precision -- whole numbers bare, tenths to one decimal, finer to two --
-- rather than letting float noise reach the screen reader.
local function cityCostPercentText(percent)
    local hundredths = math.floor(percent * 100 + 0.5)
    if hundredths % 100 == 0 then
        return tostring(math.floor(hundredths / 100))
    end
    if hundredths % 10 == 0 then
        return string.format("%.1f", hundredths / 100)
    end
    return string.format("%.2f", hundredths / 100)
end

-- Anarchy prefix. Engine handlers prepend this above the headline; bare keys
-- never speak it, so it is purely additive on Shift readouts.
local function anarchyPrefix(player)
    if not player:IsAnarchy() then
        return nil
    end
    return Text.format("TXT_KEY_TP_ANARCHY", player:GetAnarchyNumTurns())
end

-- Research detail. Mirrors ScienceTipHandler: skip TXT_KEY_TP_SCIENCE (the
-- rate already in bare R) and keep every per-source breakdown plus the
-- TECH_CITY_COST basic-help trailer. Section order matches the engine.
local function researchDetail()
    if Game.IsOption(GameOptionTypes.GAMEOPTION_NO_SCIENCE) then
        return ""
    end
    local player = Players[Game.GetActivePlayer()]
    local d = newDetail()
    d.add(anarchyPrefix(player))
    d.section()

    local fromBudgetDeficit = player:GetScienceFromBudgetDeficitTimes100()
    if fromBudgetDeficit ~= 0 then
        d.add(Text.format("TXT_KEY_TP_SCIENCE_FROM_BUDGET_DEFICIT", fromBudgetDeficit / 100))
    end
    local fromCities = player:GetScienceFromCitiesTimes100(true)
    if fromCities ~= 0 then
        d.add(Text.format("TXT_KEY_TP_SCIENCE_FROM_CITIES", fromCities / 100))
    end
    local fromTrade = player:GetScienceFromCitiesTimes100(false) - fromCities
    if fromTrade ~= 0 then
        d.add(Text.format("TXT_KEY_TP_SCIENCE_FROM_ITR", fromTrade / 100))
    end
    local fromOthers = player:GetScienceFromOtherPlayersTimes100()
    if fromOthers ~= 0 then
        d.add(Text.format("TXT_KEY_TP_SCIENCE_FROM_MINORS", fromOthers / 100))
    end
    local fromHappiness = player:GetScienceFromHappinessTimes100()
    if fromHappiness ~= 0 then
        d.add(Text.format("TXT_KEY_TP_SCIENCE_FROM_HAPPINESS", fromHappiness / 100))
    end
    local fromRAs = player:GetScienceFromResearchAgreementsTimes100()
    if fromRAs ~= 0 then
        d.add(Text.format("TXT_KEY_TP_SCIENCE_FROM_RESEARCH_AGREEMENTS", fromRAs / 100))
    end

    -- Community Patch adds per-turn science sources vanilla's tooltip never
    -- shows. CP-only getters, gated on the capability probe; inert on vanilla.
    -- Mirrors VP's ScienceTipHandler, which lists only flat per-turn amounts
    -- here -- rate modifiers belong to the tech-cost breakdown, not this list.
    if Game.IsCustomModOption ~= nil then
        local fromVassals = player:GetYieldPerTurnFromVassalsTimes100(YieldTypes.YIELD_SCIENCE) / 100
        if fromVassals ~= 0 then
            d.add(Text.format("TXT_KEY_TP_SCIENCE_VASSALS", fromVassals))
        end
        local fromAnnexed = player:GetSciencePerTurnFromAnnexedMinors()
        if fromAnnexed ~= 0 then
            d.add(Text.format("TXT_KEY_TP_SCIENCE_FROM_ANNEXED_MINORS", fromAnnexed))
        end
        local fromReligion = player:GetYieldPerTurnFromReligion(YieldTypes.YIELD_SCIENCE)
        if fromReligion ~= 0 then
            d.add(Text.format("TXT_KEY_SCIENCE_FROM_RELIGION", fromReligion))
        end
        local fromMinors = player:GetSciencePerTurnFromMinorCivs()
        if fromMinors ~= 0 then
            d.add(Text.format("TXT_KEY_SCIENCE_FROM_MINORS", fromMinors))
        end
        local fromEspionage = (
            player:GetYieldPerTurnFromEspionageEvents(YieldTypes.YIELD_SCIENCE, true)
            - player:GetYieldPerTurnFromEspionageEvents(YieldTypes.YIELD_SCIENCE, false)
        ) + player:GetSciencePerTurnFromPassiveSpyBonusesTimes100() / 100
        if fromEspionage > 0 then
            d.add(Text.format("TXT_KEY_TP_SCIENCE_FROM_ESPIONAGE_POSITIVE", fromEspionage))
        elseif fromEspionage < 0 then
            d.add(Text.format("TXT_KEY_TP_SCIENCE_FROM_ESPIONAGE_NEGATIVE", fromEspionage))
        end
    end

    if not noBasicHelp() then
        d.section(Text.key(LABEL_HELP))
        local techID = player:GetCurrentResearch()

        -- The Community Patch tooltip's cost-divisor block: what is making the
        -- current tech cheaper, and by how much. Absent on engines without the
        -- breakdown bindings, and skipped whole when nothing is discounting.
        -- The header carries no data of its own, so it leads as a plain item
        -- and the reductions follow.
        local discounts = EngineData.techDiscounts(player, techID)
        if discounts ~= nil then
            local reductions = {}
            if discounts.catchupPercent > 0 then
                reductions[#reductions + 1] = Text.format(
                    "TXT_KEY_TP_TECH_CATCHUP_DISCOUNT",
                    cityCostPercentText(discounts.catchupPercent),
                    discounts.knownWithTech,
                    discounts.totalKnown
                )
            end
            if discounts.prereqPercent > 0 then
                reductions[#reductions + 1] =
                    Text.format("TXT_KEY_TP_TECH_PREREQ_DISCOUNT", cityCostPercentText(discounts.prereqPercent))
            end
            if discounts.scholarPercent > 0 then
                reductions[#reductions + 1] =
                    Text.format("TXT_KEY_TP_TECH_SCHOLAR_DISCOUNT", cityCostPercentText(discounts.scholarPercent))
            end
            if discounts.alliesPercent > 0 then
                reductions[#reductions + 1] = Text.format(
                    "TXT_KEY_TP_TECH_ALLIES_DISCOUNT",
                    cityCostPercentText(discounts.alliesPercent),
                    discounts.alliedCityStates
                )
            end
            if #reductions > 0 then
                d.add(Text.key("TXT_KEY_TP_TECH_DISCOUNT_HEADER"))
                for _, line in ipairs(reductions) do
                    d.add(line)
                end
            end
        end

        -- TXT_KEY_TP_TECH_CITY_COST is a one-sentence explainer that
        -- carries one data value (the percent). Short mod-authored form
        -- delivers the data without the rules wrapper.
        d.add(
            Text.format(
                "TXT_KEY_CIVVACCESS_STATUS_TECH_CITY_COST",
                cityCostPercentText(EngineData.techCostPerCityPercent())
            )
        )
        -- What the empire's size is actually costing on the current tech, and
        -- what one more city would add. The engine's own detail line; the
        -- next-city figure is what makes an expansion decision answerable.
        local cityCost = EngineData.techCityCost(player, techID)
        if cityCost ~= nil and cityCost.totalCost ~= nil then
            d.add(
                Text.format(
                    "TXT_KEY_TP_TECH_CITY_COST_DETAIL",
                    cityCost.totalCost,
                    cityCost.baseCost,
                    cityCost.cityCost,
                    cityCost.nextCityDelta,
                    cityCostPercentText(cityCost.cityPercent),
                    cityCostPercentText(cityCost.nextCityPercent),
                    cityCost.cityCount
                )
            )
        end
    end
    return d.compose()
end

-- Gold detail. Mirrors GoldTipHandler: skip TXT_KEY_TP_AVAILABLE_GOLD (the
-- treasury, in bare G) and TXT_KEY_TP_TOTAL_INCOME (the GPT, in bare G);
-- keep the per-source income breakdown, the expense block, the
-- LOSING_SCIENCE_FROM_DEFICIT warning when applicable, and the basic-help
-- trailer.
local function goldDetail()
    local player = Players[Game.GetActivePlayer()]
    local d = newDetail()
    d.add(anarchyPrefix(player))

    local fromOthers = player:GetGoldPerTurnFromDiplomacy()
    local toOthers = 0
    if fromOthers < 0 then
        toOthers = -fromOthers
        fromOthers = 0
    end
    local fromReligion = player:GetGoldPerTurnFromReligion()
    local tradeRouteGold = (player:GetGoldFromCitiesTimes100() - player:GetGoldFromCitiesMinusTradeRoutesTimes100())
        / 100
    local fromCities = player:GetGoldFromCitiesMinusTradeRoutesTimes100() / 100
    local cityConnectionGold = player:GetCityConnectionGoldTimes100() / 100
    local traitGold = player:GetGoldPerTurnFromTraits()

    -- Community Patch adds income and expense sources vanilla's gold tooltip
    -- never shows (internal trade routes, City-State and annexed-minor gold,
    -- vassal income / tax, two-way espionage gold, vassal maintenance). The
    -- getters exist only on the CP DLL, so the whole set is gated on the CP
    -- capability probe and stays inert on vanilla. Mirrors VP's GoldTipHandler.
    local internalRouteGold, minorGold, annexedMinorsGold = 0, 0, 0
    local vassalsGold, vassalTaxGold, espionageIncoming = 0, 0, 0
    local vassalMaint, vassalTaxExpense, espionageExpense = 0, 0, 0
    if Game.IsCustomModOption ~= nil then
        internalRouteGold = player:GetInternalTradeRouteGoldBonus()
        minorGold = player:GetGoldPerTurnFromMinorCivs()
        annexedMinorsGold = player:GetGoldPerTurnFromAnnexedMinors()
        vassalsGold = player:GetYieldPerTurnFromVassalsTimes100(YieldTypes.YIELD_GOLD) / 100
        vassalTaxGold = math.floor(player:GetMyShareOfVassalTaxes() / 100)
        espionageIncoming = player:GetYieldPerTurnFromEspionageEvents(YieldTypes.YIELD_GOLD, true)
        vassalMaint = player:GetVassalGoldMaintenance()
        vassalTaxExpense = player:GetExpensePerTurnFromVassalTaxes()
        espionageExpense = player:GetYieldPerTurnFromEspionageEvents(YieldTypes.YIELD_GOLD, false)
    end

    d.section(Text.key(LABEL_INCOME))
    d.add(Text.format("TXT_KEY_TP_CITY_OUTPUT", fromCities))
    d.add(Text.format("TXT_KEY_TP_GOLD_FROM_CITY_CONNECTIONS", math.floor(cityConnectionGold)))
    d.add(Text.format("TXT_KEY_TP_GOLD_FROM_ITR", math.floor(tradeRouteGold)))
    if math.floor(traitGold) > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_FROM_TRAITS", math.floor(traitGold)))
    end
    if internalRouteGold > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_FROM_INTERNAL_TRADE", internalRouteGold))
    end
    if fromOthers > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_FROM_OTHERS", fromOthers))
    end
    if fromReligion > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_FROM_RELIGION", fromReligion))
    end
    if vassalsGold > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_VASSALS", vassalsGold))
    end
    if vassalTaxGold > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_VASSAL_TAX", vassalTaxGold))
    end
    if minorGold > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_FROM_MINORS", minorGold))
    end
    if annexedMinorsGold > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_FROM_ANNEXED_MINORS", annexedMinorsGold))
    end
    if espionageIncoming > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_FROM_ESPIONAGE_INCOMING", espionageIncoming))
    end

    local unitCost = player:CalculateUnitCost()
    local unitSupply = EngineData.unitSupplyCost(player)
    local buildingMaint = player:GetBuildingGoldMaintenance()
    local improvementMaint = player:GetImprovementGoldMaintenance()
    local totalExpenses = unitCost
        + unitSupply
        + buildingMaint
        + improvementMaint
        + toOthers
        + vassalMaint
        + vassalTaxExpense
        + espionageExpense

    d.section()
    d.add(Text.format("TXT_KEY_TP_TOTAL_EXPENSES", totalExpenses))
    if unitCost ~= 0 then
        d.add(Text.format("TXT_KEY_TP_UNIT_MAINT", unitCost))
    end
    if unitSupply ~= 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_UNIT_SUPPLY", unitSupply))
    end
    if buildingMaint ~= 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_BUILDING_MAINT", buildingMaint))
    end
    if improvementMaint ~= 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_TILE_MAINT", improvementMaint))
    end
    if toOthers > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_TO_OTHERS", toOthers))
    end
    if vassalMaint > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_VASSAL_MAINT", vassalMaint))
    end
    if vassalTaxExpense > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_VASSAL_TAX", vassalTaxExpense))
    end
    if espionageExpense > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLD_FROM_ESPIONAGE_OUTGOING", espionageExpense))
    end

    local fTotalIncome = fromCities
        + fromOthers
        + cityConnectionGold
        + fromReligion
        + tradeRouteGold
        + traitGold
        + internalRouteGold
        + minorGold
        + annexedMinorsGold
        + vassalsGold
        + vassalTaxGold
        + espionageIncoming
    if fTotalIncome + player:GetGold() < 0 then
        d.section()
        d.add(Text.key("TXT_KEY_TP_LOSING_SCIENCE_FROM_DEFICIT"))
    end

    if not noBasicHelp() then
        d.section(Text.key(LABEL_HELP))
        d.add(Text.key("TXT_KEY_TP_GOLD_EXPLANATION"))
    end
    return d.compose()
end

-- Per-luxury-resource breakdown for happinessDetail's resources line.
-- Mirrors HappinessTipHandler's GameInfo.Resources iteration verbatim,
-- including the variety bonus, the per-luxury extra, and the catch-all
-- misc bucket.
local function happinessResourceItems(player, resourcesHappiness, extraLuxuryHappiness)
    local items = {}
    local baseFromResources = 0
    local numHappinessResources = 0
    for resource in GameInfo.Resources() do
        local h = player:GetHappinessFromLuxury(resource.ID)
        if h > 0 then
            items[#items + 1] = "+"
                .. Text.format("TXT_KEY_TP_HAPPINESS_EACH_RESOURCE", h, resource.IconString, resource.Description)
            numHappinessResources = numHappinessResources + 1
            baseFromResources = baseFromResources + h
        end
    end
    local fromVariety = player:GetHappinessFromResourceVariety()
    if fromVariety > 0 then
        items[#items + 1] = "+" .. Text.format("TXT_KEY_TP_HAPPINESS_RESOURCE_VARIETY", fromVariety)
    end
    if extraLuxuryHappiness >= 1 then
        items[#items + 1] = "+"
            .. Text.format("TXT_KEY_TP_HAPPINESS_EXTRA_PER_RESOURCE", extraLuxuryHappiness, numHappinessResources)
    end
    local misc = resourcesHappiness - baseFromResources - fromVariety - (extraLuxuryHappiness * numHappinessResources)
    if misc > 0 then
        items[#items + 1] = "+" .. Text.format("TXT_KEY_TP_HAPPINESS_OTHER_SOURCES", misc)
    end
    return items
end

-- Golden-age portion of happinessDetail. Mirrors GoldenAgeTipHandler: skip
-- the headline (NOW or PROGRESS line) and keep the addition / loss line, the
-- effect description, and the Brazil carnival modifier when active.
-- surplus is the happinessSummary value (this segment only runs on the
-- surplus model, where the golden-age meter fills from excess happiness).
local function goldenAgeDetailSegments(player, d, surplus)
    if player:GetGoldenAgeTurns() <= 0 then
        if surplus >= 0 then
            d.add(Text.format("TXT_KEY_TP_GOLDEN_AGE_ADDITION", surplus))
        else
            d.add(Text.format("TXT_KEY_TP_GOLDEN_AGE_LOSS", -surplus))
        end
    end
    -- The engine renders TXT_KEY_TP_GOLDEN_AGE_EFFECT unconditionally;
    -- it's pure rules explainer with no current-state data, so for our
    -- experienced listeners we gate it the same way the dedicated
    -- *_EXPLANATION trailers are gated.
    if not noBasicHelp() then
        d.section()
        if player:IsGoldenAgeCultureBonusDisabled() then
            d.add(Text.key("TXT_KEY_TP_GOLDEN_AGE_EFFECT_NO_CULTURE"))
        else
            d.add(Text.key("TXT_KEY_TP_GOLDEN_AGE_EFFECT"))
        end
    end
    if player:GetGoldenAgeTurns() > 0 and player:GetGoldenAgeTourismModifier() > 0 then
        d.section()
        d.add(Text.key("TXT_KEY_TP_CARNIVAL_EFFECT"))
    end
end

-- VP-balance golden-age segments. Bare H already speaks the meter and the
-- per-turn rate, so the detail adds the estimated turns to the next
-- golden age (the engine tooltip's math: remaining points over the exact
-- per-turn rate), the per-source GAP addition lines, then the effect /
-- carnival texts with the same gating as the vanilla segments.
local function vpGoldenAgeDetailSegments(player, d)
    local rateTimes100 = gapPerTurnTimes100(player)
    if player:GetGoldenAgeTurns() <= 0 and rateTimes100 > 0 then
        local remaining = player:GetGoldenAgeProgressThreshold() - player:GetGoldenAgeProgressMeterTimes100() / 100
        local turnsUntil = math.max(0, math.ceil(remaining / (rateTimes100 / 100)))
        d.add(Text.format("TXT_KEY_TOP_PANEL_TURNS_UNTIL_GOLDEN_AGE", turnsUntil))
    end
    local fromHappiness = player:GetHappinessForGAP()
    if fromHappiness >= 0 then
        d.add(Text.format("TXT_KEY_TP_GOLDEN_AGE_ADDITION", fromHappiness))
    else
        d.add(Text.format("TXT_KEY_TP_GOLDEN_AGE_LOSS", -fromHappiness))
    end
    local fromReligion = player:GetGAPFromReligion()
    if fromReligion > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLDEN_AGE_ADDITION_RELIGION", fromReligion))
    end
    local fromTraits = player:GetGAPFromTraits()
    if fromTraits > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLDEN_AGE_ADDITION_TRAIT", fromTraits))
    end
    local fromCities = math.floor(player:GetGAPFromCitiesTimes100() / 100)
    if fromCities > 0 then
        d.add(Text.format("TXT_KEY_TP_GOLDEN_AGE_ADDITION_CITIES", fromCities))
    end
    if not noBasicHelp() then
        d.section()
        if player:IsGoldenAgeCultureBonusDisabled() then
            d.add(Text.key("TXT_KEY_TP_GOLDEN_AGE_EFFECT_NO_CULTURE"))
        else
            d.add(Text.key("TXT_KEY_TP_GOLDEN_AGE_EFFECT"))
        end
    end
    if player:GetGoldenAgeTurns() > 0 and player:GetGoldenAgeTourismModifier() > 0 then
        d.section()
        d.add(Text.key("TXT_KEY_TP_CARNIVAL_EFFECT"))
    end
end

-- VP-balance Shift+H. Mirrors VP's TopPanel HappinessTipHandler segment
-- for segment (engine keys verbatim, conditional rows on the same
-- predicates), then the VP golden-age tooltip. Skip rules as on vanilla:
-- the approval headline, citizen counts, and golden-age progress + rate
-- that bare H already speaks are dropped. Amounts are flat citizen
-- counts under the citizen-needs model -- no times-100 division, unlike
-- the vanilla branch's getters.
local function vpHappinessDetail(player, s)
    local d = newDetail()

    -- Empire state warning; VP swaps in the NO_REBELS variants when
    -- barbarians are off (rebel spawns can't happen).
    local noBarbs = Game.IsOption(GameOptionTypes.GAMEOPTION_NO_BARBARIANS)
    if player:IsEmpireSuperUnhappy() then
        d.add(Text.key(noBarbs and "TXT_KEY_TP_EMPIRE_SUPER_UNHAPPY_NO_REBELS" or "TXT_KEY_TP_EMPIRE_SUPER_UNHAPPY"))
    elseif player:IsEmpireVeryUnhappy() then
        d.add(Text.key(noBarbs and "TXT_KEY_TP_EMPIRE_VERY_UNHAPPY_NO_REBELS" or "TXT_KEY_TP_EMPIRE_VERY_UNHAPPY"))
    elseif player:IsEmpireUnhappy() then
        d.add(Text.key("TXT_KEY_TP_EMPIRE_UNHAPPY"))
    end
    -- Active empire penalties (growth, settler production, combat
    -- strength) -- live whenever approval is below the unhappy threshold;
    -- same predicate as the engine tooltip.
    if player:GetUnhappinessGrowthPenalty() ~= 0 then
        d.add(
            Text.format(
                "TXT_KEY_TP_UNHAPPINESS_EMPIRE_PENALTIES",
                -player:GetUnhappinessGrowthPenalty(),
                -player:GetUnhappinessSettlerCostPenalty(),
                -player:GetUnhappinessCombatStrengthPenalty()
            )
        )
    end

    local function addRow(amount, key, extra)
        if amount ~= 0 then
            if extra ~= nil then
                d.add(Text.format(key, amount, extra))
            else
                d.add(Text.format(key, amount))
            end
        end
    end

    d.section()
    d.add(Text.format("TXT_KEY_TP_HAPPINESS_SOURCES", s.happyCitizens))
    if s.happyCitizens ~= 0 then
        addRow(
            player:GetBonusHappinessFromLuxuriesFlat(),
            "TXT_KEY_TP_HAPPINESS_RESOURCE_CITY",
            player:GetBonusHappinessFromLuxuriesFlatForUI()
        )
        addRow(player:GetHappinessFromNaturalWonders(), "TXT_KEY_TP_HAPPINESS_NATURAL_WONDERS")
        addRow(player:GetHappinessFromImprovements(), "TXT_KEY_TP_HAPPINESS_IMPROVEMENTS")
        addRow(player:GetHappinessFromReligion(), "TXT_KEY_TP_HAPPINESS_STATE_RELIGION_VP")
        addRow(player:GetHappinessFromLeagues(), "TXT_KEY_TP_HAPPINESS_LEAGUES")
        addRow(player:GetEventHappiness(), "TXT_KEY_TP_HAPPINESS_EVENT")
        addRow(player:GetHappinessFromMilitaryUnits(), "TXT_KEY_TP_HAPPINESS_MILITARY_UNITS")
        addRow(player:GetHappinessFromTradeRoutes(), "TXT_KEY_TP_HAPPINESS_CONNECTED_CITIES")
        addRow(player:GetHappinessFromMinorCivs(), "TXT_KEY_TP_HAPPINESS_CITY_STATE_FRIENDSHIP")
        addRow(player:GetHappinessFromAnnexedMinors(), "TXT_KEY_TP_HAPPINESS_FROM_ANNEXED_MINORS")
        addRow(player:GetHappinessFromVassals(), "TXT_KEY_TP_HAPPINESS_VASSALS")
        addRow(player:GetHappinessFromWarsWithMajors(), "TXT_KEY_TP_HAPPINESS_WAR_WITH_MAJORS")
        addRow(player:GetHandicapHappiness(), "TXT_KEY_TP_HAPPINESS_DIFFICULTY_LEVEL")
        addRow(player:GetEmpireHappinessFromCities(), "TXT_KEY_TP_HAPPINESS_CITY_LOCAL")
    end

    d.section()
    d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_TOTAL", s.unhappyCitizens))
    if s.unhappyCitizens ~= 0 then
        addRow(player:GetUnhappinessFromWarWeariness(), "TXT_KEY_TP_UNHAPPINESS_WAR_WEARINESS")
        addRow(player:GetUnhappinessFromPublicOpinion(), "TXT_KEY_TP_UNHAPPINESS_PUBLIC_OPINION")
        addRow(player:GetUnhappinessFromOccupiedCities(), "TXT_KEY_TP_UNHAPPINESS_OCCUPIED_POPULATION")
        addRow(player:GetUnhappinessFromPuppetCityPopulation(), "TXT_KEY_TP_UNHAPPINESS_PUPPET_CITIES")
        addRow(player:GetUnhappinessFromFamine(), "TXT_KEY_TP_UNHAPPINESS_FAMINE")
        addRow(player:GetUnhappinessFromPillagedTiles(), "TXT_KEY_TP_UNHAPPINESS_PILLAGED")
        addRow(player:GetUnhappinessFromIsolation(), "TXT_KEY_TP_UNHAPPINESS_ISOLATION")
        addRow(player:GetUnhappinessFromUnits(), "TXT_KEY_TP_UNHAPPINESS_UNITS")
        addRow(player:GetUnhappinessFromDistress(), "TXT_KEY_TP_UNHAPPINESS_DISTRESS")
        addRow(player:GetUnhappinessFromPoverty(), "TXT_KEY_TP_UNHAPPINESS_POVERTY")
        addRow(player:GetUnhappinessFromIlliteracy(), "TXT_KEY_TP_UNHAPPINESS_ILLITERACY")
        addRow(player:GetUnhappinessFromBoredom(), "TXT_KEY_TP_UNHAPPINESS_BOREDOM")
        addRow(player:GetUnhappinessFromReligiousUnrest(), "TXT_KEY_TP_UNHAPPINESS_RELIGIOUS_UNREST")
        addRow(player:GetUnhappinessFromCitySpecialists(), "TXT_KEY_TP_UNHAPPINESS_SPECIALISTS")
        addRow(player:GetUnhappinessFromPuppetCitySpecialists(), "TXT_KEY_TP_UNHAPPINESS_PUPPET_CITIES_SPECIALISTS")
        addRow(player:GetUnhappinessFromBuildings(), "TXT_KEY_TP_UNHAPPINESS_BUILDINGS")
    end

    if not noBasicHelp() then
        d.section(Text.key(LABEL_HELP))
        d.add(Text.key("TXT_KEY_TP_HAPPINESS_EXPLANATION"))
    end

    d.section(Text.key(LABEL_GOLDEN_AGE))
    vpGoldenAgeDetailSegments(player, d)
    return d.compose()
end

-- Happiness detail. Mirrors HappinessTipHandler then folds in
-- GoldenAgeTipHandler at the end (since bare H reads both happiness and
-- golden-age headlines, the detail extends both). Skips total happiness /
-- unhappiness lines and the golden-age NOW / PROGRESS lines; keeps the
-- VERY_UNHAPPY warning, the source / unhappiness breakdowns, the basic-help
-- trailer, and the golden-age addition / effect / carnival lines. The VP
-- balance model branches to vpHappinessDetail, which mirrors VP's tooltip
-- instead.
local function happinessDetail()
    if Game.IsOption(GameOptionTypes.GAMEOPTION_NO_HAPPINESS) then
        return ""
    end
    local player = Players[Game.GetActivePlayer()]
    local summary = EngineData.happinessSummary(player)
    if summary.mode == "approval" then
        return vpHappinessDetail(player, summary)
    end
    local d = newDetail()

    if player:IsEmpireVeryUnhappy() then
        if player:IsEmpireSuperUnhappy() then
            d.add(Text.key("TXT_KEY_TP_EMPIRE_SUPER_UNHAPPY"))
            d.section()
        end
        d.add(Text.key("TXT_KEY_TP_EMPIRE_VERY_UNHAPPY"))
    elseif player:IsEmpireUnhappy() then
        d.add(Text.key("TXT_KEY_TP_EMPIRE_UNHAPPY"))
    end

    local policiesHappiness = EngineData.happinessFromPolicies(player)
    local resourcesHappiness = player:GetHappinessFromResources()
    local extraLuxuryHappiness = player:GetExtraHappinessPerLuxury()
    local cityHappiness = player:GetHappinessFromCities()
    local buildingHappiness = EngineData.happinessFromBuildings(player)
    local tradeRouteHappiness = player:GetHappinessFromTradeRoutes()
    local religionHappiness = player:GetHappinessFromReligion()
    local naturalWonderHappiness = player:GetHappinessFromNaturalWonders()
    local extraHappinessPerCity = player:GetExtraHappinessPerCity() * player:GetNumCities()
    local minorCivHappiness = player:GetHappinessFromMinorCivs()
    local leagueHappiness = player:GetHappinessFromLeagues()
    local handicapHappiness = player:GetHappiness()
        - policiesHappiness
        - resourcesHappiness
        - cityHappiness
        - buildingHappiness
        - tradeRouteHappiness
        - religionHappiness
        - naturalWonderHappiness
        - minorCivHappiness
        - extraHappinessPerCity
        - leagueHappiness
    local totalHappiness = policiesHappiness
        + resourcesHappiness
        + cityHappiness
        + buildingHappiness
        + minorCivHappiness
        + handicapHappiness
        + tradeRouteHappiness
        + religionHappiness
        + naturalWonderHappiness
        + extraHappinessPerCity
        + leagueHappiness

    d.section()
    d.add(Text.format("TXT_KEY_TP_HAPPINESS_SOURCES", totalHappiness))
    d.add(Text.format("TXT_KEY_TP_HAPPINESS_FROM_RESOURCES", resourcesHappiness))
    for _, item in ipairs(happinessResourceItems(player, resourcesHappiness, extraLuxuryHappiness)) do
        d.add(item)
    end
    d.add(Text.format("TXT_KEY_TP_HAPPINESS_CITIES", cityHappiness))
    if policiesHappiness >= 0 then
        d.add(Text.format("TXT_KEY_TP_HAPPINESS_POLICIES", policiesHappiness))
    end
    d.add(Text.format("TXT_KEY_TP_HAPPINESS_BUILDINGS", buildingHappiness))
    if tradeRouteHappiness ~= 0 then
        d.add(Text.format("TXT_KEY_TP_HAPPINESS_CONNECTED_CITIES", tradeRouteHappiness))
    end
    if religionHappiness ~= 0 then
        d.add(Text.format("TXT_KEY_TP_HAPPINESS_STATE_RELIGION", religionHappiness))
    end
    if naturalWonderHappiness ~= 0 then
        d.add(Text.format("TXT_KEY_TP_HAPPINESS_NATURAL_WONDERS", naturalWonderHappiness))
    end
    if extraHappinessPerCity ~= 0 then
        d.add(Text.format("TXT_KEY_TP_HAPPINESS_CITY_COUNT", extraHappinessPerCity))
    end
    if minorCivHappiness ~= 0 then
        d.add(Text.format("TXT_KEY_TP_HAPPINESS_CITY_STATE_FRIENDSHIP", minorCivHappiness))
    end
    if leagueHappiness ~= 0 then
        d.add(Text.format("TXT_KEY_TP_HAPPINESS_LEAGUES", leagueHappiness))
    end
    d.add(Text.format("TXT_KEY_TP_HAPPINESS_DIFFICULTY_LEVEL", handicapHappiness))

    local totalUnhappiness = player:GetUnhappiness()
    local fromUnits = Locale.ToNumber(player:GetUnhappinessFromUnits() / 100, "#.##")
    local fromCityCount = Locale.ToNumber(EngineData.unhappinessFromCityCount(player) / 100, "#.##")
    local fromCapturedCities = Locale.ToNumber(EngineData.unhappinessFromCapturedCityCount(player) / 100, "#.##")
    local fromPuppets = player:GetUnhappinessFromPuppetCityPopulation()
    local fromSpecialists = player:GetUnhappinessFromCitySpecialists()
    local popOnly = EngineData.unhappinessFromCityPopulation(player) - fromSpecialists - fromPuppets
    local fromPop = Locale.ToNumber(popOnly / 100, "#.##")
    local fromOccupied = Locale.ToNumber(player:GetUnhappinessFromOccupiedCities() / 100, "#.##")
    local publicOpinion = player:GetUnhappinessFromPublicOpinion()

    d.section()
    d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_TOTAL", totalUnhappiness))
    d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_CITY_COUNT", fromCityCount))
    if fromCapturedCities ~= "0" then
        d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_CAPTURED_CITY_COUNT", fromCapturedCities))
    end
    d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_POPULATION", fromPop))
    if fromPuppets > 0 then
        d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_PUPPET_CITIES", fromPuppets / 100))
    end
    if fromSpecialists > 0 then
        d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_SPECIALISTS", fromSpecialists / 100))
    end
    if fromOccupied ~= "0" then
        d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_OCCUPIED_POPULATION", fromOccupied))
    end
    if fromUnits ~= "0" then
        d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_UNITS", fromUnits))
    end
    if policiesHappiness < 0 then
        d.add(Text.format("TXT_KEY_TP_HAPPINESS_POLICIES", policiesHappiness))
    end
    if publicOpinion > 0 then
        d.add(Text.format("TXT_KEY_TP_UNHAPPINESS_PUBLIC_OPINION", publicOpinion))
    end

    if not noBasicHelp() then
        d.section(Text.key(LABEL_HELP))
        d.add(Text.key("TXT_KEY_TP_HAPPINESS_EXPLANATION"))
    end

    -- Golden-age portion. Bare H reads the GA headline (active turns or
    -- progress meter); the detail extends with the addition / loss line and
    -- the effect description.
    d.section(Text.key(LABEL_GOLDEN_AGE))
    goldenAgeDetailSegments(player, d, summary.value)
    return d.compose()
end

-- Faith detail. Mirrors FaithTipHandler: skip TXT_KEY_TP_FAITH_ACCUMULATED
-- (the total, in bare F) and keep per-source faith breakdown, prophet /
-- pantheon / religion-count info, and the industrial-era great-person list.
local function faithDetail()
    if Game.IsOption(GameOptionTypes.GAMEOPTION_NO_RELIGION) then
        return ""
    end
    local player = Players[Game.GetActivePlayer()]
    local d = newDetail()
    d.add(anarchyPrefix(player))
    d.section()

    local fromCities = player:GetFaithPerTurnFromCities()
    if fromCities ~= 0 then
        d.add(Text.format("TXT_KEY_TP_FAITH_FROM_CITIES", fromCities))
    end
    local fromMinors = player:GetFaithPerTurnFromMinorCivs()
    if fromMinors ~= 0 then
        d.add(Text.format("TXT_KEY_TP_FAITH_FROM_MINORS", fromMinors))
    end
    local fromReligion = player:GetFaithPerTurnFromReligion()
    if fromReligion ~= 0 then
        d.add(Text.format("TXT_KEY_TP_FAITH_FROM_RELIGION", fromReligion))
    end

    -- Community Patch adds faith sources vanilla's tooltip never shows
    -- (annexed minors, vassals, espionage). CP-only getters, gated on the
    -- capability probe; inert on vanilla. Mirrors VP's FaithTipHandler.
    if Game.IsCustomModOption ~= nil then
        local fromAnnexed = player:GetFaithPerTurnFromAnnexedMinors()
        if fromAnnexed ~= 0 then
            d.add(Text.format("TXT_KEY_TP_FAITH_FROM_ANNEXED_MINORS", fromAnnexed))
        end
        local fromVassals = player:GetYieldPerTurnFromVassalsTimes100(YieldTypes.YIELD_FAITH) / 100
        if fromVassals ~= 0 then
            d.add(Text.format("TXT_KEY_TP_FAITH_VASSALS", fromVassals))
        end
        local fromEspionage = player:GetYieldPerTurnFromEspionageEvents(YieldTypes.YIELD_FAITH, true)
            - player:GetYieldPerTurnFromEspionageEvents(YieldTypes.YIELD_FAITH, false)
        if fromEspionage > 0 then
            d.add(Text.format("TXT_KEY_TP_FAITH_FROM_ESPIONAGE_POSITIVE", fromEspionage))
        elseif fromEspionage < 0 then
            d.add(Text.format("TXT_KEY_TP_FAITH_FROM_ESPIONAGE_NEGATIVE", fromEspionage))
        end
    end

    d.section(Text.key(LABEL_RELIGIONS))
    if player:HasCreatedPantheon() then
        if
            (Game.GetNumReligionsStillToFound() > 0 or player:HasCreatedReligion())
            and player:GetCurrentEra() < GameInfo.Eras["ERA_INDUSTRIAL"].ID
        then
            -- TXT_KEY_TP_FAITH_NEXT_PROPHET phrases as "{N} Faith is
            -- minimum required for your next chance at a Great Prophet".
            -- Same family as the next-pantheon line; data is the value.
            d.add(Text.format("TXT_KEY_CIVVACCESS_STATUS_FAITH_NEXT_PROPHET", player:GetMinimumFaithNextGreatProphet()))
        end
    else
        if player:CanCreatePantheon(false) then
            -- TXT_KEY_TP_FAITH_NEXT_PANTHEON bakes the data ("X faith") into
            -- the same key as a long rules explainer ("If you wish to found
            -- a pantheon, you must do it before there is an Enhanced
            -- Religion..."). Use a mod-authored short form so the listener
            -- gets the number without the lecture.
            d.add(Text.format("TXT_KEY_CIVVACCESS_STATUS_FAITH_NEXT_PANTHEON", Game.GetMinimumFaithNextPantheon()))
        else
            -- Engine TXT_KEY_TP_FAITH_PANTHEONS_LOCKED is a four-sentence
            -- rules paragraph with no live data. Mirror the pantheon-faith
            -- branch and use a short mod-authored form.
            d.add(Text.key("TXT_KEY_CIVVACCESS_STATUS_FAITH_PANTHEONS_LOCKED"))
        end
    end

    local stillToFound = Game.GetNumReligionsStillToFound()
    if stillToFound < 0 then
        stillToFound = 0
    end
    d.add(Text.format("TXT_KEY_TP_FAITH_RELIGIONS_LEFT", stillToFound))

    if player:GetCurrentEra() >= GameInfo.Eras["ERA_INDUSTRIAL"].ID then
        d.section(Text.key(LABEL_GREAT_PEOPLE))
        d.add(Text.format("TXT_KEY_TP_FAITH_NEXT_GREAT_PERSON", player:GetMinimumFaithNextGreatProphet()))
        local capital = player:GetCapitalCity()
        local anyFound = false
        if capital ~= nil then
            for info in GameInfo.Units({ Special = "SPECIALUNIT_PEOPLE" }) do
                local faithCost = capital:GetUnitFaithPurchaseCost(info.ID, true)
                if
                    faithCost > 0
                    and player:IsCanPurchaseAnyCity(false, true, info.ID, -1, YieldTypes.YIELD_FAITH)
                    and player:DoesUnitPassFaithPurchaseCheck(info.ID)
                then
                    d.add(Text.key(info.Description))
                    anyFound = true
                end
            end
        end
        if not anyFound then
            d.add(Text.key("TXT_KEY_RO_YR_NO_GREAT_PEOPLE"))
        end
    end
    return d.compose()
end

-- Policy detail. Mirrors CultureTipHandler: skip TXT_KEY_NEXT_POLICY_TURN_LABEL
-- (turns, in bare P) and keep CULTURE_ACCUMULATED + CULTURE_NEXT_POLICY (the
-- stored-vs-cost numbers, additive), per-source culture breakdown, and the
-- TP_CULTURE_CITY_COST trailer. Anarchy short-circuits the source breakdown
-- the same way the engine does.
local function policyDetail()
    if Game.IsOption(GameOptionTypes.GAMEOPTION_NO_POLICIES) then
        return ""
    end
    local player = Players[Game.GetActivePlayer()]
    local d = newDetail()
    d.add(anarchyPrefix(player))

    if not noBasicHelp() then
        d.section()
        d.add(Text.format("TXT_KEY_TP_CULTURE_ACCUMULATED", player:GetJONSCulture()))
        if player:GetNextPolicyCost() > 0 then
            d.add(Text.format("TXT_KEY_TP_CULTURE_NEXT_POLICY", player:GetNextPolicyCost()))
        end
    end

    if player:IsAnarchy() then
        return d.compose()
    end

    d.section()
    if Game.IsCustomModOption ~= nil then
        -- VP routes culture through sources vanilla lacks (annexed minors,
        -- espionage, vassals, a religion modifier) and itemizes them via this
        -- combined tooltip rather than the per-source getters. Mirroring it
        -- keeps every source labelled instead of folding the extras into the
        -- golden-age residual the manual breakdown computes. Also surfaces
        -- VP's techs-to-next-free-policy line.
        d.add(player:GetTotalCulturePerTurnTooltip())
        if player:GetTechsToFreePolicy() >= 0 then
            d.add(Text.format("TXT_KEY_TP_TECHS_NEEDED_FOR_NEXT_FREE_POLICY", player:GetTechsToFreePolicy()))
        end
    else
        local cultureForFree = player:GetJONSCulturePerTurnForFree()
        if cultureForFree ~= 0 then
            d.add(Text.format("TXT_KEY_TP_CULTURE_FOR_FREE", cultureForFree))
        end
        local fromCities = player:GetJONSCulturePerTurnFromCities()
        if fromCities ~= 0 then
            d.add(Text.format("TXT_KEY_TP_CULTURE_FROM_CITIES", fromCities))
        end
        local fromHappiness = player:GetJONSCulturePerTurnFromExcessHappiness()
        if fromHappiness ~= 0 then
            d.add(Text.format("TXT_KEY_TP_CULTURE_FROM_HAPPINESS", fromHappiness))
        end
        local fromTraits = player:GetJONSCulturePerTurnFromTraits()
        if fromTraits ~= 0 then
            d.add(Text.format("TXT_KEY_TP_CULTURE_FROM_TRAITS", fromTraits))
        end
        local fromMinors = player:GetCulturePerTurnFromMinorCivs()
        if fromMinors ~= 0 then
            d.add(Text.format("TXT_KEY_TP_CULTURE_FROM_MINORS", fromMinors))
        end
        local fromReligion = player:GetCulturePerTurnFromReligion()
        if fromReligion ~= 0 then
            d.add(Text.format("TXT_KEY_TP_CULTURE_FROM_RELIGION", fromReligion))
        end
        local fromBonusTurns = player:GetCulturePerTurnFromBonusTurns()
        if fromBonusTurns ~= 0 then
            d.add(Text.format("TXT_KEY_TP_CULTURE_FROM_BONUS_TURNS", fromBonusTurns, player:GetCultureBonusTurns()))
        end
        local fromGoldenAge = player:GetTotalJONSCulturePerTurn()
            - cultureForFree
            - fromCities
            - fromHappiness
            - fromMinors
            - fromReligion
            - fromTraits
            - fromBonusTurns
        if fromGoldenAge ~= 0 then
            d.add(Text.format("TXT_KEY_TP_CULTURE_FROM_GOLDEN_AGE", fromGoldenAge))
        end
    end

    if not noBasicHelp() then
        d.section(Text.key(LABEL_HELP))

        -- The Community Patch tooltip's policy-cost block: the reductions and
        -- the tenet surcharge moving the next policy away from its base cost.
        -- The tier explainer appears once the ideology tiers can be reached or
        -- a tenet is already adopted, matching the engine's own condition.
        local changes = EngineData.policyCostChanges(player)
        if changes ~= nil then
            if changes.policiesAdopted >= TENET_EXPLAINER_POLICIES or changes.tenetsAdopted > 0 then
                d.add(
                    Text.format(
                        "TXT_KEY_TP_POLICY_TENET_PENALTY_EXPLAINER",
                        changes.tier1Penalty,
                        changes.tier2Penalty,
                        changes.tier3Penalty
                    )
                )
            end
            local moves = {}
            if changes.fromPolicies > 0 then
                moves[#moves + 1] = Text.format("TXT_KEY_TP_POLICY_DISCOUNT_FROM_POLICIES", changes.fromPolicies)
            end
            if changes.fromBuildings > 0 then
                moves[#moves + 1] = Text.format("TXT_KEY_TP_POLICY_DISCOUNT_FROM_BUILDINGS", changes.fromBuildings)
            end
            if changes.fromMinorCivs > 0 then
                moves[#moves + 1] = Text.format("TXT_KEY_TP_POLICY_DISCOUNT_FROM_MINOR_CIVS", changes.fromMinorCivs)
            end
            if changes.fromTraits > 0 then
                moves[#moves + 1] = Text.format("TXT_KEY_TP_POLICY_DISCOUNT_FROM_TRAITS", changes.fromTraits)
            end
            if changes.tenetPenalty > 0 and changes.tenetsAdopted > 0 then
                -- The engine's line takes the surcharge as a ready-made cost
                -- factor ("times 1.12"), not a bare percent.
                local factor =
                    Text.format("TXT_KEY_TP_COST_FACTOR_TIMES", cityCostPercentText((100 + changes.tenetPenalty) / 100))
                moves[#moves + 1] = Text.format("TXT_KEY_TP_POLICY_TENET_PENALTY", factor, changes.tenetsAdopted)
            end
            if #moves > 0 then
                d.add(Text.key("TXT_KEY_TP_POLICY_DISCOUNT_HEADER"))
                for _, line in ipairs(moves) do
                    d.add(line)
                end
            end
        end

        -- TXT_KEY_TP_CULTURE_CITY_COST adds a "don't expand too much!"
        -- exclamation alongside the data percent. Mirror the tech-cost
        -- short form: data only, no rules nudge.
        d.add(
            Text.format(
                "TXT_KEY_CIVVACCESS_STATUS_POLICY_CITY_COST",
                cityCostPercentText(EngineData.policyCostPerCityPercent())
            )
        )
        -- The culture analog of the tech city-cost detail: what the empire's
        -- size adds to the next policy, and what one more city would add.
        local cityCost = EngineData.policyCityCost(player)
        if cityCost ~= nil then
            d.add(
                Text.format(
                    "TXT_KEY_TP_CULTURE_CITY_COST_DETAIL",
                    cityCost.totalCost,
                    cityCost.baseCost,
                    cityCost.cityCost,
                    cityCost.nextCityDelta,
                    cityCostPercentText(cityCost.cityPercent),
                    cityCostPercentText(cityCost.nextCityPercent),
                    cityCost.cityCount
                )
            )
        end
    end
    return d.compose()
end

-- Tourism detail. Mirrors TourismTipHandler: keep TOOLTIP_1 (great works
-- count) and TOOLTIP_2 (empty slots), since neither is in bare I. TOOLTIP_3
-- (influential of total) is gated by both PreGame.IsVictory(VICTORY_CULTURAL)
-- AND the bare I within-reach branch having already spoken the same X-of-Y;
-- we drop it only when the bare key already said it.
local function tourismDetail()
    local activeID = Game.GetActivePlayer()
    local player = Players[activeID]
    local totalGreatWorks = player:GetNumGreatWorks()
    local totalSlots = player:GetNumGreatWorkSlots()

    local d = newDetail()
    d.add(Text.format("TXT_KEY_TOP_PANEL_TOURISM_TOOLTIP_1", totalGreatWorks))
    d.add(Text.format("TXT_KEY_TOP_PANEL_TOURISM_TOOLTIP_2", totalSlots - totalGreatWorks))

    local cultureVictory = GameInfo.Victories["VICTORY_CULTURAL"]
    if cultureVictory ~= nil and PreGame.IsVictory(cultureVictory.ID) then
        local count, total = influentialStats(player, activeID)
        local bareSpokeXofY = count > 0 and (total - count <= 2)
        if not bareSpokeXofY then
            local numInfluential = player:GetNumCivsInfluentialOn()
            local numToBe = player:GetNumCivsToBeInfluentialOn()
            local szText = Text.format("TXT_KEY_CO_VICTORY_INFLUENTIAL_OF", numInfluential, numToBe)
            d.section(Text.key(LABEL_INFLUENCE))
            d.add(Text.format("TXT_KEY_TOP_PANEL_TOURISM_TOOLTIP_3", szText))
        end
    end
    return d.compose()
end

local bind = HandlerStack.bind

-- One row per binding. The bare-letter / Shift+letter pair for each metric
-- reads as a unit in the help list (T then R + Shift+R then G + Shift+G ...);
-- Shift+T is intentionally absent because the bare T already includes the
-- Maya long-form date that CurrentDate's tooltip would have added.
local function getMetrics()
    return {
        { key = Keys.T, mod = MOD_NONE, fn = turnLine, desc = "Turn and date", helpSuffix = "TURN" },
        {
            key = Keys.R,
            mod = MOD_NONE,
            fn = researchLine,
            desc = "Current research and science",
            helpSuffix = "RESEARCH",
        },
        {
            key = Keys.R,
            mod = MOD_SHIFT,
            fn = researchDetail,
            desc = "Research breakdown",
            helpSuffix = "RESEARCH_DETAIL",
        },
        { key = Keys.G, mod = MOD_NONE, fn = goldLine, desc = "Gold, trade routes, shortages", helpSuffix = "GOLD" },
        { key = Keys.G, mod = MOD_SHIFT, fn = goldDetail, desc = "Gold breakdown", helpSuffix = "GOLD_DETAIL" },
        {
            key = Keys.H,
            mod = MOD_NONE,
            fn = happinessLine,
            desc = "Happiness and golden age",
            helpSuffix = "HAPPINESS",
        },
        {
            key = Keys.H,
            mod = MOD_SHIFT,
            fn = happinessDetail,
            desc = "Happiness and golden age breakdown",
            helpSuffix = "HAPPINESS_DETAIL",
        },
        { key = Keys.F, mod = MOD_NONE, fn = faithLine, desc = "Faith", helpSuffix = "FAITH" },
        { key = Keys.F, mod = MOD_SHIFT, fn = faithDetail, desc = "Faith breakdown", helpSuffix = "FAITH_DETAIL" },
        { key = Keys.P, mod = MOD_NONE, fn = policyLine, desc = "Culture and policy timing", helpSuffix = "POLICY" },
        { key = Keys.P, mod = MOD_SHIFT, fn = policyDetail, desc = "Culture breakdown", helpSuffix = "POLICY_DETAIL" },
        {
            key = Keys.I,
            mod = MOD_NONE,
            fn = tourismLine,
            desc = "Tourism and influential civs",
            helpSuffix = "TOURISM",
        },
        {
            key = Keys.I,
            mod = MOD_SHIFT,
            fn = tourismDetail,
            desc = "Tourism breakdown",
            helpSuffix = "TOURISM_DETAIL",
        },
    }
end

function EmpireStatus.getBindings()
    local bindings = {}
    local helpEntries = {}
    for _, m in ipairs(getMetrics()) do
        bindings[#bindings + 1] = bind(m.key, m.mod, function()
            speak(m.fn())
        end, m.desc)
        helpEntries[#helpEntries + 1] = {
            keyLabel = "TXT_KEY_CIVVACCESS_STATUS_HELP_KEY_" .. m.helpSuffix,
            description = "TXT_KEY_CIVVACCESS_STATUS_HELP_DESC_" .. m.helpSuffix,
        }
    end
    return { bindings = bindings, helpEntries = helpEntries }
end

-- Test seams. Each readout is a pure formatter - exposing them lets suites
-- assert the composed string against scripted Player / Game state without
-- routing through the bind closure.
EmpireStatus._turnLine = turnLine
EmpireStatus._researchLine = researchLine
EmpireStatus._goldLine = goldLine
EmpireStatus._happinessLine = happinessLine
EmpireStatus._faithLine = faithLine
EmpireStatus._policyLine = policyLine
EmpireStatus._tourismLine = tourismLine
EmpireStatus._researchDetail = researchDetail
EmpireStatus._goldDetail = goldDetail
EmpireStatus._happinessDetail = happinessDetail
EmpireStatus._faithDetail = faithDetail
EmpireStatus._policyDetail = policyDetail
EmpireStatus._tourismDetail = tourismDetail
