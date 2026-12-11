-- Economic Overview accessibility (F2 / Domestic Advisor). Wraps the engine
-- popup as a four-tab TabbedShell:
--
--   Cities    -- BaseTable, one row per owned city (city name read as the
--                 row label), columns for population, defensive strength,
--                 food, science, gold, culture, faith, demand (demanded
--                 resource / WLTKD counter; "n/a" before any cycle), and
--                 production. Sortable on every column. Enter on the
--                 Production cell opens the city's Choose Production popup.
--   Gold      -- BaseMenu list, treasury / income / expense breakdown with
--                 expandable per-city sub-lists for cities, trade routes,
--                 and building maintenance.
--   Happiness -- BaseMenu list, combined happiness and unhappiness sources
--                 (engine pairs them in one column already), per-city
--                 expansions for resources, buildings, trade routes, local
--                 cities, and per-city unhappiness with occupation flag.
--   Resources -- BaseTable, one row per luxury or strategic resource (bonus
--                 excluded). Columns: Available, Used, Local, Imported,
--                 Exported. Used reads "n/a" for luxuries since the engine's
--                 NumResourceUsed counter only tracks strategic consumption.
--                 Ctrl+I jumps to the resource's Civilopedia entry.
--
-- Initial tab is Cities (the densest user-facing data; matches the engine's
-- default landing tab "General Information" of which the city table is the
-- right pane).
--
-- Engine integration: the base game ships
-- Assets/UI/InGame/Popups/EconomicOverview.lua which we override with a
-- verbatim copy plus an include line for this module. The override-as-extend
-- pattern keeps the engine's button registration, popup queueing, and
-- GameplaySetActivePlayer wiring intact, and our include() at the tail wires
-- the TabbedShell on top.

include("CivVAccess_PopupBoot")
include("CivVAccess_TabbedShell")
include("CivVAccess_BaseTableCore")
-- CitySpeech.growthToken supplies the population cell's growth clause so the
-- EO row reuses the same starving / stopped / "grows in N turns" wording the
-- cursor / CityView already speak.
include("CivVAccess_CitySpeech")
-- CityStats.demandRow supplies the demand column's cell so the EO row
-- reuses the demanded-resource / WLTKD wording (including the CP/VP
-- unique-ability counters and the masked-demand form) that CityView's
-- Stats list speaks.
include("CivVAccess_CityStats")

local priorInput = InputHandler
local priorShowHide = ShowHideHandler

-- Module table for testability. Exposes the pure helpers and column-spec
-- builder so tests can dofile this module and exercise them without going
-- through TabbedShell.install (which needs a real ContextPtr). Not a
-- standalone "logic module" -- just a thin export from the wrapper file
-- so the column shape can be inspected and the formatters covered.
EconomicOverviewAccess = EconomicOverviewAccess or {}

-- Active player accessor with no-cache rule: every announce site re-queries
-- so the values track the engine even though F2 freezes the simulation while
-- open (a load-from-game would still wipe upvalue closures).
local function activePlayer()
    return Players[Game.GetActivePlayer()]
end

-- Format a signed yield as "+N" / "0" / "-N". Speech reads "+5" as "plus 5"
-- which is desirable for net food / science / etc.; tostring drops the sign
-- of positives.
local function formatSigned(n)
    if n == nil then
        return "0"
    end
    if n > 0 then
        return "+" .. tostring(n)
    end
    return tostring(n)
end

-- Format a "times100" gold value into a human number. Engine returns most
-- gold values multiplied by 100 to preserve fractions; we divide and pass
-- through Locale.ToNumber for the player's locale formatting.
local function formatGoldT100(t100)
    return Locale.ToNumber((t100 or 0) / 100, "#.##")
end

local function formatNumber(n)
    return Locale.ToNumber(n or 0, "#.##")
end

-- ===== Cities tab ======================================================

-- Annotation suffix appended to a city's name to surface Capital / Puppet /
-- Occupied state. Returns nil when the city is unannotated so the row
-- label is just the bare name.
local function cityAnnotation(city)
    if city:IsCapital() then
        return Text.key("TXT_KEY_CIVVACCESS_EO_ANNOT_CAPITAL")
    end
    if city:IsPuppet() then
        return Text.key("TXT_KEY_CIVVACCESS_EO_ANNOT_PUPPET")
    end
    if city:IsOccupied() and not city:IsNoOccupiedUnhappiness() then
        return Text.key("TXT_KEY_CIVVACCESS_EO_ANNOT_OCCUPIED")
    end
    return nil
end

local function cityRowLabel(city)
    local name = city:GetName()
    local annot = cityAnnotation(city)
    if annot ~= nil then
        return Text.format("TXT_KEY_CIVVACCESS_EO_CITY_LABEL", name, annot)
    end
    return name
end

local function rebuildCityRows()
    local p = activePlayer()
    if p == nil then
        return {}
    end
    local rows = {}
    for c in p:Cities() do
        rows[#rows + 1] = c
    end
    return rows
end

-- Production yield includes the city's percent modifier (matches engine
-- EconomicGeneralInfo.lua's totalProductionPerTurn computation).
local function cityProductionPerTurn(city)
    local base = city:GetYieldRate(YieldTypes.YIELD_PRODUCTION)
    return math.floor(base + (base * (city:GetProductionModifier() / 100)))
end

-- Cell text for the production column: "<turns> turns: <name>" when a build
-- is queued, "<name>" if a process is in production (no turns), or "no
-- production" when the queue is empty.
local function productionCellText(city)
    local nameKey = city:GetProductionNameKey()
    local nameText
    if nameKey == nil or nameKey == "" then
        nameText = Text.key("TXT_KEY_CIVVACCESS_EO_PROD_NONE")
    else
        nameText = Text.key(nameKey)
    end
    if
        city:IsProduction()
        and not city:IsProductionProcess()
        and city:GetCurrentProductionDifferenceTimes100(false, false) > 0
    then
        local turns = city:GetProductionTurnsLeft()
        if turns ~= nil and turns > 0 then
            return Text.formatPlural("TXT_KEY_CIVVACCESS_EO_PROD_CELL", turns, turns, nameText)
        end
    end
    return nameText
end

-- Cell text combining the production-per-turn yield with the queued-item
-- description, so a single column conveys both rate and target. Sort by
-- the rate so columnar comparison is meaningful.
local function productionColumnCell(city)
    return Text.format("TXT_KEY_CIVVACCESS_EO_PROD_FULL", cityProductionPerTurn(city), productionCellText(city))
end

-- Mirror of EconomicOverview.lua's OnClose: dequeue this popup so the engine
-- pops it off its own popup stack and our SetShowHideHandler hide branch
-- removes us from HandlerStack.
local function dismissPopup()
    UIManager:DequeuePopup(ContextPtr)
end

-- Production stacks on top of EO via the engine's own popup queue (the
-- ChooseProductionPopup HandlerStack push lands at depth+1 above EO and
-- pops back to EO when closed), so we don't dismiss EO here -- the user
-- queues a build and returns to the table.
local function openChooseProduction(city)
    local popup = {
        Type = ButtonPopupTypes.BUTTONPOPUP_CHOOSEPRODUCTION,
        Data1 = city:GetID(),
        Data2 = -1,
        Data3 = -1,
        Option1 = false,
        Option2 = false,
    }
    Events.SerialEventGameMessagePopup(popup)
end

-- Tech tree won't stack on top of EO -- the engine's popup queue blocks
-- BUTTONPOPUP_TECH_TREE behind any open popup, so dispatching while EO
-- is showing leaves the tree pending until the user manually closes EO.
-- Mirror TechPopup.OpenTechTree's "ClosePopup() then fire" pattern by
-- dismissing EO first; the queued tree opens immediately on the next tick.
-- The row's city is unused (the tree is a per-player resource).
local function openTechTree(_city)
    dismissPopup()
    Events.SerialEventGameMessagePopup({
        Type = ButtonPopupTypes.BUTTONPOPUP_TECH_TREE,
        Data1 = -1,
        Data2 = -1,
        Data3 = -1,
        Option1 = false,
        Option2 = false,
    })
end

-- Sends the cursor to the city's hex via ScannerNav.jumpCursorTo so the
-- jump shares the bookmark / scanner Home semantics: "already here"
-- short-circuit, Backspace pre-jump anchor, Cursor.jumpTo's announce
-- composer. Dismisses EO first so the user lands back in world view with
-- the cursor seated on the picked city instead of staring at a still-open
-- popup. Speech for the new cursor position is the glance text that
-- jumpCursorTo returns.
local function focusCity(city)
    local plot = city:Plot()
    dismissPopup()
    local glance = civvaccess_shared.modules.ScannerNav.jumpCursorTo(plot:GetX(), plot:GetY())
    if glance ~= nil and glance ~= "" then
        SpeechPipeline.speakInterrupt(glance)
    end
end

-- Per-stat Civilopedia anchor. Each stat column gets a constant pediaName
-- routing Ctrl+I to the matching concept article. The strings are the raw
-- TXT_KEY of each concept's Description, which CivilopediaScreen indexes
-- in searchableTextKeyList.
local function constPedia(textKey)
    return function(_)
        return textKey
    end
end

-- VP's cities table keeps the fraction on per-city yields
-- (GetYieldRateTimes100 / 100, shown as a trimmed decimal); vanilla's table
-- floors. This is the one screen we keep the fraction -- everywhere else
-- floors, matching VP's own top panel. Game.IsCustomModOption exists only on
-- the CP DLL, so it doubles as the engine probe (the same gate the
-- ChooseProduction preamble uses for culture). Gold and science are standard
-- yields on both engines; culture and faith are real yields only under VP, so
-- the vanilla branch keeps the bespoke per-turn getters.
local function isCP()
    return Game.IsCustomModOption ~= nil
end

local function cityYield(city, yieldType)
    if isCP() then
        return city:GetYieldRateTimes100(yieldType) / 100
    end
    return city:GetYieldRate(yieldType)
end

local function cityCulture(city)
    if isCP() then
        return city:GetYieldRateTimes100(YieldTypes.YIELD_CULTURE) / 100
    end
    return city:GetJONSCulturePerTurn()
end

local function cityFaith(city)
    if isCP() then
        return city:GetYieldRateTimes100(YieldTypes.YIELD_FAITH) / 100
    end
    return city:GetFaithPerTurn()
end

-- The third Cities column drifts. Vanilla shows city combat strength plus
-- HP. VP repurposes it to per-city unhappiness: its EconomicGeneralInfo
-- comments out the strength line in favour of GetUnhappinessAggregated and
-- hangs the breakdown (GetCityUnhappinessBreakdown) on the row tooltip,
-- showing HP only as a separate health bar. User call (2026-06-13): the VP
-- column carries unhappiness only -- HP stays on the cursor and Military
-- Overview. The unhappiness getters belong to the VP balance happiness model
-- (per-city aggregated unhappiness); a Community-Patch-only session runs the
-- vanilla surplus model and its EconomicGeneralInfo shows strength, so gate on
-- the approval mode (the seam's balance discriminator), not bare CP-DLL
-- presence.
local function strengthOrUnhappinessColumn()
    if Game.IsCustomModOption ~= nil and Game.IsCustomModOption("BALANCE_VP") then
        return {
            name = "TXT_KEY_CIVVACCESS_EO_COL_UNHAPPINESS",
            getCell = function(c)
                return tostring(math.floor(c:GetUnhappinessAggregated()))
            end,
            sortKey = function(c)
                return c:GetUnhappinessAggregated()
            end,
            getTooltip = function(c)
                return c:GetCityUnhappinessBreakdown(false)
            end,
            enterAction = focusCity,
            pediaName = constPedia("TXT_KEY_HAPPINESS_HEADING1_TITLE"),
        }
    end
    return {
        name = "TXT_KEY_CIVVACCESS_EO_COL_STRENGTH",
        getCell = function(c)
            local maxHP = GameDefines.MAX_CITY_HIT_POINTS
            local hpText = Text.format("TXT_KEY_CIVVACCESS_CITY_HP_FRACTION", maxHP - c:GetDamage(), maxHP)
            return Text.format("TXT_KEY_CIVVACCESS_EO_DEF_CELL", math.floor(c:GetStrengthValue() / 100), hpText)
        end,
        sortKey = function(c)
            return c:GetStrengthValue()
        end,
        enterAction = focusCity,
        pediaName = constPedia("TXT_KEY_COMBAT_COMBATSTRENGTH_HEADING3_TITLE"),
    }
end

-- Enter on a stat column with no more specific destination defaults to
-- focusing the row's city on the world view. Science is the one stat with
-- a screen of its own (the tech tree); production keeps its own commit
-- popup. Every other column piggy-backs on focusCity so Enter is never a
-- no-op.
local function buildCityColumns()
    local cols = {
        {
            name = "TXT_KEY_CIVVACCESS_EO_COL_POPULATION",
            getCell = function(c)
                return Text.format("TXT_KEY_CIVVACCESS_EO_POP_CELL", c:GetPopulation(), CitySpeech.growthToken(c))
            end,
            sortKey = function(c)
                return c:GetPopulation()
            end,
            enterAction = focusCity,
            pediaName = constPedia("TXT_KEY_FOOD_CITYGROWTH_HEADING2_TITLE"),
        },
        strengthOrUnhappinessColumn(),
        {
            name = "TXT_KEY_CIVVACCESS_EO_COL_FOOD",
            getCell = function(c)
                local progress = Text.format("TXT_KEY_CIVVACCESS_CITY_FOOD_PROGRESS", c:GetFood(), c:GrowthThreshold())
                return Text.format("TXT_KEY_CIVVACCESS_EO_FOOD_CELL", formatSigned(c:FoodDifference()), progress)
            end,
            sortKey = function(c)
                return c:FoodDifference()
            end,
            enterAction = focusCity,
            pediaName = constPedia("TXT_KEY_FOOD_HEADING1_TITLE"),
        },
    }
    if not Game.IsOption(GameOptionTypes.GAMEOPTION_NO_SCIENCE) then
        cols[#cols + 1] = {
            name = "TXT_KEY_CIVVACCESS_EO_COL_SCIENCE",
            getCell = function(c)
                return formatSigned(cityYield(c, YieldTypes.YIELD_SCIENCE))
            end,
            sortKey = function(c)
                return cityYield(c, YieldTypes.YIELD_SCIENCE)
            end,
            enterAction = openTechTree,
            pediaName = constPedia("TXT_KEY_TECH_HEADING1_TITLE"),
        }
    end
    cols[#cols + 1] = {
        name = "TXT_KEY_CIVVACCESS_EO_COL_GOLD",
        getCell = function(c)
            return formatSigned(cityYield(c, YieldTypes.YIELD_GOLD))
        end,
        sortKey = function(c)
            return cityYield(c, YieldTypes.YIELD_GOLD)
        end,
        enterAction = focusCity,
        pediaName = constPedia("TXT_KEY_GOLD_HEADING1_TITLE"),
    }
    cols[#cols + 1] = {
        name = "TXT_KEY_CIVVACCESS_EO_COL_CULTURE",
        getCell = function(c)
            return Text.format(
                "TXT_KEY_CIVVACCESS_EO_CULTURE_CELL",
                formatSigned(cityCulture(c)),
                CitySpeech.borderGrowthToken(c)
            )
        end,
        sortKey = function(c)
            return cityCulture(c)
        end,
        enterAction = focusCity,
        pediaName = constPedia("TXT_KEY_CULTURE_HEADING1_TITLE"),
    }
    if not Game.IsOption(GameOptionTypes.GAMEOPTION_NO_RELIGION) then
        cols[#cols + 1] = {
            name = "TXT_KEY_CIVVACCESS_EO_COL_FAITH",
            getCell = function(c)
                return formatSigned(cityFaith(c))
            end,
            sortKey = function(c)
                return cityFaith(c)
            end,
            enterAction = focusCity,
            pediaName = constPedia("TXT_KEY_CONCEPT_RELIGION_FAITH_EARNING_DESCRIPTION"),
        }
    end
    -- LekMod adds a golden-age-points column (golden-age points are a real
    -- city yield there); the yield type exists only on LekMod, so the column
    -- appears only there. getCell reads through the seam.
    if YieldTypes.YIELD_GOLDEN_AGE_POINTS ~= nil then
        cols[#cols + 1] = {
            name = "TXT_KEY_CIVVACCESS_EO_COL_GOLDEN_AGE",
            getCell = function(c)
                return formatSigned(EngineData.cityGoldenAgePerTurn(c) or 0)
            end,
            sortKey = function(c)
                return EngineData.cityGoldenAgePerTurn(c) or 0
            end,
            enterAction = focusCity,
            pediaName = constPedia("TXT_KEY_SPECIALISTSANDGP_GOLDENAGE_HEADING4_TITLE"),
        }
    end
    -- Demand column: "n/a" before any demand cycle (the same sentinel the
    -- Resources tab's Used column speaks), the demanded resource while one
    -- is pending, the WLTKD turns remaining while the celebration runs.
    -- Cell text comes from CityStats.demandRow so the wording (and its
    -- CP/VP handling) matches CityView. The sort key derives from the same
    -- visibility rule so it can never disagree with the cell: descending
    -- sort leads with celebrating cities (by turns remaining), then
    -- demanding cities, then the n/a rest.
    cols[#cols + 1] = {
        name = "TXT_KEY_CIVVACCESS_EO_COL_DEMAND",
        getCell = function(c)
            return CityStats.demandRow(c) or Text.key("TXT_KEY_CIVVACCESS_EO_RES_NA")
        end,
        sortKey = function(c)
            if CityStats.demandRow(c) == nil then
                return -1
            end
            local turns = c:GetWeLoveTheKingDayCounter()
            if turns > 0 then
                return turns
            end
            return 0
        end,
        enterAction = focusCity,
        -- Ctrl+I: the demanded resource's article when one is visible,
        -- the WLTKD concept otherwise.
        pediaName = function(c)
            local demanded = c:GetResourceDemanded(true)
            if demanded ~= -1 then
                local info = GameInfo.Resources[demanded]
                if info ~= nil then
                    return Text.key(info.Description)
                end
            end
            return "TXT_KEY_RESOURCES_CITYREQUESTS_HEADING3_TITLE"
        end,
    }
    cols[#cols + 1] = {
        name = "TXT_KEY_CIVVACCESS_EO_COL_PRODUCTION",
        getCell = productionColumnCell,
        sortKey = cityProductionPerTurn,
        enterAction = openChooseProduction,
        -- Ctrl+I jumps to the queued building / unit / process article. The
        -- production name key is what GetProductionNameKey returns directly;
        -- localize for the lowercase pedia search index.
        pediaName = function(c)
            local key = c:GetProductionNameKey()
            if key == nil or key == "" then
                return nil
            end
            return Text.key(key)
        end,
    }
    return cols
end

local function buildCitiesTab()
    return BaseTable.create({
        tabName = "TXT_KEY_CIVVACCESS_EO_TAB_CITIES",
        columns = buildCityColumns(),
        rebuildRows = rebuildCityRows,
        rowKey = function(city)
            return city:GetID()
        end,
        rowLabel = cityRowLabel,
    })
end

-- ===== Gold tab =======================================================

local function goldTextItem(labelKey, valueFn, pediaName)
    return BaseMenuItems.Text({
        labelFn = function()
            return Text.format(labelKey, valueFn())
        end,
        pediaName = pediaName,
    })
end

local function activeHandicap()
    return GameInfo.HandicapInfos[Game.GetHandicapType()]
end

-- Per-city sub-list builder for the gold-tab drillables (Cities income,
-- City connections income, Buildings expense). Each city contributing a
-- non-zero amount becomes a Text row "<city>, <amount>". includePred is
-- optional and filters which cities to consider -- City connections needs
-- it to mirror the engine's "only when capital-connected" rule. cached=false
-- on the parent Group so each drill-in re-queries; empty result emits a
-- placeholder so the drillable never reads as a silent dead-end.
local function perCityGoldEntries(amountFn, includePred)
    local p = activePlayer()
    if p == nil then
        return {}
    end
    local items = {}
    for city in p:Cities() do
        if includePred == nil or includePred(p, city) then
            local amount = amountFn(p, city)
            if amount and amount ~= 0 then
                items[#items + 1] = BaseMenuItems.Text({
                    labelText = Text.format("TXT_KEY_CIVVACCESS_EO_CITY_LINE", city:GetName(), formatNumber(amount)),
                })
            end
        end
    end
    if #items == 0 then
        items[1] = BaseMenuItems.Text({ labelText = Text.key("TXT_KEY_CIVVACCESS_EO_GROUP_EMPTY") })
    end
    return items
end

-- Tooltip builders that mirror the engine's row tooltips on the gold
-- screen. Each row inside Income / Expenses is a flat Text item; the
-- BaseMenuItems tooltipFn lets us append the engine's hover text to the
-- spoken announcement (with the framework's dedupe + [NEWLINE]
-- normalization). For static tooltips we just point at the engine
-- TXT_KEY via tooltipKey; the dynamic ones (Trade routes, Units,
-- Buildings, Improvements) need handicap- / formula-aware composition,
-- so they assemble through Text.key / Text.format which keeps the
-- engine's icon / NEWLINE markup intact for TextFilter to strip at
-- speech time.
-- The engine's tooltip leads with TXT_KEY_EO_INCOME_TRADE ("Income From
-- City Connections"), which is now a verbatim rephrasal of our row label
-- since we matched BNW's terminology. Skip that opener and surface only
-- the parts the row label doesn't already cover: the active gold
-- modifier (when non-zero) and the base / per-citizen formula.
local function tradeRoutesIncomeTooltip()
    local parts = {}
    local p = activePlayer()
    local mod = p:GetCityConnectionTradeRouteGoldModifier()
    if mod ~= 0 then
        parts[#parts + 1] = Text.format("TXT_KEY_EGI_TRADE_ROUTE_MOD_INFO", mod)
    end
    -- VP's gold-from-connections formula adds a capital-population term, so
    -- its TXT_KEY_TRADE_ROUTE_INCOME_INFO takes four args (base, per-capital-
    -- pop multiplier, capital pop, per-pop multiplier) where vanilla's takes
    -- two. Calling the two-arg form against VP's deployed four-slot key would
    -- leave its {3}/{4} placeholders spoken raw.
    if isCP() then
        local capitalPop = 0
        local capital = p:GetCapitalCity()
        if capital ~= nil then
            capitalPop = capital:GetPopulation()
        end
        parts[#parts + 1] = Text.format(
            "TXT_KEY_TRADE_ROUTE_INCOME_INFO",
            GameDefines.TRADE_ROUTE_BASE_GOLD / 100,
            GameDefines.TRADE_ROUTE_CAPITAL_POP_GOLD_MULTIPLIER / 100,
            capitalPop,
            GameDefines.TRADE_ROUTE_CITY_POP_GOLD_MULTIPLIER / 100
        )
    else
        parts[#parts + 1] = Text.format(
            "TXT_KEY_TRADE_ROUTE_INCOME_INFO",
            GameDefines.TRADE_ROUTE_BASE_GOLD / 100,
            GameDefines.TRADE_ROUTE_CITY_POP_GOLD_MULTIPLIER / 100
        )
    end
    return table.concat(parts, "[NEWLINE]")
end

local function unitsExpenseTooltip()
    local p = activePlayer()
    local total = p:GetNumUnits()
    local free = p:GetNumMaintenanceFreeUnits(DomainTypes.NO_DOMAIN, false)
    local paid = total - free
    local costPer = paid > 0 and p:CalculateUnitCost() / paid or 0
    local parts = {
        Text.format("TXT_KEY_EO_EX_UNITS", Locale.ToNumber(costPer, "#.##"), total),
    }
    if free > 0 then
        parts[#parts + 1] = Text.format("TXT_KEY_EO_EX_UNITS_NO_MAINT", free)
    end
    local pct = activeHandicap().UnitCostPercent
    if pct ~= 100 then
        parts[#parts + 1] = Text.format("TXT_KEY_HANDICAP_MAINTENANCE_MOD", pct)
    end
    return table.concat(parts, "[NEWLINE]")
end

local function buildingsExpenseTooltip()
    local parts = { Text.key("TXT_KEY_EO_EX_BUILDINGS") }
    local pct = activeHandicap().BuildingCostPercent
    if pct ~= 100 then
        parts[#parts + 1] = Text.format("TXT_KEY_HANDICAP_MAINTENANCE_MOD", pct)
    end
    return table.concat(parts, "[NEWLINE]")
end

local function improvementsExpenseTooltip()
    local parts = { Text.key("TXT_KEY_EO_EX_IMPROVEMENTS") }
    -- The improvements maintenance handicap modifier moved fields: VP reads
    -- ImprovementCostPercent, vanilla RouteCostPercent.
    local pct
    if isCP() then
        pct = activeHandicap().ImprovementCostPercent
    else
        pct = activeHandicap().RouteCostPercent
    end
    if pct ~= 100 then
        parts[#parts + 1] = Text.format("TXT_KEY_HANDICAP_MAINTENANCE_MOD", pct)
    end
    return table.concat(parts, "[NEWLINE]")
end

-- Income breakdown. Cities drills into per-city contributions (the only
-- per-city slice the user actually wants on this screen); Trade routes
-- carries the engine's formula tooltip inline; Diplomacy and Religion
-- get no tooltip since the engine's text ("Income From X") is just the
-- row name in a sentence and adds nothing the in-context label hasn't
-- already conveyed.
local function buildIncomeBreakdownItems()
    return {
        BaseMenuItems.Group({
            labelFn = function()
                return Text.format(
                    "TXT_KEY_CIVVACCESS_EO_INCOME_CITIES",
                    formatGoldT100(activePlayer():GetGoldFromCitiesTimes100())
                )
            end,
            cached = false,
            pediaName = "TXT_KEY_GOLD_HEADING1_TITLE",
            itemsFn = function()
                return perCityGoldEntries(function(_, c)
                    return c:GetYieldRateTimes100(YieldTypes.YIELD_GOLD) / 100
                end)
            end,
        }),
        BaseMenuItems.Text({
            labelFn = function()
                local v = activePlayer():GetGoldPerTurnFromDiplomacy()
                if v < 0 then
                    v = 0
                end
                return Text.format("TXT_KEY_CIVVACCESS_EO_INCOME_DIPLO", formatNumber(v))
            end,
            pediaName = "TXT_KEY_GOLD_DIPLOMACY_HEADING3_TITLE",
        }),
        BaseMenuItems.Text({
            labelFn = function()
                local v = activePlayer():GetGoldPerTurnFromReligion()
                if v < 0 then
                    v = 0
                end
                return Text.format("TXT_KEY_CIVVACCESS_EO_INCOME_RELIGION", formatNumber(v))
            end,
            pediaName = "TXT_KEY_CONCEPT_RELIGION_FAITH_EARNING_DESCRIPTION",
        }),
        BaseMenuItems.Group({
            labelFn = function()
                return Text.format(
                    "TXT_KEY_CIVVACCESS_EO_INCOME_TRADE",
                    formatGoldT100(activePlayer():GetCityConnectionGoldTimes100())
                )
            end,
            cached = false,
            tooltipFn = tradeRoutesIncomeTooltip,
            pediaName = "TXT_KEY_GOLD_TRADE_ROUTES_HEADING3_TITLE",
            itemsFn = function()
                return perCityGoldEntries(function(p, c)
                    return p:GetCityConnectionRouteGoldTimes100(c) / 100
                end, function(p, c)
                    return p:IsCapitalConnectedToCity(c)
                end)
            end,
        }),
    }
end

-- Expense breakdown. Units / Buildings / Improvements all carry the
-- engine maintenance tooltips (cost-per-unit, handicap modifier, the
-- roads / RR formula). Diplomacy expense gets no tooltip for the same
-- "engine text just rephrases the row name" reason as the income side.
local function buildExpensesBreakdownItems()
    return {
        BaseMenuItems.Text({
            labelFn = function()
                return Text.format(
                    "TXT_KEY_CIVVACCESS_EO_EXPENSE_UNITS",
                    formatNumber(activePlayer():CalculateUnitCost())
                )
            end,
            tooltipFn = unitsExpenseTooltip,
            pediaName = "TXT_KEY_GOLD_MAINTENANCE_HEADING3_TITLE",
        }),
        BaseMenuItems.Group({
            labelFn = function()
                return Text.format(
                    "TXT_KEY_CIVVACCESS_EO_EXPENSE_BUILDINGS",
                    formatNumber(activePlayer():GetBuildingGoldMaintenance())
                )
            end,
            cached = false,
            tooltipFn = buildingsExpenseTooltip,
            pediaName = "TXT_KEY_GOLD_MAINTENANCE_HEADING3_TITLE",
            itemsFn = function()
                return perCityGoldEntries(function(_, c)
                    return c:GetTotalBaseBuildingMaintenance()
                end)
            end,
        }),
        BaseMenuItems.Text({
            labelFn = function()
                return Text.format(
                    "TXT_KEY_CIVVACCESS_EO_EXPENSE_IMPROVEMENTS",
                    formatNumber(activePlayer():GetImprovementGoldMaintenance())
                )
            end,
            tooltipFn = improvementsExpenseTooltip,
            pediaName = "TXT_KEY_GOLD_ROAD_HEADING3_TITLE",
        }),
        BaseMenuItems.Text({
            labelFn = function()
                local v = activePlayer():GetGoldPerTurnFromDiplomacy()
                if v > 0 then
                    v = 0
                else
                    v = -v
                end
                return Text.format("TXT_KEY_CIVVACCESS_EO_EXPENSE_DIPLO", formatNumber(v))
            end,
            pediaName = "TXT_KEY_GOLD_DIPLOMACY_HEADING3_TITLE",
        }),
    }
end

-- Build the gold tab's items list. The science-penalty row is appended
-- conditionally on net gold being negative -- the engine's "Penalty From
-- Gold Deficit" only kicks in then (science is debited 1:1 against the
-- deficit), and at any other time speaking the row would either be a
-- misleading 0 or just noise. Re-evaluated per screen open via the
-- install onShow hook so a player who flips between surplus and deficit
-- across turns sees the row appear / disappear accordingly.
local function buildGoldItems()
    local items = {
        goldTextItem("TXT_KEY_CIVVACCESS_EO_GOLD_TOTAL", function()
            return formatNumber(activePlayer():GetGold())
        end, "TXT_KEY_GOLD_HEADING1_TITLE"),
        BaseMenuItems.Group({
            labelFn = function()
                return Text.format(
                    "TXT_KEY_CIVVACCESS_EO_INCOME_TOTAL",
                    formatGoldT100(activePlayer():CalculateGrossGoldTimes100())
                )
            end,
            cached = false,
            pediaName = "TXT_KEY_GOLD_HEADING1_TITLE",
            itemsFn = buildIncomeBreakdownItems,
        }),
        BaseMenuItems.Group({
            labelFn = function()
                return Text.format(
                    "TXT_KEY_CIVVACCESS_EO_EXPENSES_TOTAL",
                    formatNumber(activePlayer():CalculateInflatedCosts())
                )
            end,
            cached = false,
            pediaName = "TXT_KEY_GOLD_MAINTENANCE_HEADING3_TITLE",
            itemsFn = buildExpensesBreakdownItems,
        }),
        goldTextItem("TXT_KEY_CIVVACCESS_EO_GOLD_NET", function()
            return formatGoldT100(activePlayer():CalculateGoldRateTimes100())
        end, "TXT_KEY_GOLD_HEADING1_TITLE"),
    }
    local p = activePlayer()
    if p ~= nil and p:CalculateGoldRateTimes100() < 0 then
        items[#items + 1] = BaseMenuItems.Text({
            labelFn = function()
                -- Engine returns this signed-negative (it sums the negative
                -- treasury+gpt to come up with how much science gets clawed
                -- back). The visual panel passes that through verbatim, so
                -- sighted players read "Science Lost / Turn: -2.5", which
                -- the eye parses instantly. Spoken sequentially, "Science
                -- lost from gold deficit, negative two point five" is a
                -- double-negative -- the label already carries the "lost"
                -- meaning. Negate so the row reads as a positive magnitude.
                return Text.format(
                    "TXT_KEY_CIVVACCESS_EO_SCIENCE_PENALTY",
                    formatGoldT100(-activePlayer():GetScienceFromBudgetDeficitTimes100())
                )
            end,
            pediaName = "TXT_KEY_GOLD_RUNNINGOUT_HEADING2_TITLE",
        })
    end
    return items
end

-- Hoisted so the install onShow can call setItems(buildGoldItems()) on
-- each screen open and refresh the conditional science-penalty row.
local m_goldTab

local function buildGoldTab()
    m_goldTab = TabbedShell.menuTab({
        tabName = "TXT_KEY_CIVVACCESS_EO_TAB_GOLD",
        menuSpec = {
            displayName = Text.key("TXT_KEY_CIVVACCESS_EO_TAB_GOLD"),
            items = buildGoldItems(),
        },
    })
    return m_goldTab
end

-- ===== Happiness tab ===================================================

-- Cities the engine attributes occupied-city / occupied-population
-- unhappiness to (occupied AND not the no-occupied-unhappiness exemption).
-- Engine HappinessInfo iterates the same predicate to compute its
-- occupied counts. Shared by visibility-gating in the unhappiness sources
-- group and by each amount-row labelFn that re-iterates for freshness.
local function countOccupiedCities(player)
    local n = 0
    for c in player:Cities() do
        if c:IsOccupied() and not c:IsNoOccupiedUnhappiness() then
            n = n + 1
        end
    end
    return n
end

local function sumOccupiedPop(player)
    local n = 0
    for c in player:Cities() do
        if c:IsOccupied() and not c:IsNoOccupiedUnhappiness() then
            n = n + c:GetPopulation()
        end
    end
    return n
end

-- Per-city happiness sub-list. amountFn returns the per-city amount;
-- annotateFn (optional) returns a string suffix appended to the row, used
-- by the unhappiness breakdown to flag occupied cities.
local function perCityHappinessEntries(amountFn, includePred, annotateFn)
    local p = activePlayer()
    if p == nil then
        return {}
    end
    local items = {}
    for city in p:Cities() do
        if includePred == nil or includePred(p, city) then
            local amount = amountFn(p, city)
            local label
            local annot = annotateFn and annotateFn(p, city) or nil
            if annot ~= nil and annot ~= "" then
                label = Text.format(
                    "TXT_KEY_CIVVACCESS_EO_CITY_LINE_ANNOT",
                    city:GetName(),
                    formatNumber(amount or 0),
                    annot
                )
            else
                label = Text.format("TXT_KEY_CIVVACCESS_EO_CITY_LINE", city:GetName(), formatNumber(amount or 0))
            end
            items[#items + 1] = BaseMenuItems.Text({ labelText = label })
        end
    end
    if #items == 0 then
        items[1] = BaseMenuItems.Text({ labelText = Text.key("TXT_KEY_CIVVACCESS_EO_GROUP_EMPTY") })
    end
    return items
end

-- Iterate the player's owned luxuries (those with positive base happiness
-- per the Expansion2 binding) and invoke fn(resource, hBase) for each.
-- The Lua binding for GetHappinessFromLuxury silently adds
-- GetExtraHappinessPerLuxury to its C++ return when positive
-- (CvLuaPlayer.cpp lGetHappinessFromLuxury), so the raw Lua return is
-- base + perLux per luxury. Strip the bonus back out so callers see the
-- per-resource XML happiness alone; the misc-residual formula and the
-- per-row display both rely on a true base.
local function forEachOwnedLuxury(player, fn)
    local perLux = player:GetExtraHappinessPerLuxury()
    for resource in GameInfo.Resources() do
        local h = player:GetHappinessFromLuxury(resource.ID)
        if h and h > 0 then
            fn(resource, h - perLux)
        end
    end
end

local function luxuryBaseSumAndCount(player)
    local baseSum, count = 0, 0
    forEachOwnedLuxury(player, function(_, hBase)
        baseSum = baseSum + hBase
        count = count + 1
    end)
    return baseSum, count
end

-- Misc-from-luxuries residual. GetHappinessFromResources sums base +
-- variety + (per-luxury rate * count); whatever remains (Mt. Kailash,
-- League luxury bonuses, etc.) lands here per engine attribution.
local function luxuryMiscResidual(player, baseSum, count)
    return player:GetHappinessFromResources()
        - baseSum
        - player:GetHappinessFromResourceVariety()
        - (player:GetExtraHappinessPerLuxury() * count)
end

-- Difficulty handicap residual. Engine has no accessor; total happiness
-- minus every other listed source is what falls out, so we replicate the
-- same subtraction chain HappinessInfo.lua does.
local function difficultyHappiness(player)
    return player:GetHappiness()
        - EngineData.happinessFromPolicies(player)
        - player:GetHappinessFromResources()
        - EngineData.happinessFromBuildings(player)
        - player:GetHappinessFromCities()
        - player:GetHappinessFromTradeRoutes()
        - player:GetHappinessFromReligion()
        - player:GetHappinessFromNaturalWonders()
        - player:GetHappinessFromMinorCivs()
        - (player:GetExtraHappinessPerCity() * player:GetNumCities())
        - player:GetHappinessFromLeagues()
end

-- Drilldown for the Luxuries header: one row per owned luxury, then
-- three bottom rows for the contributions the per-luxury list doesn't
-- capture (diversity bonus, multiplied per-luxury bonus, residual). With
-- the Luxuries header showing the full GetHappinessFromResources() total,
-- every child row in this drilldown is part of an additive breakdown that
-- sums back to the header.
local function perLuxuryHappinessEntries()
    local p = activePlayer()
    if p == nil then
        return {}
    end
    local items = {}
    local baseSum, count = 0, 0
    forEachOwnedLuxury(p, function(resource, hBase)
        baseSum = baseSum + hBase
        count = count + 1
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.format(
                "TXT_KEY_CIVVACCESS_EO_CITY_LINE",
                Text.key(resource.Description),
                formatNumber(hBase)
            ),
            pediaName = Text.key(resource.Description),
        })
    end)
    local variety = p:GetHappinessFromResourceVariety()
    if variety > 0 then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.format("TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURY_VARIETY", variety),
        })
    end
    -- Per-luxury bonus shown as the multiplied contribution (rate * count),
    -- not the rate. Within the additive drilldown, the listener can place
    -- the value alongside the per-resource numbers and confirm the sum
    -- matches the header total. The bare rate in this context reads as
    -- another individual luxury entry rather than a separate bonus bucket.
    local perLux = p:GetExtraHappinessPerLuxury()
    local bonusTotal = perLux * count
    if perLux >= 1 and count > 0 then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.format("TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURY_BONUS", bonusTotal),
        })
    end
    local misc = p:GetHappinessFromResources() - baseSum - variety - bonusTotal
    if misc > 0 then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.format("TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURY_MISC", misc),
        })
    end
    if #items == 0 then
        items[1] = BaseMenuItems.Text({ labelText = Text.key("TXT_KEY_CIVVACCESS_EO_GROUP_EMPTY") })
    end
    return items
end

-- ===== Unhappiness tooltip composers ==================================
-- Engine builds these tooltips dynamically: a per-unit base text plus a
-- chain of conditional modifier appendices (handicap / policies / traits /
-- map / capital / specialist). Each composer below mirrors the engine's
-- exact composition for one row, including the [NEWLINE][NEWLINE] gaps
-- TextFilter normalizes at speech time. Text.format / Text.key resolve the
-- engine TXT_KEYs through Locale.

local function appendModifier(extras, key, ...)
    extras[#extras + 1] = "[NEWLINE][NEWLINE]" .. Text.format(key, ...)
end

-- Modifier extras shared by the Cities and Occupied Cities tooltips:
-- handicap, player city-count mod, civ trait city-count mod, world-size
-- mod. Both rows attach the same chain because both compute against the
-- same per-city scaling (engine HappinessInfo applies these to both rows
-- with identical predicates).
local function citiesModifierExtras(p, handicap)
    local extras = {}
    local mod = handicap.NumCitiesUnhappinessMod
    if mod ~= 100 then
        appendModifier(extras, "TXT_KEY_NUMBER_OF_CITIES_HANDICAP_TT", 100 - mod)
    end
    mod = p:GetCityCountUnhappinessMod()
    if mod ~= 0 then
        appendModifier(extras, "TXT_KEY_UNHAPPINESS_MOD_PLAYER", mod)
    end
    mod = p:GetTraitCityUnhappinessMod()
    if mod ~= 0 then
        appendModifier(extras, "TXT_KEY_UNHAPPINESS_MOD_TRAIT", mod)
    end
    mod = Game:GetWorldNumCitiesUnhappinessPercent()
    if mod ~= 100 then
        appendModifier(extras, "TXT_KEY_UNHAPPINESS_MOD_MAP", 100 - mod)
    end
    return extras
end

-- Assemble a base tooltip with the "(Normally)" qualifier when modifier
-- extras attach. [NEWLINE] separates the segments so TextFilter normalizes
-- prosody at speech time -- raw " " glue would inject an unnormalized
-- space between localized fragments and break sentence boundaries in some
-- locales.
local function tooltipWithNormally(base, extras)
    if #extras > 0 then
        return base .. "[NEWLINE]" .. Text.key("TXT_KEY_NORMALLY") .. "." .. table.concat(extras)
    end
    return base .. "."
end

local function citiesUnhappinessTooltip()
    local p = activePlayer()
    local extras = citiesModifierExtras(p, activeHandicap())
    -- Cities is the one row whose base text has two variants: engine swaps
    -- to TT_NORMALLY when modifiers attach instead of inlining "(Normally)"
    -- like the other three rows do.
    if #extras > 0 then
        return Text.key("TXT_KEY_NUMBER_OF_CITIES_TT_NORMALLY") .. table.concat(extras)
    end
    return Text.key("TXT_KEY_NUMBER_OF_CITIES_TT")
end

local function occupiedCitiesUnhappinessTooltip()
    local p = activePlayer()
    local extras = citiesModifierExtras(p, activeHandicap())
    return tooltipWithNormally(Text.key("TXT_KEY_NUMBER_OF_OCCUPIED_CITIES_TT"), extras)
end

local function citizensUnhappinessTooltip()
    local p = activePlayer()
    local handicap = activeHandicap()
    local extras = {}
    local mod = handicap.PopulationUnhappinessMod
    if mod ~= 100 then
        appendModifier(extras, "TXT_KEY_NUMBER_OF_CITIES_HANDICAP_TT", 100 - mod)
    end
    mod = p:GetUnhappinessMod()
    if mod ~= 0 then
        appendModifier(extras, "TXT_KEY_UNHAPPINESS_MOD_PLAYER", mod)
    end
    mod = p:GetTraitPopUnhappinessMod()
    if mod ~= 0 then
        appendModifier(extras, "TXT_KEY_UNHAPPINESS_MOD_TRAIT", mod)
    end
    mod = p:GetCapitalUnhappinessMod()
    if mod ~= 0 then
        appendModifier(extras, "TXT_KEY_UNHAPPINESS_MOD_CAPITAL", mod)
    end
    if p:IsHalfSpecialistUnhappiness() then
        extras[#extras + 1] = "[NEWLINE][NEWLINE]" .. Text.key("TXT_KEY_UNHAPPINESS_MOD_SPECIALIST")
    end
    return tooltipWithNormally(Text.key("TXT_KEY_POP_UNHAPPINESS_TT"), extras)
end

local function occupiedCitizensUnhappinessTooltip()
    local p = activePlayer()
    local handicap = activeHandicap()
    local extras = {}
    local mod = handicap.PopulationUnhappinessMod
    if mod ~= 100 then
        appendModifier(extras, "TXT_KEY_NUMBER_OF_CITIES_HANDICAP_TT", 100 - mod)
    end
    mod = p:GetOccupiedPopulationUnhappinessMod()
    if mod ~= 0 then
        appendModifier(extras, "TXT_KEY_UNHAPPINESS_MOD_PLAYER", mod)
    end
    if p:IsHalfSpecialistUnhappiness() then
        extras[#extras + 1] = "[NEWLINE][NEWLINE]" .. Text.key("TXT_KEY_UNHAPPINESS_MOD_SPECIALIST")
    end
    return tooltipWithNormally(Text.key("TXT_KEY_OCCUPIED_POP_UNHAPPINESS_TT"), extras)
end

-- ===== VP-balance happiness tab =====
-- Under the VP balance model the source groups mirror the top panel's
-- happiness tooltip -- the same row set and order the H key detail
-- speaks -- not VP's own HappinessInfo page, whose headline getters are
-- internal buckets under the citizen-needs model (see the totals-label
-- helpers below). Every empire-wide per-source sum shows when non-zero,
-- matching the tooltip's hide rule. The per-city drillables reuse the
-- engine's prebuilt per-city breakdown strings split per line (the same
-- strings CityView's Stats drillables use) -- the panel shows them as
-- hover tooltips, our pattern is drill-in.

-- One drillable per owned city: label "name, amount", children the city's
-- breakdown lines. City handles are held live and re-read per announce.
local function vpCityBreakdownEntries(amountFn, breakdownFn)
    local p = activePlayer()
    if p == nil then
        return {}
    end
    local items = {}
    for city in p:Cities() do
        local c = city
        items[#items + 1] = BaseMenuItems.Group({
            labelFn = function()
                return Text.format("TXT_KEY_CIVVACCESS_EO_CITY_LINE", c:GetName(), formatNumber(amountFn(c)))
            end,
            cached = false,
            itemsFn = function()
                local rows = {}
                for _, line in ipairs(TextFilter.splitLines(breakdownFn(c))) do
                    rows[#rows + 1] = BaseMenuItems.Text({ labelText = line })
                end
                if #rows == 0 then
                    rows[1] = BaseMenuItems.Text({ labelText = Text.key("TXT_KEY_CIVVACCESS_EO_GROUP_EMPTY") })
                end
                return rows
            end,
        })
    end
    if #items == 0 then
        items[1] = BaseMenuItems.Text({ labelText = Text.key("TXT_KEY_CIVVACCESS_EO_GROUP_EMPTY") })
    end
    return items
end

-- Flat "label, value" row whose value re-queries live.
local function vpAmountRow(labelKey, amountFn, pediaName)
    return BaseMenuItems.Text({
        labelFn = function()
            return Text.format(labelKey, formatNumber(amountFn(activePlayer())))
        end,
        pediaName = pediaName,
    })
end

-- Append a vpAmountRow gated on the tooltip's hide rule (zero rows are
-- hidden). The gate reads once at group-open; the row value re-queries
-- at announce time.
local function vpAppendAmountRow(items, p, amountFn, labelKey, pediaName)
    if amountFn(p) ~= 0 then
        items[#items + 1] = vpAmountRow(labelKey, amountFn, pediaName)
    end
end

local function vpHappySourceItems()
    local p = activePlayer()
    local items = {}
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetBonusHappinessFromLuxuriesFlat()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURIES", "TXT_KEY_RESOURCES_LUXURY_HEADING2_TITLE")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHappinessFromNaturalWonders()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_NATURAL_WONDERS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHappinessFromImprovements()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_IMPROVEMENTS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHappinessFromReligion()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_RELIGION", "TXT_KEY_CONCEPT_RELIGION_FAITH_EARNING_DESCRIPTION")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHappinessFromLeagues()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_WORLD_CONGRESS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetEventHappiness()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_EVENTS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHappinessFromMilitaryUnits()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_MILITARY_UNITS")
    if p:GetHappinessFromTradeRoutes() ~= 0 then
        items[#items + 1] = BaseMenuItems.Group({
            labelFn = function()
                return Text.format(
                    "TXT_KEY_CIVVACCESS_EO_HAPPY_TRADE_ROUTES",
                    activePlayer():GetHappinessFromTradeRoutes()
                )
            end,
            cached = false,
            pediaName = "TXT_KEY_GOLD_TRADE_ROUTES_HEADING3_TITLE",
            itemsFn = function()
                return perCityHappinessEntries(function(player)
                    return player:GetHappinessPerTradeRoute() / 100
                end, function(player, c)
                    return not c:IsCapital() and player:IsCapitalConnectedToCity(c)
                end)
            end,
        })
    end
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHappinessFromMinorCivs()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_CITY_STATES", "TXT_KEY_CITYSTATE_HEADING1_TITLE")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHappinessFromAnnexedMinors()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_ANNEXED_CITY_STATES", "TXT_KEY_CITYSTATE_HEADING1_TITLE")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHappinessFromVassals()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_VASSALS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHappinessFromWarsWithMajors()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_WARS_MAJORS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetHandicapHappiness()
    end, "TXT_KEY_CIVVACCESS_EO_HAPPY_DIFFICULTY")
    -- Local city happiness bucket, last as in the tooltip. The header is
    -- the empire sum of city-local sources only (buildings, policies,
    -- religion, capital handicap) -- the empire happiness distributed
    -- into cities is excluded, since the sibling rows above already
    -- attribute it; including it would double-count every luxury and
    -- wonder inside this bucket. Per-city rows show the same local-only
    -- amount; their breakdown children are the engine's per-city lines,
    -- which carry the distributed empire share as an explicitly labeled
    -- line of their own.
    items[#items + 1] = BaseMenuItems.Group({
        labelFn = function()
            return Text.format(
                "TXT_KEY_CIVVACCESS_EO_HAPPY_GROUP_CITIES",
                activePlayer():GetEmpireHappinessFromCities()
            )
        end,
        cached = false,
        pediaName = "TXT_KEY_HAPPINESS_HEADING1_TITLE",
        itemsFn = function()
            return vpCityBreakdownEntries(function(c)
                return c:GetLocalHappiness(0, true)
            end, function(c)
                return c:GetCityHappinessBreakdown()
            end)
        end,
    })
    return items
end

local function vpUnhappySourceItems()
    local p = activePlayer()
    local items = {}
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromWarWeariness()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_WAR_WEARINESS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromPublicOpinion()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUBLIC_OPINION", "TXT_KEY_SOCIALPOLICY_IDEOLOGY_HEADING3_TITLE")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromOccupiedCities()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_OCCUPIED_POPULATION")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromPuppetCityPopulation()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUPPET_POPULATION")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromFamine()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_FAMINE")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromPillagedTiles()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_PILLAGED")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromIsolation()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_ISOLATION")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromUnits()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_UNITS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromDistress()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_DISTRESS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromPoverty()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_POVERTY")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromIlliteracy()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_ILLITERACY")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromBoredom()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_BOREDOM")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromReligiousUnrest()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_RELIGIOUS_UNREST")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromCitySpecialists()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_SPECIALISTS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromPuppetCitySpecialists()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUPPET_SPECIALISTS")
    vpAppendAmountRow(items, p, function(pl)
        return pl:GetUnhappinessFromBuildings()
    end, "TXT_KEY_CIVVACCESS_EO_UNHAPPY_BUILDINGS")
    -- Per-city breakdown last: one drillable row per city carrying its
    -- aggregated unhappiness (the rows sum to the unhappy-citizens
    -- headline), children the engine's breakdown lines;
    -- bIncludeMedian=false is the panel's form.
    items[#items + 1] = BaseMenuItems.Group({
        labelText = Text.key("TXT_KEY_CIVVACCESS_EO_UNHAPPY_PER_CITY"),
        cached = false,
        itemsFn = function()
            return vpCityBreakdownEntries(function(c)
                return c:GetUnhappinessAggregated()
            end, function(c)
                return c:GetCityUnhappinessBreakdown(false)
            end)
        end,
    })
    return items
end

-- Headline totals. Under VP balance the engine's GetHappiness /
-- GetUnhappiness are internal buckets, not the headline pair: the first
-- is the empire happiness pool before it is distributed into cities,
-- the second only public opinion plus war weariness. The numbers the
-- panel (and the H key) headline are the citizen-needs sums, surfaced
-- through the seam's happinessSummary. The surplus model keeps the
-- vanilla getters.
local function happinessTotalLabel()
    local p = activePlayer()
    local s = EngineData.happinessSummary(p)
    if s.mode == "approval" then
        return Text.format("TXT_KEY_CIVVACCESS_EO_HAPPY_CITIZENS", s.happyCitizens)
    end
    return Text.format("TXT_KEY_CIVVACCESS_EO_HAPPY_TOTAL", p:GetHappiness())
end

local function unhappinessTotalLabel()
    local p = activePlayer()
    local s = EngineData.happinessSummary(p)
    if s.mode == "approval" then
        return Text.format("TXT_KEY_CIVVACCESS_EO_UNHAPPY_CITIZENS", s.unhappyCitizens)
    end
    return Text.format("TXT_KEY_CIVVACCESS_EO_UNHAPPY_TOTAL", p:GetUnhappiness())
end

-- Order mirrors HappinessInfo.lua: Luxuries (drillable, base sum at
-- header) and its three sibling sub-rows (variety / per-luxury bonus /
-- misc), then Local Cities / Buildings / Trade Routes drillables, then
-- the flat sources ending with Difficulty Level. Each conditional row's
-- visibility predicate matches the engine's hide rule for that row.
-- The VP balance model branches the totals rows and both source groups
-- to the vp* builders above.
local function buildHappinessItems()
    return {
        BaseMenuItems.Text({
            labelFn = happinessTotalLabel,
            pediaName = "TXT_KEY_HAPPINESS_HEADING1_TITLE",
        }),
        BaseMenuItems.Group({
            labelText = Text.key("TXT_KEY_CIVVACCESS_EO_GROUP_HAPPY_SOURCES"),
            cached = false,
            pediaName = "TXT_KEY_HAPPINESS_HEADING1_TITLE",
            itemsFn = function()
                local p = activePlayer()
                if EngineData.happinessSummary(p).mode == "approval" then
                    return vpHappySourceItems()
                end
                -- Pre-compute visibility predicates only. Row values are
                -- re-queried inside each labelFn at announce time so we
                -- don't capture stale state in closures.
                local naturalWonders = p:GetHappinessFromNaturalWonders()
                local leagues = p:GetHappinessFromLeagues()

                local items = {}
                -- Luxuries drillable. Header value is the FULL
                -- GetHappinessFromResources() total. Variety, multiplied
                -- per-luxury bonus, and misc live as bottom rows inside
                -- the drilldown, so the per-resource list plus those three
                -- contributions sum exactly to the header.
                items[#items + 1] = BaseMenuItems.Group({
                    labelFn = function()
                        return Text.format(
                            "TXT_KEY_CIVVACCESS_EO_HAPPY_LUXURIES",
                            activePlayer():GetHappinessFromResources()
                        )
                    end,
                    cached = false,
                    pediaName = "TXT_KEY_RESOURCES_LUXURY_HEADING2_TITLE",
                    itemsFn = perLuxuryHappinessEntries,
                })
                -- City happiness wrapper drillable. Three engine row types
                -- ("Local City Happiness", "City Buildings", "Free Happiness
                -- Per City") all describe happiness tied to cities but use
                -- confusing engine names that don't reflect what dominates
                -- each row in practice. Group them under one drillable with
                -- the empire-wide sum at the header so the user gets the
                -- aggregate up front and can drill in for the breakdown.
                items[#items + 1] = BaseMenuItems.Group({
                    labelFn = function()
                        local pl = activePlayer()
                        local sum = pl:GetHappinessFromCities()
                            + EngineData.happinessFromBuildings(pl)
                            + (pl:GetExtraHappinessPerCity() * pl:GetNumCities())
                        return Text.format("TXT_KEY_CIVVACCESS_EO_HAPPY_GROUP_CITIES", sum)
                    end,
                    cached = false,
                    pediaName = "TXT_KEY_HAPPINESS_HEADING1_TITLE",
                    itemsFn = function()
                        local pl = activePlayer()
                        local cityHappy = pl:GetHappinessFromCities()
                        local wonderBonuses = EngineData.happinessFromBuildings(pl)
                        local perCityBonuses = pl:GetExtraHappinessPerCity() * pl:GetNumCities()
                        local children = {}
                        -- Buildings: per-city local happiness from Colosseum,
                        -- Theatre, Stadium, Circus Maximus, Hotel, garrisons,
                        -- religion, policy synergies. Capped at city pop.
                        -- Engine label: "Local City Happiness".
                        if cityHappy ~= 0 then
                            children[#children + 1] = BaseMenuItems.Group({
                                labelFn = function()
                                    return Text.format(
                                        "TXT_KEY_CIVVACCESS_EO_HAPPY_BUILDINGS_PERCITY",
                                        activePlayer():GetHappinessFromCities()
                                    )
                                end,
                                cached = false,
                                tooltipFn = function()
                                    return Text.key("TXT_KEY_CIVVACCESS_EO_HAPPY_BUILDINGS_PERCITY_TT")
                                end,
                                itemsFn = function()
                                    return perCityHappinessEntries(function(_, c)
                                        return c:GetLocalHappiness()
                                    end)
                                end,
                            })
                        end
                        -- Wonder bonuses: empire-wide specialty bucket.
                        -- Per-city sub-rows show each city's
                        -- UnmoddedHappinessFromBuildings contribution; an
                        -- "Empire-wide" residual row catches the gap to the
                        -- header for sources that don't decompose per city
                        -- (BuildingClass-on-class synergies, the
                        -- happiness-per-X-policies wonder bonus). Without
                        -- the residual row the children sum to less than
                        -- the parent header for any player who owns those
                        -- wonders, with no row labeling the difference.
                        if wonderBonuses ~= 0 then
                            children[#children + 1] = BaseMenuItems.Group({
                                labelFn = function()
                                    return Text.format(
                                        "TXT_KEY_CIVVACCESS_EO_HAPPY_WONDER_BONUSES",
                                        EngineData.happinessFromBuildings(activePlayer())
                                    )
                                end,
                                cached = false,
                                tooltipFn = function()
                                    return Text.key("TXT_KEY_CIVVACCESS_EO_HAPPY_WONDER_BONUSES_TT")
                                end,
                                itemsFn = function()
                                    local pl = activePlayer()
                                    local rows = perCityHappinessEntries(function(_, c)
                                        return c:GetHappiness()
                                    end)
                                    local perCitySum = 0
                                    for c in pl:Cities() do
                                        perCitySum = perCitySum + c:GetHappiness()
                                    end
                                    local empireBonus = EngineData.happinessFromBuildings(pl) - perCitySum
                                    if empireBonus ~= 0 then
                                        rows[#rows + 1] = BaseMenuItems.Text({
                                            labelFn = function()
                                                local pl2 = activePlayer()
                                                local sum = 0
                                                for c in pl2:Cities() do
                                                    sum = sum + c:GetHappiness()
                                                end
                                                return Text.format(
                                                    "TXT_KEY_CIVVACCESS_EO_HAPPY_WONDER_BONUSES_EMPIRE",
                                                    EngineData.happinessFromBuildings(pl2) - sum
                                                )
                                            end,
                                        })
                                    end
                                    return rows
                                end,
                            })
                        end
                        -- Per-city bonuses: buildings/policies that grant a
                        -- flat happiness amount per city you own. Multiplied
                        -- by city count. Engine label: "Free Happiness Per
                        -- City". Engine attribute: HappinessPerCity.
                        if perCityBonuses ~= 0 then
                            children[#children + 1] = BaseMenuItems.Text({
                                labelFn = function()
                                    local p2 = activePlayer()
                                    return Text.format(
                                        "TXT_KEY_CIVVACCESS_EO_HAPPY_PERCITY_BONUSES",
                                        p2:GetExtraHappinessPerCity() * p2:GetNumCities()
                                    )
                                end,
                                tooltipFn = function()
                                    return Text.key("TXT_KEY_CIVVACCESS_EO_HAPPY_PERCITY_BONUSES_TT")
                                end,
                            })
                        end
                        if #children == 0 then
                            children[1] = BaseMenuItems.Text({
                                labelText = Text.key("TXT_KEY_CIVVACCESS_EO_GROUP_EMPTY"),
                            })
                        end
                        return children
                    end,
                })
                items[#items + 1] = BaseMenuItems.Group({
                    labelFn = function()
                        return Text.format(
                            "TXT_KEY_CIVVACCESS_EO_HAPPY_TRADE_ROUTES",
                            activePlayer():GetHappinessFromTradeRoutes()
                        )
                    end,
                    cached = false,
                    pediaName = "TXT_KEY_GOLD_TRADE_ROUTES_HEADING3_TITLE",
                    itemsFn = function()
                        return perCityHappinessEntries(function(player)
                            return player:GetHappinessPerTradeRoute() / 100
                        end, function(player, c)
                            return not c:IsCapital() and player:IsCapitalConnectedToCity(c)
                        end)
                    end,
                })
                items[#items + 1] = BaseMenuItems.Text({
                    labelFn = function()
                        return Text.format(
                            "TXT_KEY_CIVVACCESS_EO_HAPPY_CITY_STATES",
                            activePlayer():GetHappinessFromMinorCivs()
                        )
                    end,
                    pediaName = "TXT_KEY_CITYSTATE_HEADING1_TITLE",
                })
                items[#items + 1] = BaseMenuItems.Text({
                    labelFn = function()
                        return Text.format(
                            "TXT_KEY_CIVVACCESS_EO_HAPPY_POLICIES",
                            EngineData.happinessFromPolicies(activePlayer())
                        )
                    end,
                    pediaName = "TXT_KEY_SOCIALPOLICY_HEADING1_TITLE",
                })
                if not Game.IsOption(GameOptionTypes.GAMEOPTION_NO_RELIGION) then
                    items[#items + 1] = BaseMenuItems.Text({
                        labelFn = function()
                            return Text.format(
                                "TXT_KEY_CIVVACCESS_EO_HAPPY_RELIGION",
                                activePlayer():GetHappinessFromReligion()
                            )
                        end,
                        pediaName = "TXT_KEY_CONCEPT_RELIGION_FAITH_EARNING_DESCRIPTION",
                    })
                end
                if naturalWonders > 0 then
                    items[#items + 1] = BaseMenuItems.Text({
                        labelFn = function()
                            return Text.format(
                                "TXT_KEY_CIVVACCESS_EO_HAPPY_NATURAL_WONDERS",
                                activePlayer():GetHappinessFromNaturalWonders()
                            )
                        end,
                    })
                end
                if leagues ~= 0 then
                    items[#items + 1] = BaseMenuItems.Text({
                        labelFn = function()
                            return Text.format(
                                "TXT_KEY_CIVVACCESS_EO_HAPPY_WORLD_CONGRESS",
                                activePlayer():GetHappinessFromLeagues()
                            )
                        end,
                    })
                end
                items[#items + 1] = BaseMenuItems.Text({
                    labelFn = function()
                        return Text.format(
                            "TXT_KEY_CIVVACCESS_EO_HAPPY_DIFFICULTY",
                            difficultyHappiness(activePlayer())
                        )
                    end,
                })
                return items
            end,
        }),
        BaseMenuItems.Text({
            labelFn = unhappinessTotalLabel,
            pediaName = "TXT_KEY_HAPPINESS_HEADING1_TITLE",
        }),
        BaseMenuItems.Group({
            labelText = Text.key("TXT_KEY_CIVVACCESS_EO_GROUP_UNHAPPY_SOURCES"),
            cached = false,
            pediaName = "TXT_KEY_HAPPINESS_HEADING1_TITLE",
            itemsFn = function()
                local p = activePlayer()
                if EngineData.happinessSummary(p).mode == "approval" then
                    return vpUnhappySourceItems()
                end
                -- Counts upfront for visibility gating; row labelFns
                -- re-iterate via the helpers below so the displayed
                -- "{N} cities, {M} unhappiness" pair stays fresh against
                -- the live player state.
                local numOccupiedCities = countOccupiedCities(p)
                local occupiedPop = sumOccupiedPop(p)
                local publicOpinion = p:GetUnhappinessFromPublicOpinion()

                local items = {}
                -- Cities row. Speech format leads with the count + noun
                -- ("8 cities") so the listener can't mistake the count
                -- for the unhappiness amount; the second number is
                -- explicitly nouned ("unhappiness 8.5"). Tooltip carries
                -- engine's per-city base rate and any active modifiers.
                items[#items + 1] = BaseMenuItems.Text({
                    labelFn = function()
                        local pl = activePlayer()
                        local count = pl:GetNumCities() - countOccupiedCities(pl)
                        return Text.formatPlural(
                            "TXT_KEY_CIVVACCESS_EO_UNHAPPY_NUM_CITIES",
                            count,
                            count,
                            formatGoldT100(EngineData.unhappinessFromCityCount(pl))
                        )
                    end,
                    tooltipFn = citiesUnhappinessTooltip,
                })
                if numOccupiedCities > 0 then
                    items[#items + 1] = BaseMenuItems.Text({
                        labelFn = function()
                            local pl = activePlayer()
                            local count = countOccupiedCities(pl)
                            return Text.formatPlural(
                                "TXT_KEY_CIVVACCESS_EO_UNHAPPY_OCCUPIED_CITIES",
                                count,
                                count,
                                formatGoldT100(EngineData.unhappinessFromCapturedCityCount(pl))
                            )
                        end,
                        tooltipFn = occupiedCitiesUnhappinessTooltip,
                    })
                end
                items[#items + 1] = BaseMenuItems.Text({
                    labelFn = function()
                        local pl = activePlayer()
                        local count = pl:GetTotalPopulation() - sumOccupiedPop(pl)
                        return Text.formatPlural(
                            "TXT_KEY_CIVVACCESS_EO_UNHAPPY_POPULATION",
                            count,
                            count,
                            formatGoldT100(EngineData.unhappinessFromCityPopulation(pl))
                        )
                    end,
                    tooltipFn = citizensUnhappinessTooltip,
                })
                if occupiedPop > 0 then
                    items[#items + 1] = BaseMenuItems.Text({
                        labelFn = function()
                            local pl = activePlayer()
                            local count = sumOccupiedPop(pl)
                            return Text.formatPlural(
                                "TXT_KEY_CIVVACCESS_EO_UNHAPPY_OCCUPIED_POP",
                                count,
                                count,
                                formatGoldT100(pl:GetUnhappinessFromOccupiedCities())
                            )
                        end,
                        tooltipFn = occupiedCitizensUnhappinessTooltip,
                    })
                end
                if publicOpinion ~= 0 then
                    items[#items + 1] = BaseMenuItems.Text({
                        labelFn = function()
                            return Text.format(
                                "TXT_KEY_CIVVACCESS_EO_UNHAPPY_PUBLIC_OPINION",
                                activePlayer():GetUnhappinessFromPublicOpinion()
                            )
                        end,
                        pediaName = "TXT_KEY_SOCIALPOLICY_IDEOLOGY_HEADING3_TITLE",
                    })
                end
                items[#items + 1] = BaseMenuItems.Group({
                    labelText = Text.key("TXT_KEY_CIVVACCESS_EO_UNHAPPY_PER_CITY"),
                    cached = false,
                    itemsFn = function()
                        return perCityHappinessEntries(
                            function(pl, c)
                                return EngineData.unhappinessFromCity(pl, c) / 100
                            end,
                            nil,
                            function(_, c)
                                if c:IsOccupied() and not c:IsNoOccupiedUnhappiness() then
                                    return Text.key("TXT_KEY_CIVVACCESS_EO_OCCUPIED_FLAG")
                                end
                                return nil
                            end
                        )
                    end,
                })
                return items
            end,
        }),
    }
end

local function buildHappinessTab()
    return TabbedShell.menuTab({
        tabName = "TXT_KEY_CIVVACCESS_EO_TAB_HAPPINESS",
        menuSpec = {
            displayName = Text.key("TXT_KEY_CIVVACCESS_EO_TAB_HAPPINESS"),
            items = buildHappinessItems(),
        },
    })
end

-- ===== Resources tab ===================================================

-- Strategic vs luxury discriminator. The Used column reads "n/a" for any
-- resource that isn't strategic, since GetNumResourceUsed only ever
-- accrues against strategic consumption (units / buildings with a
-- ResourceQuantityRequirement) -- a luxury cell of "0 used" would
-- misrepresent the engine state by implying zero out of some total
-- when the row simply doesn't apply.
local function isStrategic(resourceID)
    return Game.GetResourceUsageType(resourceID) == ResourceUsageTypes.RESOURCEUSAGE_STRATEGIC
end

-- Bonus resources (Wheat, Cattle, Fish, etc.) are tile-yield helpers with
-- no trade or consumption mechanics, so they have nothing to surface in
-- any of the five columns. Excluding them matches the engine F2 panel.
local function isLuxOrStrategic(resourceID)
    return Game.GetResourceUsageType(resourceID) ~= ResourceUsageTypes.RESOURCEUSAGE_BONUS
end

-- Local production (raw on-map count, agnostic to trade and use). Mirrors
-- the engine F2 "Local Resources" formula in
-- Assets/DLC/Expansion2/UI/InGame/Popups/HappinessInfo.lua. The +Export
-- term reverses CvPlayer::getNumResourceTotal's unconditional -Export, so
-- the result is what the player's tiles actually produce post-strategic-mod.
local function resourceLocal(player, resourceID)
    return player:GetNumResourceTotal(resourceID, false) + player:GetResourceExport(resourceID)
end

-- Inclusion rule mirrors engine ResourceList.lua: list anything you own or
-- ship out. A captured strategic deal item shows up via Import; a pure
-- import-and-burn (importing iron and using it on units) shows up via
-- both Import and Used. The Used > 0 branch catches the rare case where
-- imports already netted to zero (treaties expired mid-turn) but the
-- engine has yet to release the unit's reservation -- without it the row
-- vanishes mid-turn even though the unit is still consuming the resource.
local function resourceHasAnyData(player, resourceID)
    if player:GetNumResourceTotal(resourceID, true) > 0 then
        return true
    end
    if player:GetResourceExport(resourceID) > 0 then
        return true
    end
    if isStrategic(resourceID) and player:GetNumResourceUsed(resourceID) > 0 then
        return true
    end
    return false
end

local function rebuildResourceRows()
    local p = activePlayer()
    if p == nil then
        return {}
    end
    local rows = {}
    for resource in GameInfo.Resources() do
        if isLuxOrStrategic(resource.ID) and resourceHasAnyData(p, resource.ID) then
            rows[#rows + 1] = resource
        end
    end
    -- Default order: strategics first, then luxuries, alphabetical within
    -- each group. Strategics are the more decision-critical type (running
    -- out of iron mid-war is a problem; running out of wine isn't), so
    -- they lead. Engine ResourceList.lua uses the same Strategic-then-
    -- Luxury grouping in its info-corner panel.
    table.sort(rows, function(a, b)
        local aStrategic = isStrategic(a.ID)
        local bStrategic = isStrategic(b.ID)
        if aStrategic ~= bStrategic then
            return aStrategic
        end
        return Text.key(a.Description) < Text.key(b.Description)
    end)
    return rows
end

local function resourceRowLabel(resource)
    return Text.key(resource.Description)
end

local function resourcePedia(resource)
    return Text.key(resource.Description)
end

-- Used cell: strategic-only. Sentinel -1 in the sortKey for non-strategics
-- pushes "n/a" rows to the bottom on descending sort (the natural intent
-- for "show me what I'm spending the most strategics on"); they cluster
-- at the top on ascending sort, which is fine since the user explicitly
-- asked for that direction.
local function buildResourceColumns()
    return {
        {
            name = "TXT_KEY_CIVVACCESS_EO_RES_AVAILABLE",
            getCell = function(r)
                return tostring(activePlayer():GetNumResourceAvailable(r.ID, true))
            end,
            sortKey = function(r)
                return activePlayer():GetNumResourceAvailable(r.ID, true)
            end,
            pediaName = resourcePedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_EO_RES_USED",
            getCell = function(r)
                if not isStrategic(r.ID) then
                    return Text.key("TXT_KEY_CIVVACCESS_EO_RES_NA")
                end
                return tostring(activePlayer():GetNumResourceUsed(r.ID))
            end,
            sortKey = function(r)
                if not isStrategic(r.ID) then
                    return -1
                end
                return activePlayer():GetNumResourceUsed(r.ID)
            end,
            pediaName = resourcePedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_EO_RES_LOCAL",
            getCell = function(r)
                return tostring(resourceLocal(activePlayer(), r.ID))
            end,
            sortKey = function(r)
                return resourceLocal(activePlayer(), r.ID)
            end,
            pediaName = resourcePedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_EO_RES_IMPORTED",
            getCell = function(r)
                return tostring(activePlayer():GetResourceImport(r.ID))
            end,
            sortKey = function(r)
                return activePlayer():GetResourceImport(r.ID)
            end,
            pediaName = resourcePedia,
        },
        -- GetResourceFromMinors reads m_paiResourceFromMinors, a separate
        -- engine bucket the F2 panel folds silently into Available. Surfacing
        -- it as its own column squares the math: Available + Used + Exported
        -- = Local + Imported + FromCityStates (+ Siphoned, which has no Lua
        -- binding and is the rare Carthage UA / Stealing-From-the-Motherland
        -- spy-mission residual).
        {
            name = "TXT_KEY_CIVVACCESS_EO_RES_FROM_CITY_STATES",
            getCell = function(r)
                return tostring(activePlayer():GetResourceFromMinors(r.ID))
            end,
            sortKey = function(r)
                return activePlayer():GetResourceFromMinors(r.ID)
            end,
            pediaName = resourcePedia,
        },
        {
            name = "TXT_KEY_CIVVACCESS_EO_RES_EXPORTED",
            getCell = function(r)
                return tostring(activePlayer():GetResourceExport(r.ID))
            end,
            sortKey = function(r)
                return activePlayer():GetResourceExport(r.ID)
            end,
            pediaName = resourcePedia,
        },
    }
end

local function buildResourcesTab()
    return BaseTable.create({
        tabName = "TXT_KEY_CIVVACCESS_EO_TAB_RESOURCES",
        columns = buildResourceColumns(),
        rebuildRows = rebuildResourceRows,
        rowKey = function(resource)
            return resource.Type
        end,
        rowLabel = resourceRowLabel,
    })
end

-- ===== Module exports for tests ========================================

EconomicOverviewAccess.formatSigned = formatSigned
EconomicOverviewAccess.formatGoldT100 = formatGoldT100
EconomicOverviewAccess.formatNumber = formatNumber
EconomicOverviewAccess.cityAnnotation = cityAnnotation
EconomicOverviewAccess.cityRowLabel = cityRowLabel
EconomicOverviewAccess.cityProductionPerTurn = cityProductionPerTurn
EconomicOverviewAccess.productionColumnCell = productionColumnCell
EconomicOverviewAccess.buildCityColumns = buildCityColumns
EconomicOverviewAccess.rebuildCityRows = rebuildCityRows
EconomicOverviewAccess.luxuryBaseSumAndCount = luxuryBaseSumAndCount
EconomicOverviewAccess.luxuryMiscResidual = luxuryMiscResidual
EconomicOverviewAccess.difficultyHappiness = difficultyHappiness
EconomicOverviewAccess.citiesUnhappinessTooltip = citiesUnhappinessTooltip
EconomicOverviewAccess.occupiedCitiesUnhappinessTooltip = occupiedCitiesUnhappinessTooltip
EconomicOverviewAccess.citizensUnhappinessTooltip = citizensUnhappinessTooltip
EconomicOverviewAccess.occupiedCitizensUnhappinessTooltip = occupiedCitizensUnhappinessTooltip
EconomicOverviewAccess.vpHappySourceItems = vpHappySourceItems
EconomicOverviewAccess.vpUnhappySourceItems = vpUnhappySourceItems
EconomicOverviewAccess.happinessTotalLabel = happinessTotalLabel
EconomicOverviewAccess.unhappinessTotalLabel = unhappinessTotalLabel
EconomicOverviewAccess.isStrategic = isStrategic
EconomicOverviewAccess.isLuxOrStrategic = isLuxOrStrategic
EconomicOverviewAccess.resourceLocal = resourceLocal
EconomicOverviewAccess.rebuildResourceRows = rebuildResourceRows
EconomicOverviewAccess.resourceRowLabel = resourceRowLabel
EconomicOverviewAccess.buildResourceColumns = buildResourceColumns

-- ===== Install =========================================================

-- Guarded so tests can dofile the wrapper to inspect helpers and column
-- specs without satisfying the full Context fixture. In-game ContextPtr is
-- a real userdata with these methods; the offline harness leaves it absent.
if type(ContextPtr) == "table" and type(ContextPtr.SetShowHideHandler) == "function" then
    TabbedShell.install(ContextPtr, {
        name = "EconomicOverview",
        displayName = Text.key("TXT_KEY_ECONOMIC_OVERVIEW"),
        tabs = {
            buildCitiesTab(),
            buildGoldTab(),
            buildHappinessTab(),
            buildResourcesTab(),
        },
        initialTabIndex = 1,
        priorInput = priorInput,
        priorShowHide = priorShowHide,
        -- Gold tab carries the conditional science-penalty row whose
        -- presence depends on net gold per turn. Items are built once at
        -- TabbedShell.menuTab time, so without this refresh the row's
        -- presence would freeze at install state and never reflect a
        -- between-turn flip from surplus to deficit (or back).
        -- Skipped when _initialized survived the hide (a Ctrl+I pedia round
        -- trip), which would otherwise collapse a drill-in to its group.
        onShow = function(handler)
            if m_goldTab ~= nil and not handler._initialized then
                m_goldTab.menu().setItems(buildGoldItems())
            end
        end,
    })
end
