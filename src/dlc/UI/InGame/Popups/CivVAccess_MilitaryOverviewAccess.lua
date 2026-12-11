-- MilitaryOverview accessibility (F3). Wraps the engine popup as a
-- two-tab TabbedShell with the supply readout served as the shell's
-- preamble (spoken between the screen title and the active tab name on
-- every open and on F1):
--
--   Units         BaseTable. One row per owned unit. Columns: Distance,
--                 Status, Moves left, Max moves, Hit points, Strength,
--                 Ranged, Adjacent enemies. The unit name lives on the row label
--                 rather than in a column so the user hears it once on
--                 row change instead of repeating it in a Name cell.
--
--                 Distance is the leftmost column and uses the same
--                 HexGeom formatter as the scanner ("3e", "2nw, 1ne");
--                 sortKey is the cube-distance so ascending sort puts
--                 nearest first. On the cursor's own hex the cell speaks
--                 SCANNER_HERE.
--
--                 Adjacent enemies counts visible enemy units on the
--                 unit's six neighbor tiles via the shared
--                 PlotComposers.countAdjacentEnemies predicate -- the
--                 same fogged-tile-gated count the cursor's adjacent-
--                 enemy warning speaks. Sort the column descending to
--                 lift the most-threatened units to the top.
--
--                 Opens sorted nearest-first on the Distance column; the
--                 user can cycle or clear that sort like any column. With
--                 the sort cleared, rows fall back to the engine's stack
--                 layout: military first, civilian second, alphabetical
--                 within each group. Selecting a row activates the unit (engine
--                 click semantics: re-center if already selected, else
--                 select), closes the popup, and -- only when the
--                 cursor-follows-selection setting is OFF -- jumps the
--                 hex cursor onto the unit's plot. With the setting ON,
--                 UnitControlSelection's own Cursor.jumpTo (fired off
--                 SerialEventUnitSelectionChanged) handles the move so
--                 a second jump here would warp twice.
--
--   Great People  BaseMenu. Order: Great General first, Great Admiral
--                 second (flat rows, player-scoped), then specialist
--                 subgroups in decision-priority order (Scientist,
--                 Engineer, Merchant), then the cultural specialists
--                 (Writer / Artist / Musician) in DB order. Each
--                 specialist subgroup holds per-city progress rows
--                 sorted by turns ascending; subgroups are skipped when
--                 no city has any progress for that type, mirroring
--                 GPList's section-hiding. Great Prophet is omitted --
--                 prophet progress is faith-gated, not GPP-gated, and
--                 lives on the Religion Overview screen.
--
-- Promotion availability rides on the row label so the user hears it
-- first when entering a row, regardless of which column they navigate
-- to.
--
-- Cross-Context concerns: the Popups Context is sandboxed separately
-- from the InGame Context Boot owns. HexGeom is included in this
-- wrapper directly (no PopupBoot inclusion); Cursor lives in the
-- WorldView Context only and is reached through
-- civvaccess_shared.modules.Cursor for both position queries and the
-- explicit cursor jump on row activation.

include("CivVAccess_PopupBoot")
-- Scanner-baseline strings for the Distance column's "here" cell.
-- PopupBoot only loads CivVAccess_InGameStrings_en_US; SCANNER_HERE
-- lives in CivVAccess_ScannerStrings_en_US and would otherwise be
-- spelled out as the bare key.
include("CivVAccess_ScannerStrings_en_US")
include("CivVAccess_TabbedShell")
include("CivVAccess_BaseTableCore")
include("CivVAccess_HexGeom")
-- Included only for PlotComposers.countAdjacentEnemies (Adjacent enemies
-- column). PlotComposers has no top-level executable code and no includes
-- of its own, so loading it here just defines the table; its plot-glance
-- composers are never called from this Context.
include("CivVAccess_PlotComposers")
-- Squad-membership column (squads feature only). SquadRoster.getName resolves a
-- squad number to its display name; it reads the cross-Context
-- civvaccess_shared.squadRoster the InGame Context hydrates, and has no top-level
-- side effects, so it's safe to load in this sandbox. Its default "Squad N" name
-- lives in CivVAccess_SquadStrings, which PopupBoot does not bundle.
include("CivVAccess_SquadRoster")
include("CivVAccess_SquadStrings_en_US")

local priorInput = InputHandler
local priorShowHide = ShowHideHandler

-- Forward-declared so the activate closure can call it before OnClose
-- (which we reach via the global the engine file defines) is evaluated
-- in the closure scope.
local activateUnit

-- Community Patch present? VP's panel adds an XP/level column, the garrison
-- city name, and the fortify strength modifier; vanilla's shows none of
-- these, so they are gated on the sanctioned CP-display probe.
local function isCP()
    return Game.IsCustomModOption ~= nil
end

-- ===== Cell formatters ================================================

-- MovesLeft / MaxMoves are 60ths; flooring would lose road / railroad
-- remainders ("1.5" for a 90/60 unit). Round to two decimal places to
-- absorb floating-point noise, then build the string from integer parts
-- so the decimal separator stays "." regardless of LC_NUMERIC. Mirrors
-- UnitSpeech.formatMoves; kept local to avoid a Context-wide include
-- just for one helper.
local function formatMoves(sixtieths)
    local hundredths = math.floor(sixtieths * 100 / GameDefines["MOVE_DENOMINATOR"] + 0.5)
    local whole = math.floor(hundredths / 100)
    local frac = hundredths - whole * 100
    if frac == 0 then
        return tostring(whole)
    end
    if frac % 10 == 0 then
        return tostring(whole) .. "." .. tostring(frac / 10)
    end
    return tostring(whole) .. "." .. tostring(frac)
end

-- Status column sort ranks. The status cell sorts by rank first and by
-- the localized status text within a rank, so an ascending sort lifts
-- the units still wanting orders to the top, groups the active-mission
-- states in the middle, and sinks the finished units to the bottom.
local STATUS_RANK_IDLE = "1"
local STATUS_RANK_ACTIVE = "5"
local STATUS_RANK_OUT_OF_MOVES = "9"

-- Localized status for a unit, plus its sort rank. The cascade mirrors
-- the engine's BuildUnitList priority order for the mission / activity
-- states; past that the engine hides the status cell, but an empty cell
-- in speech reads as a cut-off, so the no-mission case is split three
-- ways:
--   moving (N turns) -- a multi-turn move is queued; the count is the
--                       pathfinder ETA to the queued destination, dropped
--                       when it can't be priced (ComputePath fork binding
--                       absent, or an unreachable target).
--   out of moves  -- no moves left and nothing queued; done this turn.
--   idle          -- still has moves and no orders; awaiting the player.
-- A unit the player skipped with Space keeps its moves, so it reads as
-- idle -- still freely orderable, unlike an out-of-moves unit. The
-- "moving" split needs the GetMissionQueue fork binding; on a
-- -SkipEngine deploy that binding is absent and a travelling unit reads
-- as out of moves rather than crashing the row build. Both the build and
-- move turn counts use the shared "(N turns)" fragment
-- (TXT_KEY_CIVVACCESS_MO_GP_TURNS_N, the same key the Great People tab
-- uses for its per-city ETAs).
--
-- withTurns gates the turn-count suffix so the status sort key
-- (unitStatusSortKey) can take the cheap path: the column sorter calls
-- the key inside its comparator (O(n log n) calls), and the move case
-- runs the pathfinder, so the suffix is display-only. Dropping it from
-- the sort key also stops the band from sub-sorting lexically by digits
-- ("(10 turns)" before "(2 turns)").
local function unitStatusText(unit, withTurns)
    if unit:IsEmbarked() then
        return Text.key("TXT_KEY_UNIT_STATUS_EMBARKED"), STATUS_RANK_ACTIVE
    end
    if unit:IsGarrisoned() then
        local s = Text.key("TXT_KEY_MISSION_GARRISON")
        if isCP() then
            local gcity = unit:GetGarrisonedCity()
            if gcity ~= nil then
                s = s .. ", " .. gcity:GetName()
            end
        end
        return s, STATUS_RANK_ACTIVE
    end
    if unit:IsAutomated() then
        if unit:IsWork() then
            return Text.key("TXT_KEY_ACTION_AUTOMATE_BUILD"), STATUS_RANK_ACTIVE
        end
        return Text.key("TXT_KEY_ACTION_AUTOMATE_EXPLORE"), STATUS_RANK_ACTIVE
    end
    local activityType = unit:GetActivityType()
    if activityType == ActivityTypes.ACTIVITY_HEAL then
        return Text.key("TXT_KEY_MISSION_HEAL"), STATUS_RANK_ACTIVE
    end
    -- Fortify strength bonus, appended to the alert / fortified states under
    -- CP (vanilla's panel does not show it). 0 while the bonus ramps up.
    local function withFortify(base)
        if isCP() then
            local fm = unit:FortifyModifier()
            if fm > 0 then
                return base .. ", " .. Text.format("TXT_KEY_CIVVACCESS_MO_FORTIFY_MOD", fm)
            end
        end
        return base
    end
    if activityType == ActivityTypes.ACTIVITY_SENTRY then
        return withFortify(Text.key("TXT_KEY_MISSION_ALERT")), STATUS_RANK_ACTIVE
    end
    if unit:GetFortifyTurns() > 0 then
        return withFortify(Text.key("TXT_KEY_UNIT_STATUS_FORTIFIED")), STATUS_RANK_ACTIVE
    end
    if activityType == ActivityTypes.ACTIVITY_SLEEP then
        return Text.key("TXT_KEY_MISSION_SLEEP"), STATUS_RANK_ACTIVE
    end
    local buildType = unit:GetBuildType()
    if buildType ~= -1 then
        local build = GameInfo.Builds[buildType]
        local str = Text.key(build.Description)
        if withTurns then
            -- +1 matches UnitSpeech.activeBuildInfo (and UnitPanel.lua) so a
            -- build finishing at end-of-turn reads as 1, not 0, and the F3
            -- cell agrees with the count the cursor speaks for the same unit.
            local turnsLeft = unit:GetPlot():GetBuildTurnsLeft(buildType, Game.GetActivePlayer(), 0, 0)
            if turnsLeft < 4000 then
                str = str
                    .. " ("
                    .. Text.formatPlural("TXT_KEY_CIVVACCESS_MO_GP_TURNS_N", turnsLeft + 1, turnsLeft + 1)
                    .. ")"
            end
        end
        return str, STATUS_RANK_ACTIVE
    end
    if #civvaccess_shared.modules.EngineData.missionQueue(unit) > 0 then
        local str = Text.key("TXT_KEY_CIVVACCESS_MO_STATUS_MOVING")
        if withTurns then
            local Waypoints = civvaccess_shared.modules.Waypoints
            local turns = Waypoints and Waypoints.queueTurns(unit)
            if turns ~= nil and turns > 0 then
                str = str .. " (" .. Text.formatPlural("TXT_KEY_CIVVACCESS_MO_GP_TURNS_N", turns, turns) .. ")"
            end
        end
        return str, STATUS_RANK_ACTIVE
    end
    if unit:MovesLeft() == 0 then
        return Text.key("TXT_KEY_CIVVACCESS_UNIT_OUT_OF_MOVES"), STATUS_RANK_OUT_OF_MOVES
    end
    return Text.key("TXT_KEY_CIVVACCESS_MO_STATUS_IDLE"), STATUS_RANK_IDLE
end

-- Status sort key: rank digit, then the localized status text, then the
-- zero-padded unit ID. Rank fixes the band order, the text sub-sorts
-- within a band, and the ID makes same-status ties deterministic --
-- the same unit-ID tiebreak the engine F3's own SortFunction uses.
local function unitStatusSortKey(unit)
    local text, rank = unitStatusText(unit, false)
    return rank .. text .. string.format("%05d", unit:GetID())
end

-- displayName uses the no-civ form -- the list is the active player's
-- own units, so a "Roman" prefix on every row would just be noise.
-- Named units (rename via Alt+N, plus great-general name-pool entries)
-- wrap the type in parens after the personal name to match
-- UnitSpeech.unitName's shape elsewhere in the mod.
local function unitDisplayName(unit)
    local typeName = Text.key(unit:GetNameKey())
    if unit:HasName() then
        local personal = Text.key(unit:GetNameNoDesc())
        if typeName == "" then
            return personal
        end
        return personal .. " (" .. typeName .. ")"
    end
    return typeName
end

local function unitPediaName(unit)
    local info = GameInfo.Units[unit:GetUnitType()]
    if info == nil then
        return nil
    end
    return Text.key(info.Description)
end

local function isMilitary(unit)
    return unit:GetUnitCombatType() ~= -1 or unit:CanNuke()
end

-- Cursor module accessor. Cursor lives in the WorldView Context only;
-- the Popups Context reaches it through the cross-Context module
-- registry that Boot publishes (CLAUDE.md: civvaccess_shared.modules
-- holds the published refs). Returns nil during the brief pre-Boot
-- window where the registry isn't populated yet (the popup can't open
-- before in-game boot, so this is purely defensive).
local function cursorModule()
    return civvaccess_shared.modules and civvaccess_shared.modules.Cursor
end

-- Live cursor query with a (0, 0) fallback. The popup only opens
-- in-game so the registry should always be populated; the fallback
-- matches ScannerNav's pattern and keeps the distance column readable
-- if something goes wrong upstream.
local function cursorXY()
    local Cursor = cursorModule()
    if Cursor == nil then
        Log.warn("MilitaryOverview: Cursor module not published; using (0, 0) as distance origin")
        return 0, 0
    end
    local cx, cy = Cursor.position()
    if cx == nil then
        Log.warn("MilitaryOverview: cursor not initialised; using (0, 0) as distance origin")
        return 0, 0
    end
    return cx, cy
end

-- Strength / ranged cells render the integer or "0" -- the engine uses
-- "-" in the visual UI but a screen reader announces that as "dash"
-- which reads as a deletion glyph rather than "no combat strength".
local function combatNumberCell(n)
    return tostring(n)
end

-- Count of visible enemy units on the unit's six neighbor tiles. Shares
-- the predicate with the cursor's adjacent-enemy warning: each neighbor
-- is gated on IsVisible so an enemy on a fogged tile never leaks into the
-- count.
local function adjacentEnemyCount(unit)
    return PlotComposers.countAdjacentEnemies(unit:GetPlot(), Game.GetActiveTeam(), Game.IsDebugMode())
end

-- ===== Row label ======================================================

-- The row label is what BaseTable speaks when the cursor enters a new
-- row. Promotion availability rides here so the user hears it once per
-- row regardless of which column they navigate to, matching the engine
-- panel's row-anchored promotion indicator.
local function unitRowLabel(unit)
    local name = unitDisplayName(unit)
    if EngineData.unitPromotionReady(unit) then
        return name .. ", " .. Text.key("TXT_KEY_CIVVACCESS_UNIT_PROMOTION_AVAILABLE")
    end
    return name
end

-- ===== Default row order ==============================================

-- Military first, civilian second, alphabetical within each group.
-- Mirrors the engine's two-stack layout (MilitaryStack above,
-- CivilianSeparator, CivilianStack below) under the default eName sort.
-- This order is the fallback the user sees only after clearing the
-- default Distance sort: BaseTable preserves rebuildRows order when no
-- sort column is active, and the units tab opens with the Distance
-- column sorted ascending (see buildUnitsTab's defaultSort). Once any
-- sort column is active the table sorts globally and the two groups
-- merge, the standard mod-wide BaseTable behavior.
local function rebuildUnitRows()
    local p = Players[Game.GetActivePlayer()]
    if p == nil then
        return {}
    end
    local rows = {}
    for unit in p:Units() do
        rows[#rows + 1] = unit
    end
    table.sort(rows, function(a, b)
        local aMil = isMilitary(a)
        local bMil = isMilitary(b)
        if aMil ~= bMil then
            return aMil
        end
        return Locale.Compare(unitDisplayName(a), unitDisplayName(b)) == -1
    end)
    return rows
end

-- ===== Activation =====================================================

-- Select-or-recenter plus the cursor-follows-selection-gated jump live in
-- UnitControlSelection.selectAndReveal, shared with the unit-bookmark jump
-- so both behave identically. Reached through the published module registry
-- because Cursor / UnitControl live in the WorldView Context, not this
-- popup's. Close the popup regardless so a (pre-Boot) missing registry
-- can't strand the screen open; the impossible miss is logged, not swallowed.
function activateUnit(unit)
    local UnitControl = civvaccess_shared.modules and civvaccess_shared.modules.UnitControl
    if UnitControl ~= nil then
        UnitControl.selectAndReveal(unit)
    else
        Log.warn("MilitaryOverview: UnitControl module not published; cannot select unit on row activation")
    end
    OnClose()
end

-- ===== Units tab ======================================================

local function buildUnitColumns()
    local function distanceCell(unit)
        local cx, cy = cursorXY()
        local ux, uy = unit:GetX(), unit:GetY()
        if cx == ux and cy == uy then
            return Text.key("TXT_KEY_CIVVACCESS_SCANNER_HERE")
        end
        return HexGeom.directionString(cx, cy, ux, uy)
    end
    local function distanceSort(unit)
        local cx, cy = cursorXY()
        return HexGeom.cubeDistance(cx, cy, unit:GetX(), unit:GetY())
    end
    local cols = {
        {
            name = "TXT_KEY_CIVVACCESS_MO_COL_DISTANCE",
            getCell = distanceCell,
            sortKey = distanceSort,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        },
        {
            name = "TXT_KEY_STATUS",
            getCell = function(unit)
                return (unitStatusText(unit, true))
            end,
            sortKey = unitStatusSortKey,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        },
        {
            name = "TXT_KEY_CIVVACCESS_MO_SORT_MODE_MOVEMENT",
            getCell = function(unit)
                return formatMoves(unit:MovesLeft())
            end,
            sortKey = function(unit)
                return unit:MovesLeft()
            end,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        },
        {
            name = "TXT_KEY_CIVVACCESS_MO_SORT_MODE_MAX_MOVES",
            getCell = function(unit)
                return formatMoves(unit:MaxMoves())
            end,
            sortKey = function(unit)
                return unit:MaxMoves()
            end,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        },
        {
            -- Cell reuses the cursor's hp-fraction shape (UnitSpeech
            -- hpFraction) so the column sounds like HP everywhere else.
            -- Full-health units still show the fraction -- an empty cell
            -- in speech reads as a cut-off. Sort key is the cur/max ratio,
            -- not raw current HP: CP promotions can raise max HP, and a
            -- 100/150 unit is more wounded than an 80/80 one. Ascending
            -- sort lifts the most-wounded units to the top.
            name = "TXT_KEY_COMBAT_HITPOINTS_HEADING3_TITLE",
            getCell = function(unit)
                return Text.format(
                    "TXT_KEY_CIVVACCESS_UNIT_HP_FRACTION",
                    unit:GetCurrHitPoints(),
                    unit:GetMaxHitPoints()
                )
            end,
            sortKey = function(unit)
                return unit:GetCurrHitPoints() / unit:GetMaxHitPoints()
            end,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        },
        {
            name = "TXT_KEY_CIVVACCESS_MO_SORT_MODE_STRENGTH",
            getCell = function(unit)
                return combatNumberCell(unit:GetBaseCombatStrength())
            end,
            sortKey = function(unit)
                return unit:GetBaseCombatStrength()
            end,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        },
        {
            name = "TXT_KEY_CIVVACCESS_MO_SORT_MODE_RANGED",
            getCell = function(unit)
                return combatNumberCell(unit:GetBaseRangedCombatStrength())
            end,
            sortKey = function(unit)
                return unit:GetBaseRangedCombatStrength()
            end,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        },
        {
            name = "TXT_KEY_CIVVACCESS_MO_COL_ENEMIES_ADJACENT",
            getCell = function(unit)
                return tostring(adjacentEnemyCount(unit))
            end,
            sortKey = adjacentEnemyCount,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        },
    }
    -- Experience / level (Community Patch's panel shows it; vanilla's does
    -- not). Sorts by raw experience.
    if isCP() then
        cols[#cols + 1] = {
            name = "TXT_KEY_CIVVACCESS_MO_COL_XP",
            getCell = function(unit)
                return Text.format("TXT_KEY_CIVVACCESS_MO_XP_CELL", unit:GetExperience(), unit:GetLevel())
            end,
            sortKey = function(unit)
                return unit:GetExperience()
            end,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        }
    end
    -- Squad membership (squads feature only -- CP-DLL / VP with the SQUADS
    -- option). The cell speaks the squad name, or "none" for an unassigned unit;
    -- the column header already marks the column, so the cell doesn't repeat it.
    -- Sort key is the squad number so an ascending sort groups squadmates, with
    -- unassigned units (number < 0, keyed to +inf) sinking to the bottom.
    if EngineData.squadsAvailable() then
        cols[#cols + 1] = {
            name = "TXT_KEY_CIVVACCESS_MO_COL_SQUAD",
            getCell = function(unit)
                local num = EngineData.squadNumber(unit)
                if num < 0 then
                    return Text.key("TXT_KEY_CIVVACCESS_MO_SQUAD_NONE")
                end
                return SquadRoster.getName(num)
            end,
            sortKey = function(unit)
                local num = EngineData.squadNumber(unit)
                if num < 0 then
                    return math.huge
                end
                return num
            end,
            enterAction = activateUnit,
            pediaName = unitPediaName,
        }
    end
    return cols
end

local function buildUnitsTab()
    return BaseTable.create({
        tabName = "TXT_KEY_CIVVACCESS_MO_TAB_UNITS",
        columns = buildUnitColumns(),
        rebuildRows = rebuildUnitRows,
        rowLabel = unitRowLabel,
        -- Units die, upgrade, or get built while the table is open.
        rowKey = function(unit)
            return unit:GetID()
        end,
        -- Open sorted nearest-first on the Distance column (index 1). The
        -- header reports the active sort and Enter cycles it onward; the
        -- military / civilian rebuildRows order shows only once the user
        -- clears the sort.
        defaultSort = { column = 1, ascending = true },
    })
end

-- ===== Great People tab ===============================================

-- Per-turn GPP gain for a (city, specialist) pair. Verbatim port of
-- GPList.lua's getRateOfChange (Assets/DLC/Expansion2/UI/InGame/GPList.lua,
-- lines 254-305): base specialist count + per-type buildings, multiplied
-- by player / city / golden-age / per-type modifiers. The per-type
-- modifier branch reaches into player methods that only exist in BNW
-- (GetGreatWriterRateModifier, GetGoldenAgeGreatArtistRateModifier,
-- etc.); BNW is a hard requirement of this mod, so they're guaranteed
-- present.
local function gpRateOfChange(city, specialistInfo, player)
    local iCount = city:GetSpecialistCount(specialistInfo.ID)
    local iGPPChange = specialistInfo.GreatPeopleRateChange * iCount * 100
    for building in GameInfo.Buildings({ SpecialistType = specialistInfo.Type }) do
        if city:IsHasBuilding(building.ID) then
            iGPPChange = iGPPChange + building.GreatPeopleRateChange * 100
        end
    end
    if iGPPChange <= 0 then
        return 0
    end

    local iPlayerMod = player:GetGreatPeopleRateModifier()
    local iCityMod = city:GetGreatPeopleRateModifier()
    local iGoldenAgeMod = 0
    local bGoldenAge = (player:GetGoldenAgeTurns() > 0)

    local unitClassName = specialistInfo.GreatPeopleUnitClass
    if unitClassName == "UNITCLASS_WRITER" then
        iPlayerMod = iPlayerMod + player:GetGreatWriterRateModifier()
        if bGoldenAge and player:GetGoldenAgeGreatWriterRateModifier() > 0 then
            iGoldenAgeMod = iGoldenAgeMod + player:GetGoldenAgeGreatWriterRateModifier()
        end
    elseif unitClassName == "UNITCLASS_ARTIST" then
        iPlayerMod = iPlayerMod + player:GetGreatArtistRateModifier()
        if bGoldenAge and player:GetGoldenAgeGreatArtistRateModifier() > 0 then
            iGoldenAgeMod = iGoldenAgeMod + player:GetGoldenAgeGreatArtistRateModifier()
        end
    elseif unitClassName == "UNITCLASS_MUSICIAN" then
        iPlayerMod = iPlayerMod + player:GetGreatMusicianRateModifier()
        if bGoldenAge and player:GetGoldenAgeGreatMusicianRateModifier() > 0 then
            iGoldenAgeMod = iGoldenAgeMod + player:GetGoldenAgeGreatMusicianRateModifier()
        end
    elseif unitClassName == "UNITCLASS_SCIENTIST" then
        iPlayerMod = iPlayerMod + player:GetGreatScientistRateModifier()
    elseif unitClassName == "UNITCLASS_MERCHANT" then
        iPlayerMod = iPlayerMod + player:GetGreatMerchantRateModifier()
    elseif unitClassName == "UNITCLASS_ENGINEER" then
        iPlayerMod = iPlayerMod + player:GetGreatEngineerRateModifier()
    end

    local iMod = iPlayerMod + iCityMod + iGoldenAgeMod
    iGPPChange = (iGPPChange * (100 + iMod)) / 100
    return math.floor(iGPPChange / 100)
end

-- Per-(city, specialist) row for a specialist subgroup. Sorted by turns
-- ascending: imminent (rate >= remaining) sorts first, finite turns
-- next, rate-zero last (treated as +infinity).
local function buildSpecialistCityRow(specialistInfo, unitClass, city, player)
    local iProgress = city:GetSpecialistGreatPersonProgress(specialistInfo.ID)
    local iThreshold = city:GetSpecialistUpgradeThreshold(unitClass.ID)
    local iRate = gpRateOfChange(city, specialistInfo, player)
    local cityName = Text.key(city:GetNameKey())

    local labelText
    local sortTurns
    if iRate <= 0 then
        sortTurns = math.huge
        labelText = Text.format("TXT_KEY_CIVVACCESS_MO_GP_CITY_NO_PROGRESS", cityName, iProgress, iThreshold)
    else
        local turns
        if (iThreshold - iProgress) <= iRate then
            turns = 1
        else
            turns = math.floor((iThreshold - iProgress) / iRate) + 1
        end
        sortTurns = turns
        local turnsText
        if turns == 1 then
            turnsText = Text.key("TXT_KEY_CIVVACCESS_MO_GP_TURNS_NEXT")
        else
            turnsText = Text.formatPlural("TXT_KEY_CIVVACCESS_MO_GP_TURNS_N", turns, turns)
        end
        labelText = Text.format("TXT_KEY_CIVVACCESS_MO_GP_CITY_ROW", cityName, turnsText, iProgress, iThreshold, iRate)
    end
    return {
        labelText = labelText,
        sortTurns = sortTurns,
        cityID = city:GetID(),
    }
end

-- Subgroup for one specialist type. Returns nil when no city in the
-- player's empire has nonzero progress for this specialist -- mirrors
-- GPList's section-hiding so the user never lands on an empty subgroup.
local function buildSpecialistGroup(specialistInfo)
    local unitClassName = specialistInfo.GreatPeopleUnitClass
    if unitClassName == nil then
        return nil
    end
    local unitClass = GameInfo.UnitClasses[unitClassName]
    if unitClass == nil then
        return nil
    end
    local player = Players[Game.GetActivePlayer()]
    local entries = {}
    for city in player:Cities() do
        if city:GetSpecialistGreatPersonProgress(specialistInfo.ID) > 0 then
            entries[#entries + 1] = buildSpecialistCityRow(specialistInfo, unitClass, city, player)
        end
    end
    if #entries == 0 then
        return nil
    end
    table.sort(entries, function(a, b)
        if a.sortTurns ~= b.sortTurns then
            return a.sortTurns < b.sortTurns
        end
        return a.cityID < b.cityID
    end)
    local items = {}
    for i, entry in ipairs(entries) do
        items[i] = BaseMenuItems.Text({
            labelText = entry.labelText,
            pediaName = unitClass.Description,
        })
    end
    return BaseMenuItems.Group({
        labelText = Text.key(unitClass.Description),
        pediaName = unitClass.Description,
        items = items,
    })
end

-- GP meter readout: numerator / denominator phrased as "X of Y xp".
-- Tooltip (TXT_KEY_MO_GENERAL_TT / _ADMIRAL_TT) supplies the progress
-- fraction as part of its body, but the numerator and denominator are
-- the specific information carriers; reading the full tooltip would
-- pad with the same explanatory prose every time.
local function gpProgressWidget(labelKey, currentFn, thresholdFn, pediaName)
    return BaseMenuItems.Text({
        labelFn = function()
            local p = Players[Game.GetActivePlayer()]
            return Text.format("TXT_KEY_CIVVACCESS_MO_GP_PROGRESS", Text.key(labelKey), currentFn(p), thresholdFn(p))
        end,
        pediaName = pediaName,
    })
end

-- Specialist subgroup rank. Lower comes first. Anything not listed gets
-- the trailing rank (cultural specialists -- Writer / Artist / Musician
-- -- fall here). DB ID breaks ties so cultural-pair ordering stays
-- deterministic across runs.
local SPECIALIST_RANK = {
    UNITCLASS_SCIENTIST = 1,
    UNITCLASS_ENGINEER = 2,
    UNITCLASS_MERCHANT = 3,
}
local SPECIALIST_RANK_DEFAULT = 99

local function specialistRank(specialistInfo)
    return SPECIALIST_RANK[specialistInfo.GreatPeopleUnitClass] or SPECIALIST_RANK_DEFAULT
end

local function buildGreatPeopleItems()
    local items = {}
    -- GG / GA at the top. Land-vs-naval war progress is the most
    -- decision-critical of the great-people streams (combat XP either
    -- accumulates from active fighting or doesn't), so it leads.
    items[#items + 1] = gpProgressWidget("TXT_KEY_CITYVIEW_GG_PROGRGRESS", function(p)
        return p:GetCombatExperience()
    end, function(p)
        return p:GreatGeneralThreshold()
    end, "TXT_KEY_UNIT_GREAT_GENERAL")
    items[#items + 1] = gpProgressWidget("TXT_KEY_MO_GA_PROGRESS", function(p)
        return p:GetNavalCombatExperience()
    end, function(p)
        return p:GreatAdmiralThreshold()
    end, "TXT_KEY_UNIT_GREAT_ADMIRAL")
    -- Specialist subgroups in priority order. Collect first then sort
    -- so the iteration order of GameInfo.Specialists doesn't leak
    -- through.
    local specialists = {}
    for s in GameInfo.Specialists() do
        if s.GreatPeopleUnitClass ~= nil then
            specialists[#specialists + 1] = s
        end
    end
    table.sort(specialists, function(a, b)
        local ra = specialistRank(a)
        local rb = specialistRank(b)
        if ra ~= rb then
            return ra < rb
        end
        return a.ID < b.ID
    end)
    for _, s in ipairs(specialists) do
        local group = buildSpecialistGroup(s)
        if group ~= nil then
            items[#items + 1] = group
        end
    end
    return items
end

-- Hoisted so install's onShow refreshes the items each open. Subgroup
-- visibility depends on per-city progress, which can change between
-- opens (a city accrued enough Writer GPP to appear, or the previous
-- specialist resolved into a great person and the subgroup empties).
-- Without the refresh the items would freeze at first-build state.
local m_greatPeopleTab

local function buildGreatPeopleTab()
    m_greatPeopleTab = TabbedShell.menuTab({
        tabName = "TXT_KEY_CIVVACCESS_MO_TAB_GREAT_PEOPLE",
        menuSpec = {
            displayName = Text.key("TXT_KEY_CIVVACCESS_MO_TAB_GREAT_PEOPLE"),
            items = buildGreatPeopleItems(),
        },
    })
    return m_greatPeopleTab
end

-- ===== Supply preamble ================================================

-- Sole shell preamble: a one-line use/cap fraction. Same format whether
-- the player is over cap (use > cap) or under -- the fraction conveys
-- both the absolute count and the deficit-or-headroom on its own; over
-- cap shows e.g. "Supply: 25/20" which reads as obviously over. The
-- production-penalty percent and the per-source breakdown (base /
-- cities / population) the sighted screen shows are dropped in favour
-- of brevity here.
--
-- Dropped entirely when the engine has no supply limit (LekMod removes it
-- in data, so the cap reads ~100000 and the fraction is meaningless). The
-- seam reports this so the line falls away rather than speaking a six-digit
-- cap; the shell then opens straight on the active tab with no preamble.
local function supplyPreamble()
    local p = Players[Game.GetActivePlayer()]
    if p == nil then
        return nil
    end
    if not EngineData.supplyLimited() then
        return nil
    end
    return Text.format("TXT_KEY_CIVVACCESS_MO_SUPPLY_BRIEF", EngineData.supplyUsed(p), p:GetNumUnitsSupplied())
end

-- ===== Install ========================================================

TabbedShell.install(ContextPtr, {
    name = "MilitaryOverview",
    displayName = Text.key("TXT_KEY_MILITARY_OVERVIEW"),
    preamble = supplyPreamble,
    tabs = {
        buildUnitsTab(),
        buildGreatPeopleTab(),
    },
    initialTabIndex = 1,
    priorInput = priorInput,
    priorShowHide = priorShowHide,
    -- Refresh GP items each open so subgroups reflect current per-city
    -- progress (sub-list visibility hinges on >0 progress; a great-
    -- person resolution between opens can empty out a subgroup).
    -- _initialized survives the hide only on a Ctrl+I pedia round trip;
    -- rebuilding then would collapse a drill-in to the specialist heading.
    onShow = function(handler)
        if m_greatPeopleTab ~= nil and not handler._initialized then
            m_greatPeopleTab.menu().setItems(buildGreatPeopleItems())
        end
    end,
})
