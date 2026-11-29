-- Vox Populi's move-and-act orders. Its WorldView body gives Ctrl + right-
-- click a move followed by one order the unit carries out on arrival
-- (MovementRButtonUp, the "QoL key+click combinations" branch). The move
-- target picker offers the same on Ctrl+Enter (UnitTargetMode).
--
-- followUp mirrors that branch's precedence and orders: a unit that can
-- attack goes on alert; an archaeologist digs; a worker repairs a pillaged
-- tile or builds the improvement its resource needs; a missionary spreads
-- religion; an inquisitor removes heresy; a diplomatic unit conducts its
-- mission; a great person builds its special improvement. Where the body
-- would send an order the engine can only drop (no build for the tile, a
-- great person with no improvement), followUp returns a reason instead, so
-- the key never moves the unit while silently skipping the act.
--
-- The branch exists only in the VP WorldView body. Its local build
-- constants are out of reach, so the build ids are read from GameInfoTypes
-- by the same names. available() keys on getOrderedAircraft, a global that
-- body defines and no other engine's does.

MoveAndAct = {}

function MoveAndAct.available()
    return type(getOrderedAircraft) == "function"
end

local function missionLabel(missionType)
    local row = GameInfo.Missions[missionType]
    return row ~= nil and Text.key(row.Description) or missionType
end

local function buildLabel(build)
    local row = GameInfo.Builds[build]
    return row ~= nil and Text.key(row.Description) or tostring(build)
end

local function plotOrder(missionType, plot)
    return {
        mission = GameInfoTypes[missionType],
        data1 = plot:GetX(),
        data2 = plot:GetY(),
        label = missionLabel(missionType),
    }
end

-- The body's MISSION_BUILD push carries the build and the unit id. The
-- build is checked against the target tile up front, the same test the
-- body applies to the archaeologist's dig.
local function buildOrder(unit, plot, build)
    if build == nil or build < 0 then
        return nil, Text.key("TXT_KEY_CIVVACCESS_UNIT_MOVE_ACT_NONE")
    end
    if not unit:CanBuild(plot, build) then
        return nil, Text.format("TXT_KEY_CIVVACCESS_UNIT_MOVE_ACT_CANNOT_BUILD", buildLabel(build))
    end
    return {
        mission = GameInfoTypes.MISSION_BUILD,
        data1 = build,
        data2 = unit:GetID(),
        label = buildLabel(build),
    }
end

-- Great person class -> its special improvement, as the body maps them.
local GREAT_PERSON_BUILDS = {
    UNITCLASS_ENGINEER = "BUILD_MANUFACTORY",
    UNITCLASS_SCIENTIST = "BUILD_ACADEMY",
    UNITCLASS_PROPHET = "BUILD_HOLY_SITE",
    UNITCLASS_GREAT_GENERAL = "BUILD_CITADEL",
    UNITCLASS_MERCHANT = "BUILD_CUSTOMS_HOUSE",
    UNITCLASS_GREAT_DIPLOMAT = "BUILD_EMBASSY",
}

local function isClass(unitClass, className)
    local id = GameInfoTypes[className]
    return id ~= nil and unitClass == id
end

-- The order `unit` would carry out on reaching `plot`, as { mission, data1,
-- data2, label }, or nil and the reason there is none.
function MoveAndAct.followUp(unit, plot)
    local unitClass = unit:GetUnitClassType()
    if unit:IsCanAttack() then
        return plotOrder("MISSION_ALERT", plot)
    end
    local dig = GameInfoTypes.BUILD_ARCHAEOLOGY_DIG
    if isClass(unitClass, "UNITCLASS_ARCHAEOLOGIST") and dig ~= nil and unit:CanBuild(plot, dig) then
        return buildOrder(unit, plot, dig)
    end
    if isClass(unitClass, "UNITCLASS_WORKER") or isClass(unitClass, "UNITCLASS_WORKBOAT") then
        local build
        if plot:IsImprovementPillaged() or plot:IsRoutePillaged() then
            build = GameInfoTypes.BUILD_REPAIR
        elseif plot:GetResourceType(Game.GetActiveTeam()) ~= -1 then
            build = plot:GetBuildTypeNeededToImproveResource()
        end
        return buildOrder(unit, plot, build)
    end
    if isClass(unitClass, "UNITCLASS_MISSIONARY") then
        return plotOrder("MISSION_SPREAD_RELIGION", plot)
    end
    if isClass(unitClass, "UNITCLASS_INQUISITOR") then
        return plotOrder("MISSION_REMOVE_HERESY", plot)
    end
    local diplomacy = GameInfoTypes.UNITCOMBAT_DIPLOMACY
    if diplomacy ~= nil and unit:GetUnitCombatType() == diplomacy then
        return plotOrder("MISSION_TRADE", plot)
    end
    if unit:IsGreatPerson() then
        local buildName
        for className, name in pairs(GREAT_PERSON_BUILDS) do
            if isClass(unitClass, className) then
                buildName = name
            end
        end
        if buildName == "BUILD_CITADEL" and unit:GetUnitType() == GameInfoTypes.UNIT_MONGOLIAN_KHAN then
            buildName = "BUILD_ORDO"
        end
        if buildName ~= nil then
            return buildOrder(unit, plot, GameInfoTypes[buildName])
        end
    end
    return nil, Text.key("TXT_KEY_CIVVACCESS_UNIT_MOVE_ACT_NONE")
end

-- Push the follow-up behind the move just sent, appended to the mission
-- queue as the body does, so it runs once the move completes.
function MoveAndAct.push(order)
    Game.SelectionListGameNetMessage(
        GameMessageTypes.GAMEMESSAGE_PUSH_MISSION,
        order.mission,
        order.data1,
        order.data2,
        0,
        false,
        true
    )
end
