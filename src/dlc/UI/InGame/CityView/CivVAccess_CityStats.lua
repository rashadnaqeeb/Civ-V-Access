-- City Stats drillable. The CityView hub item that pushes a sub-handler
-- whose items mix one-line summary entries with drillables that have
-- their own headline on the label. Categories that vanilla CityView
-- exposes per-city: yields (the seven yields, each a drillable into the
-- engine's tooltip breakdown -- food and culture rows additionally
-- carry their growth / next-tile-in tail on the headline), happiness
-- (one line: local + unhappiness), religion (drillable list, omitted
-- before any conversion), trade routes (drillable list, omitted with no
-- routes touching this city), local resources (drillable list with
-- per-resource counts), defense (drillable into the chain buildings
-- + garrison; strength + HP on the headline), and the WLTKD /
-- demanded-resource line (one line, omitted before any cycle).
--
-- Pure data layer: every entry point takes a city handle plus optional
-- collaborators (active player, the engine's tooltip helpers) and
-- returns either rows / a label / a Group. The wrapper in
-- CityViewAccess assembles the list and pushes the sub-handler. No
-- state is cached; the groups rebuild on each Stats push. The Yields
-- group additionally re-queries on every drill (itemsFn + cached=false)
-- so a specialist or worker-focus change made on an inline sub-handler
-- -- which doesn't re-fire the hub's onActivate and so wouldn't trigger
-- a Stats rebuild -- still produces fresh yield numbers on re-entry.

include("CivVAccess_TradeRouteRow")

CityStats = {}

-- Format a signed per-turn rate as "+N" / "0" / "-N". The food and culture
-- yield headlines sit next to a storage fraction ("food 5, 12 of 22, ..."),
-- so leading the rate with "+" disambiguates the per-turn number from the
-- storage one for the screen reader. Negative reads naturally with the
-- minus, zero stays bare.
local function formatSigned(n)
    if n > 0 then
        return "+" .. tostring(n)
    end
    return tostring(n)
end

-- Engine yield-tooltip helpers. Looked up via the running env at call
-- time so the test harness can substitute its own (the in-game seat
-- gets them via InfoTooltipInclude in the CityView Context's include
-- chain). Production has its own helper that adds modifier prose; the
-- six others share GetYieldTooltipHelper.
local function yieldTooltipFn(yieldKey)
    if yieldKey == "PRODUCTION" then
        return GetProductionTooltip
    elseif yieldKey == "FOOD" then
        return GetFoodTooltip
    elseif yieldKey == "GOLD" then
        return GetGoldTooltip
    elseif yieldKey == "SCIENCE" then
        return GetScienceTooltip
    elseif yieldKey == "CULTURE" then
        return GetCultureTooltip
    elseif yieldKey == "FAITH" then
        return GetFaithTooltip
    elseif yieldKey == "TOURISM" then
        return GetTourismTooltip
    end
    return nil
end

-- Split [NEWLINE]-delimited engine tooltip text into clean per-line speech
-- rows the user can arrow through one at a time. The mechanics live in
-- TextFilter.splitLines (shared with the VP Economic Overview's per-city
-- happiness drills); the wrapper resolves TextFilter at call time so this
-- module stays include-order independent, like its TextFilter.filter use.
local function splitTooltipLines(text)
    return TextFilter.splitLines(text)
end

-- The engine's GetFaithTooltip terminates its per-source bullets with
-- a "----------------" separator, then appends GetReligionTooltip --
-- the same per-religion-followers-and-pressure data the Religion
-- drillable already exposes one level up. Truncate at the separator
-- so the faith drill-in carries only the actual faith breakdown
-- (buildings / traits / terrain / policies / religion-yield) and
-- doesn't double-speak religion presence.
local function stripFaithReligionSuffix(text)
    if text == nil then
        return text
    end
    local cutAt = string.find(text, "----------------", 1, true)
    if cutAt == nil then
        return text
    end
    return string.sub(text, 1, cutAt - 1)
end

-- ===== Yields =====

-- The food row's headline rate (FoodDifference) is net per-turn growth, so
-- the extras tail skips a "+N per turn" clause and goes straight to
-- storage + ETA. The starving / stopped-growing branches mirror the
-- engine's display gating from CityBannerManager.lua: zero-or-positive
-- diff under IsFoodProduction reads as stopped (food piped into
-- production), strictly negative reads as starving, otherwise the
-- turns-to-grow countdown.
local function foodExtras(city)
    local parts = {}
    parts[#parts + 1] =
        Text.format("TXT_KEY_CIVVACCESS_CITYSTATS_STORAGE_FRACTION", city:GetFood(), city:GrowthThreshold())
    local foodDiff100 = city:FoodDifferenceTimes100()
    if city:IsFoodProduction() or foodDiff100 == 0 then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_CITY_STOPPED_GROWING")
    elseif foodDiff100 < 0 then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_CITY_STARVING")
    else
        local turns = city:GetFoodTurnsLeft()
        parts[#parts + 1] = Text.formatPlural("TXT_KEY_CIVVACCESS_CITY_GROWS_IN", turns, turns)
    end
    return table.concat(parts, ", ")
end

-- Culture's headline rate (GetJONSCulturePerTurn) is the per-turn rate, so
-- the extras tail goes storage + tile-ETA without re-stating per-turn.
-- Reuses CitySpeech.borderGrowthToken for the stalled / N-turns marker
-- so the wording stays consistent with hex-cursor spoken output.
local function cultureExtras(city)
    local parts = {}
    parts[#parts + 1] = Text.format(
        "TXT_KEY_CIVVACCESS_CITYSTATS_STORAGE_FRACTION",
        city:GetJONSCultureStored(),
        city:GetJONSCultureThreshold()
    )
    parts[#parts + 1] = CitySpeech.borderGrowthToken(city)
    return table.concat(parts, ", ")
end

-- The seven yields in preamble order. labelKey is the per-turn one-line
-- label; helperKey routes through yieldTooltipFn to the engine's
-- breakdown helper; rate returns the engine's per-turn value; extrasFn,
-- when present, returns the storage / ETA tail appended after the rate
-- ("food 5, 12 of 22, grows in 4 turns"). Tourism reads /100 because
-- the engine's GetBaseTourism returns the *100 form (matches what the
-- banner divides for display).
local YIELD_DEFS = {
    {
        labelKey = "TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_FOOD",
        helperKey = "FOOD",
        rate = function(c)
            return c:FoodDifference()
        end,
        signed = true,
        extrasFn = foodExtras,
    },
    {
        -- Production headline matches what the engine displays in
        -- CityView (CityView.lua:1822: GetCurrentProductionDifference
        -- Times100(false, false) / 100). GetYieldRate(YIELD_PRODUCTION)
        -- is the pre-modifier base; using it would mismatch the visible
        -- top-bar number in cities with policy / building / process
        -- modifiers active.
        labelKey = "TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_PRODUCTION",
        helperKey = "PRODUCTION",
        rate = function(c)
            return math.floor(c:GetCurrentProductionDifferenceTimes100(false, false) / 100)
        end,
    },
    {
        labelKey = "TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_GOLD",
        helperKey = "GOLD",
        rate = function(c)
            return c:GetYieldRate(YieldTypes.YIELD_GOLD)
        end,
    },
    {
        labelKey = "TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_SCIENCE",
        helperKey = "SCIENCE",
        rate = function(c)
            return c:GetYieldRate(YieldTypes.YIELD_SCIENCE)
        end,
    },
    {
        labelKey = "TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_FAITH",
        helperKey = "FAITH",
        rate = function(c)
            return c:GetFaithPerTurn()
        end,
    },
    {
        labelKey = "TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_TOURISM",
        helperKey = "TOURISM",
        rate = function(c)
            return EngineData.baseTourism(c)
        end,
    },
    {
        labelKey = "TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_CULTURE",
        helperKey = "CULTURE",
        rate = function(c)
            -- Community Patch makes culture a real city yield and displays
            -- it with the fraction kept; GetJONSCulturePerTurn truncates.
            -- Same treatment as the ChooseProduction preamble.
            if Game.IsCustomModOption ~= nil then
                return c:GetYieldRateTimes100(YieldTypes.YIELD_CULTURE) / 100
            end
            return c:GetJONSCulturePerTurn()
        end,
        signed = true,
        extrasFn = cultureExtras,
    },
}

function CityStats.yieldRows(city, helperFn)
    helperFn = helperFn or yieldTooltipFn
    local groups = {}
    for _, def in ipairs(YIELD_DEFS) do
        local rate = def.rate(city)
        local rateArg = def.signed and formatSigned(rate) or rate
        local label = Text.format(def.labelKey, rateArg)
        if def.extrasFn ~= nil then
            label = label .. ", " .. def.extrasFn(city)
        end
        local fn = helperFn(def.helperKey)
        local breakdown = {}
        if fn ~= nil then
            local ok, raw = pcall(fn, city)
            if not ok then
                Log.error("CityStats yield tooltip '" .. def.helperKey .. "' failed: " .. tostring(raw))
            elseif raw ~= nil then
                if def.helperKey == "FAITH" then
                    raw = stripFaithReligionSuffix(raw)
                end
                breakdown = splitTooltipLines(raw)
            end
        end
        -- Community Patch splits border growth out of culture into its own
        -- yield with its own tooltip helper; append its lines to the
        -- culture drill so tile-expansion sources stay audible.
        if def.helperKey == "CULTURE" and GetBorderGrowthTooltip ~= nil then
            local ok, raw = pcall(GetBorderGrowthTooltip, city)
            if not ok then
                Log.error("CityStats border growth tooltip failed: " .. tostring(raw))
            else
                for _, line in ipairs(splitTooltipLines(raw)) do
                    breakdown[#breakdown + 1] = line
                end
            end
        end
        groups[#groups + 1] = { label = label, breakdown = breakdown }
    end
    -- LekMod-only: golden-age points are a real per-city yield there. The
    -- seam returns nil on vanilla / VP, so this row never appears off-engine.
    -- LekMod's GetGoldenAgePointsTooltip supplies the source breakdown.
    local gap = EngineData.cityGoldenAgePerTurn(city)
    if gap ~= nil then
        local breakdown = {}
        if GetGoldenAgePointsTooltip ~= nil then
            local ok, raw = pcall(GetGoldenAgePointsTooltip, city)
            if not ok then
                Log.error("CityStats golden-age points tooltip failed: " .. tostring(raw))
            elseif raw ~= nil then
                breakdown = splitTooltipLines(raw)
            end
        end
        groups[#groups + 1] = {
            label = Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_YIELD_GOLDEN_AGE", gap),
            breakdown = breakdown,
        }
    end
    return groups
end

-- itemsFn + cached=false so the seven rows are rebuilt from live engine
-- state every time the user drills into Yields. A specialist add / remove
-- or worker-focus change made elsewhere in the city screen recomputes the
-- city's yields, but those edits happen on inline sub-handlers that don't
-- re-fire the hub's onActivate, so the rows must re-query on drill rather
-- than freeze at the last hub rebuild. (A static `items` list, even with
-- cached=false, would stay frozen -- cached only governs itemsFn rebuilds.)
local function buildYieldsGroup(city)
    local function buildRows()
        local rows = CityStats.yieldRows(city)
        local items = {}
        for _, row in ipairs(rows) do
            local children = {}
            if #row.breakdown == 0 then
                children[#children + 1] = BaseMenuItems.Text({
                    labelText = Text.key("TXT_KEY_CIVVACCESS_CITYSTATS_NO_BREAKDOWN"),
                })
            else
                for _, line in ipairs(row.breakdown) do
                    children[#children + 1] = BaseMenuItems.Text({ labelText = line })
                end
            end
            items[#items + 1] = BaseMenuItems.Group({
                labelText = row.label,
                items = children,
            })
        end
        return items
    end
    return BaseMenuItems.Group({
        labelText = Text.key("TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_YIELDS"),
        focusKey = "stats:yields",
        itemsFn = buildRows,
        cached = false,
    })
end

-- ===== Happiness =====

-- One-line: per-city numbers that mirror what HappinessInfo.lua reads:
--   pCity:GetLocalHappiness()                  buildings local to this city
--   pPlayer:GetUnhappinessFromCityForUI(city)  the city's contribution to
--                                              empire unhappiness, *100
-- Empire-wide happiness lives in EmpireStatus; this entry is strictly
-- per-city.
function CityStats.happinessLine(city, player)
    local localValue = city:GetLocalHappiness()
    local unhappiness100 = EngineData.unhappinessFromCity(player, city)
    local unhappiness = math.floor(unhappiness100 / 100)
    return Text.format("TXT_KEY_CIVVACCESS_CITYSTATS_HAPPINESS_LINE", localValue, unhappiness)
end

-- Vox Populi balance: the per-city-contribution getter behind
-- happinessLine is hardcoded 0 there; the citizen-needs surface replaces
-- it. Two drillable groups mirror the Yields pattern: headline number on
-- the label, children are the engine's prebuilt per-source breakdown
-- strings split per [NEWLINE]. The happiness-side per-source getters are
-- not registered to Lua, so the prebuilt string is the only source -- and
-- the drift-proof one, since the DLL composes it from the live math.
function CityStats.happinessBreakdownRows(city)
    return splitTooltipLines(city:GetCityHappinessBreakdown())
end

function CityStats.unhappinessBreakdownRows(city)
    -- bIncludeMedian=true matches the city-screen tooltip's form (the
    -- banner form omits the median-need context lines).
    return splitTooltipLines(city:GetCityUnhappinessBreakdown(true))
end

-- itemsFn + cached=false for the same reason as the Yields group: a
-- specialist or tile change made on an inline sub-handler doesn't re-fire
-- the hub's onActivate, so the rows re-query on every drill.
local function buildHappinessGroup(labelKey, value, rowsFn)
    return BaseMenuItems.Group({
        labelText = Text.format(labelKey, value),
        focusKey = "stats:" .. labelKey,
        itemsFn = function()
            local c = UI.GetHeadSelectedCity()
            local items = {}
            if c == nil then
                return items
            end
            for _, line in ipairs(rowsFn(c)) do
                items[#items + 1] = BaseMenuItems.Text({ labelText = line })
            end
            return items
        end,
        cached = false,
    })
end

-- ===== Religion =====

-- Mirrors GetReligionTooltip's iteration: the majority religion first if
-- present, then every other religion with non-zero followers in this city,
-- plus a holy-city flag in either pass when the city is the holy city
-- for that religion. Pressure division /MISSIONARY_PRESSURE_MULTIPLIER
-- matches the engine's display scaling so the number is the per-turn
-- pressure a sighted player sees on hover.
local function pressureToken(pressureRaw)
    local divisor = GameDefines["RELIGION_MISSIONARY_PRESSURE_MULTIPLIER"] or 1
    return math.floor(pressureRaw / divisor)
end

function CityStats.religionRows(city)
    local rows = {}
    local majority = city:GetReligiousMajority()
    local seen = {}
    local function pushRow(religionId)
        local religionInfo = GameInfo.Religions[religionId]
        if religionInfo == nil then
            Log.warn("CityStats: unknown religion id " .. tostring(religionId))
            return
        end
        local religionName = Text.key(Game.GetReligionName(religionId))
        local followers = city:GetNumFollowers(religionId)
        local pressureRaw = city:GetPressurePerTurn(religionId)
        local pressure = pressureToken(pressureRaw)
        local label
        if city:IsHolyCityForReligion(religionId) then
            label = Text.formatPlural(
                "TXT_KEY_CIVVACCESS_CITYSTATS_RELIGION_HOLY_LINE",
                followers,
                religionName,
                followers,
                pressure
            )
        else
            label = Text.formatPlural(
                "TXT_KEY_CIVVACCESS_CITYSTATS_RELIGION_LINE",
                followers,
                religionName,
                followers,
                pressure
            )
        end
        rows[#rows + 1] = label
        seen[religionId] = true
    end
    if majority ~= nil and majority >= 0 then
        pushRow(majority)
    end
    for religion in GameInfo.Religions() do
        local rid = religion.ID
        if rid >= 0 and not seen[rid] and city:GetNumFollowers(rid) > 0 then
            pushRow(rid)
        end
    end
    return rows
end

-- ===== Trade =====

-- Filters the active player's GetTradeRoutes() to entries whose FromCity
-- or ToCity matches this city by id, then formats each via the shared
-- TradeRouteRow.rowLabel so the wording matches the dedicated trade-
-- route overview screen ("{header}. you get {yields}. they get
-- {yields}. {turns} turns left."). isInbound is always false here:
-- player:GetTradeRoutes() returns only routes whose origin is this
-- player (CvLuaPlayer.cpp:4041), so the user's side is always the
-- origin side. Foreign incoming routes terminating at this city aren't
-- in this list -- the engine doesn't expose them on the active
-- player's accessor; the dedicated overview's With-You tab is the only
-- place to see them.
function CityStats.tradeRouteLabels(city, player)
    local labels = {}
    local cityId = city:GetID()
    local routes = player:GetTradeRoutes()
    if routes == nil then
        return labels
    end
    for _, route in ipairs(routes) do
        local fromMatch = route.FromCity ~= nil and route.FromCity:GetID() == cityId
        local toMatch = route.ToCity ~= nil and route.ToCity:GetID() == cityId
        if fromMatch or toMatch then
            labels[#labels + 1] = TradeRouteRow.rowLabel(route, false)
        end
    end
    return labels
end

-- ===== Resources =====

-- Walks the city's working-radius plots once. ResourceUsage filter:
-- 1 = strategic (gates units), 2 = luxury (happiness), 3 = bonus
-- (omitted -- bonus resources don't trade or feed empire-level
-- mechanics). Strategics lead the list because they gate units, then
-- luxes; both groups sorted alphabetically via Locale.Compare.
--
-- Counts come from plot:GetNumResource() summed over plots whose
-- resource is "local" to this city. The IsHasResourceLocal(rid, false)
-- guard rejects resources whose nearest linked city is a different one
-- of the player's cities (the engine attributes a single plot's count
-- to exactly one city). Edge case: when this city has the same
-- resource type linked via a plot it owns AND owns a separate plot of
-- the same type linked to a neighbor, the latter plot's count is
-- erroneously folded in. The engine's own m_paiNumResourcesLocal would
-- give the exact count; the Lua binding for it doesn't exist in
-- vanilla and the disproportion of copying CvCity.h+.cpp into the fork
-- for one accessor isn't worth it for an edge case.
local function compareLocale(a, b)
    return Locale.Compare(a, b) == -1
end

function CityStats.resourceLines(city)
    local strategicCounts = {}
    local luxCounts = {}
    local strategicNames = {}
    local luxNames = {}
    local cityId = city:GetID()
    local function accumulate(rid, count)
        local resourceInfo = GameInfo.Resources[rid]
        if resourceInfo == nil then
            return
        end
        local usage = resourceInfo.ResourceUsage
        if usage == ResourceUsageTypes.RESOURCEUSAGE_STRATEGIC then
            strategicCounts[rid] = (strategicCounts[rid] or 0) + count
            strategicNames[rid] = Text.key(resourceInfo.Description)
        elseif usage == ResourceUsageTypes.RESOURCEUSAGE_LUXURY then
            luxCounts[rid] = (luxCounts[rid] or 0) + count
            luxNames[rid] = Text.key(resourceInfo.Description)
        end
    end
    for i = 0, city:GetNumCityPlots() - 1 do
        local plot = city:GetCityIndexPlot(i)
        if plot ~= nil then
            local rid = plot:GetResourceType()
            if rid ~= -1 then
                local owner = plot:GetPlotCity()
                if owner ~= nil and owner:GetID() == cityId and city:IsHasResourceLocal(rid, false) then
                    accumulate(rid, plot:GetNumResource())
                end
            end
        end
    end
    local function emit(counts, names, out)
        local ids = {}
        for rid in pairs(counts) do
            ids[#ids + 1] = rid
        end
        table.sort(ids, function(a, b)
            return compareLocale(names[a], names[b])
        end)
        for _, rid in ipairs(ids) do
            out[#out + 1] = Text.format("TXT_KEY_CIVVACCESS_CITYSTATS_RESOURCE_LINE", names[rid], counts[rid])
        end
    end
    local rows = {}
    emit(strategicCounts, strategicNames, rows)
    emit(luxCounts, luxNames, rows)
    return rows
end

-- ===== Defense =====

-- Defensive building chain: every non-wonder building in the city with a
-- Defense value, sorted ascending by Defense so the chain reads in build
-- order. Schema-driven rather than a name list so unique replacements
-- (Walls of Babylon) and Community Patch additions (Bastion Fort, Bomb
-- Shelter, belief buildings) appear without maintenance. Wonders that
-- grant strength (Statue of Zeus, Red Fort) reach the player through the
-- Wonders sub-handler instead.
local function isWonderClass(building)
    local bclass = GameInfo.BuildingClasses[building.BuildingClass]
    if bclass == nil then
        return false
    end
    return bclass.MaxGlobalInstances > 0
        or bclass.MaxTeamInstances > 0
        or (bclass.MaxPlayerInstances == 1 and (building.SpecialistCount or 0) == 0)
end

local function defensiveBuildingNames(city)
    local rows = {}
    for building in GameInfo.Buildings() do
        if (building.Defense or 0) > 0 and city:IsHasBuilding(building.ID) and not isWonderClass(building) then
            rows[#rows + 1] = { name = Text.key(building.Description), defense = building.Defense }
        end
    end
    table.sort(rows, function(a, b)
        if a.defense ~= b.defense then
            return a.defense < b.defense
        end
        return Locale.Compare(a.name, b.name) == -1
    end)
    local names = {}
    for _, r in ipairs(rows) do
        names[#names + 1] = r.name
    end
    return names
end

local function defenseGarrisonLabel(city)
    local unit = city:GetGarrisonedUnit()
    if unit == nil then
        return nil
    end
    local row = GameInfo.Units[unit:GetUnitType()]
    if row == nil then
        Log.warn("CityStats: garrisoned unit with unknown type " .. tostring(unit:GetUnitType()))
        return nil
    end
    return Text.format("TXT_KEY_CIVVACCESS_CITY_GARRISON", Text.key(row.Description))
end

-- Headline label for the Defense drillable. Strength /100 matches the
-- engine's display scaling; HP fraction reads "(max - damage) of max".
-- Composes the strength + HP keys that PlotSection already speaks
-- elsewhere so the wording stays consistent across screens.
function CityStats.defenseHeadline(city)
    local strength = math.floor(city:GetStrengthValue() / 100)
    -- Per-city accessor, not GameDefines.MAX_CITY_HIT_POINTS: VP buildings
    -- add hit points, so the define understates max HP there.
    local maxHP = city:GetMaxHitPoints()
    local strengthPart = Text.format("TXT_KEY_CIVVACCESS_CITY_DEFENSE", strength)
    local hpPart = Text.format("TXT_KEY_CIVVACCESS_CITY_HP_FRACTION", maxHP - city:GetDamage(), maxHP)
    local headline = strengthPart .. ", " .. hpPart
    -- Community Patch: cities have a separate ranged-strike strength,
    -- shown there as the defense number's hover.
    if Game.IsCustomModOption ~= nil then
        local rangedStrength = math.floor(city:GetStrengthValue(true) / 100)
        headline = headline .. ", " .. Text.format("TXT_KEY_CIVVACCESS_CITY_RANGED_STRENGTH", rangedStrength)
    end
    return headline
end

-- Drill-in for the Defense group: chain buildings in upgrade order, then
-- the garrison line if a unit is stationed. Strength + HP live on the
-- group label, not in the drill-in.
function CityStats.defenseRows(city)
    local rows = {}
    for _, name in ipairs(defensiveBuildingNames(city)) do
        rows[#rows + 1] = name
    end
    local garrison = defenseGarrisonLabel(city)
    if garrison ~= nil then
        rows[#rows + 1] = garrison
    end
    return rows
end

-- ===== Demand / WLTKD =====

-- Vanilla gating (same as the now-retired hub-level resourceDemandLabel):
-- if no demand cycle has started the row is omitted; once started, WLTKD
-- counter wins when active, demanded resource otherwise. Community Patch
-- differs two ways, mirrored from its CityView: WLTKD leads regardless of
-- a visible demand (the Great-Person and Carnival unique abilities run
-- WLTKD without one, with their own counter texts), and a demanded
-- resource whose tech is unresearched gets a masked row where vanilla
-- hides the box.
function CityStats.demandRow(city)
    local turns = city:GetWeLoveTheKingDayCounter()
    if Game.IsCustomModOption == nil then
        if city:GetResourceDemanded(true) == -1 then
            return nil
        end
        if turns > 0 then
            return Text.format("TXT_KEY_CITYVIEW_WLTKD_COUNTER", turns)
        end
        local resourceInfo = GameInfo.Resources[city:GetResourceDemanded()]
        if resourceInfo == nil then
            return nil
        end
        return Text.format("TXT_KEY_CITYVIEW_RESOURCE_DEMANDED", Text.key(resourceInfo.Description))
    end
    if turns > 0 then
        local owner = Players[city:GetOwner()]
        if owner.IsGPWLTKD ~= nil and owner:IsGPWLTKD() then
            return Text.format("TXT_KEY_CITYVIEW_WLTKD_COUNTER_UA_1", turns)
        end
        if owner.IsCarnaval ~= nil and owner:IsCarnaval() then
            return Text.format("TXT_KEY_CITYVIEW_WLTKD_COUNTER_UA_2", turns)
        end
        return Text.format("TXT_KEY_CITYVIEW_WLTKD_COUNTER", turns)
    end
    local demanded = city:GetResourceDemanded(true)
    if demanded ~= -1 then
        local resourceInfo = GameInfo.Resources[demanded]
        if resourceInfo == nil then
            return nil
        end
        return Text.format("TXT_KEY_CITYVIEW_RESOURCE_DEMANDED", Text.key(resourceInfo.Description))
    end
    if city:GetResourceDemanded(false) ~= -1 then
        return Text.key("TXT_KEY_CIVVACCESS_CITYSTATS_DEMAND_UNKNOWN")
    end
    return nil
end

-- ===== Top-level assembly =====

-- Collect plain rows into a Group keyed by header. nil-returning
-- builders are filtered out so empty categories don't appear at all
-- (vs. appearing with a "no entries" leaf). Drillable but skipIfEmpty
-- when no rows.
local function buildSimpleGroup(groupKey, rows, skipIfEmpty)
    if skipIfEmpty and #rows == 0 then
        return nil
    end
    local items = {}
    for _, row in ipairs(rows) do
        items[#items + 1] = BaseMenuItems.Text({ labelText = row })
    end
    return BaseMenuItems.Group({
        labelText = Text.key(groupKey),
        focusKey = "stats:" .. groupKey,
        items = items,
        cached = false,
    })
end

local function buildDefenseGroup(city)
    local rows = CityStats.defenseRows(city)
    local items = {}
    for _, row in ipairs(rows) do
        items[#items + 1] = BaseMenuItems.Text({ labelText = row })
    end
    return BaseMenuItems.Group({
        labelText = CityStats.defenseHeadline(city),
        focusKey = "stats:defense",
        items = items,
        cached = false,
    })
end

-- Entry point. Returns the list of menu items for the Stats sub-handler
-- in display order. nil-returning builders are filtered out so empty
-- categories don't appear at all (vs. appearing with a "no entries"
-- leaf). Trade and Resources are mod-authored aggregations that
-- vanilla CityView does not expose. On a spy-screen view they would
-- leak intel beyond what a sighted player sees on the espionage panel,
-- so we drop them when the city isn't the active player's. Yields and
-- Defense are unconditional. Religion is unconditional in shape but
-- the inner builder returns an empty list when no religion is present
-- and we skip on empty. Happiness uses player:GetUnhappinessFromCity
-- ForUI(city), which only makes sense when player is the city's owner;
-- on a spy screen we drop it rather than swap to the foreign player's
-- handle (which would expose the foreign empire's per-city unhappiness
-- contribution -- intel beyond espionage). Pure ownership predicate --
-- viewing-mode-on-own (PuppetCityPopup peek, between-turn flips) is
-- still the user's own city, no intel concern.
local function isOwn(city)
    return city ~= nil and city:GetOwner() == Game.GetActivePlayer()
end

function CityStats.buildItems(city, player)
    local items = { buildYieldsGroup(city) }
    local function append(group)
        if group ~= nil then
            items[#items + 1] = group
        end
    end
    local own = isOwn(city)
    if own then
        if
            Game.IsCustomModOption ~= nil
            and Game.IsCustomModOption("BALANCE_VP")
            and city.GetCityHappinessBreakdown ~= nil
        then
            items[#items + 1] = buildHappinessGroup(
                "TXT_KEY_CIVVACCESS_CITYSTATS_HAPPINESS_HEADLINE",
                city:GetLocalHappiness(),
                CityStats.happinessBreakdownRows
            )
            items[#items + 1] = buildHappinessGroup(
                "TXT_KEY_CIVVACCESS_CITYSTATS_UNHAPPINESS_HEADLINE",
                city:GetUnhappinessAggregated(),
                CityStats.unhappinessBreakdownRows
            )
        else
            items[#items + 1] = BaseMenuItems.Text({
                labelText = CityStats.happinessLine(city, player),
                focusKey = "stats:happiness",
            })
        end
    end
    append(buildSimpleGroup("TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_RELIGION", CityStats.religionRows(city), true))
    if own then
        append(
            buildSimpleGroup("TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_TRADE", CityStats.tradeRouteLabels(city, player), true)
        )
        append(buildSimpleGroup("TXT_KEY_CIVVACCESS_CITYSTATS_GROUP_RESOURCES", CityStats.resourceLines(city), true))
    end
    items[#items + 1] = buildDefenseGroup(city)
    local demand = CityStats.demandRow(city)
    if demand ~= nil then
        items[#items + 1] = BaseMenuItems.Text({ labelText = demand, focusKey = "stats:demand" })
    end
    return items
end
