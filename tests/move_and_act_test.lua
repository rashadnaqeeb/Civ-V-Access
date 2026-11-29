-- MoveAndAct tests: the on-arrival order the move picker's Ctrl+Enter sends
-- after the move, mirroring Vox Populi's Ctrl + right-click. A wrong order
-- is silent until the unit arrives and does the wrong thing (or nothing), so
-- each unit kind's order and each refusal is pinned here.

local T = require("support")
local M = {}

local IDS = {
    MISSION_ALERT = 1,
    MISSION_SPREAD_RELIGION = 2,
    MISSION_REMOVE_HERESY = 3,
    MISSION_TRADE = 4,
    MISSION_BUILD = 5,
    UNITCLASS_WORKER = 10,
    UNITCLASS_ARCHAEOLOGIST = 11,
    UNITCLASS_MISSIONARY = 12,
    UNITCLASS_INQUISITOR = 13,
    UNITCLASS_GREAT_GENERAL = 14,
    UNITCLASS_ARTIST = 15,
    UNITCOMBAT_DIPLOMACY = 20,
    UNIT_MONGOLIAN_KHAN = 30,
    BUILD_REPAIR = 40,
    BUILD_MINE = 41,
    BUILD_ARCHAEOLOGY_DIG = 42,
    BUILD_CITADEL = 43,
    BUILD_ORDO = 44,
}

local function setup()
    dofile("src/dlc/UI/Shared/CivVAccess_TextFilter.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_Text.lua")
    T.installLocaleStrings({
        TXT_KEY_MISSION_ALERT = "Alert",
        TXT_KEY_MISSION_SPREAD_RELIGION = "Spread Religion",
        TXT_KEY_BUILD_REPAIR = "Repair",
        TXT_KEY_BUILD_MINE = "Mine",
        TXT_KEY_BUILD_ORDO = "Ordo",
    })
    GameInfoTypes = {}
    for k, v in pairs(IDS) do
        GameInfoTypes[k] = v
    end
    GameInfo = GameInfo or {}
    GameInfo.Missions = {
        MISSION_ALERT = { Description = "TXT_KEY_MISSION_ALERT" },
        MISSION_SPREAD_RELIGION = { Description = "TXT_KEY_MISSION_SPREAD_RELIGION" },
    }
    GameInfo.Builds = {
        [IDS.BUILD_REPAIR] = { Description = "TXT_KEY_BUILD_REPAIR" },
        [IDS.BUILD_MINE] = { Description = "TXT_KEY_BUILD_MINE" },
        [IDS.BUILD_ORDO] = { Description = "TXT_KEY_BUILD_ORDO" },
    }
    Game = Game or {}
    Game.GetActiveTeam = function()
        return 0
    end
    dofile("src/dlc/UI/InGame/CivVAccess_MoveAndAct.lua")
end

local function makeUnit(spec)
    return {
        GetUnitClassType = function()
            return spec.class
        end,
        GetUnitType = function()
            return spec.unitType or 0
        end,
        GetUnitCombatType = function()
            return spec.combat or 0
        end,
        IsCanAttack = function()
            return spec.attack == true
        end,
        IsGreatPerson = function()
            return spec.great == true
        end,
        GetID = function()
            return 77
        end,
        CanBuild = function(_, _, build)
            return spec.canBuild == nil or spec.canBuild[build] == true
        end,
    }
end

local function makePlot(spec)
    spec = spec or {}
    return {
        GetX = function()
            return 3
        end,
        GetY = function()
            return 8
        end,
        IsImprovementPillaged = function()
            return spec.pillaged == true
        end,
        IsRoutePillaged = function()
            return false
        end,
        GetResourceType = function()
            return spec.resource or -1
        end,
        GetBuildTypeNeededToImproveResource = function()
            return spec.resourceBuild or -1
        end,
    }
end

function M.test_military_unit_goes_on_alert_at_the_target()
    setup()
    local order = MoveAndAct.followUp(makeUnit({ class = 99, attack = true }), makePlot())
    T.eq(order.mission, IDS.MISSION_ALERT)
    T.eq(order.data1, 3, "alert pushed at the target x")
    T.eq(order.data2, 8, "and y")
    T.eq(order.label, "Alert")
end

-- Repair wins over the resource improvement, as in VP's branch.
function M.test_worker_repairs_a_pillaged_tile_first()
    setup()
    local plot = makePlot({ pillaged = true, resource = 5, resourceBuild = IDS.BUILD_MINE })
    local order = MoveAndAct.followUp(makeUnit({ class = IDS.UNITCLASS_WORKER }), plot)
    T.eq(order.mission, IDS.MISSION_BUILD)
    T.eq(order.data1, IDS.BUILD_REPAIR)
    T.eq(order.data2, 77, "build pushed with the unit id, as VP does")
    T.eq(order.label, "Repair")
end

function M.test_worker_builds_the_resource_improvement()
    setup()
    local plot = makePlot({ resource = 5, resourceBuild = IDS.BUILD_MINE })
    local order = MoveAndAct.followUp(makeUnit({ class = IDS.UNITCLASS_WORKER }), plot)
    T.eq(order.data1, IDS.BUILD_MINE)
    T.eq(order.label, "Mine")
end

-- VP would push a build with no build type, which the engine drops; the key
-- refuses instead so the unit never moves without its order.
function M.test_worker_with_nothing_to_build_is_refused()
    setup()
    local order, reason = MoveAndAct.followUp(makeUnit({ class = IDS.UNITCLASS_WORKER }), makePlot())
    T.eq(order, nil)
    T.eq(reason, "nothing to do on arrival there")
end

function M.test_build_the_tile_does_not_allow_is_refused_by_name()
    setup()
    local plot = makePlot({ resource = 5, resourceBuild = IDS.BUILD_MINE })
    local unit = makeUnit({ class = IDS.UNITCLASS_WORKER, canBuild = {} })
    local order, reason = MoveAndAct.followUp(unit, plot)
    T.eq(order, nil)
    T.eq(reason, "cannot build Mine there")
end

function M.test_missionary_spreads_religion()
    setup()
    local order = MoveAndAct.followUp(makeUnit({ class = IDS.UNITCLASS_MISSIONARY }), makePlot())
    T.eq(order.mission, IDS.MISSION_SPREAD_RELIGION)
    T.eq(order.label, "Spread Religion")
end

function M.test_diplomatic_unit_conducts_its_mission()
    setup()
    local order = MoveAndAct.followUp(makeUnit({ class = 98, combat = IDS.UNITCOMBAT_DIPLOMACY }), makePlot())
    T.eq(order.mission, IDS.MISSION_TRADE)
end

-- An archaeologist away from a dig site falls through every later branch,
-- as in VP, and ends with no order.
function M.test_archaeologist_off_a_dig_site_has_no_order()
    setup()
    local unit = makeUnit({ class = IDS.UNITCLASS_ARCHAEOLOGIST, canBuild = {} })
    local order, reason = MoveAndAct.followUp(unit, makePlot())
    T.eq(order, nil)
    T.eq(reason, "nothing to do on arrival there")
end

function M.test_khan_builds_an_ordo_not_a_citadel()
    setup()
    local unit = makeUnit({ class = IDS.UNITCLASS_GREAT_GENERAL, great = true, unitType = IDS.UNIT_MONGOLIAN_KHAN })
    local order = MoveAndAct.followUp(unit, makePlot())
    T.eq(order.data1, IDS.BUILD_ORDO)
    T.eq(order.label, "Ordo")
end

-- Great people without a special improvement (artists, writers, musicians,
-- admirals) only move under VP's click; the key has nothing to add.
function M.test_great_person_without_an_improvement_has_no_order()
    setup()
    local order, reason = MoveAndAct.followUp(makeUnit({ class = IDS.UNITCLASS_ARTIST, great = true }), makePlot())
    T.eq(order, nil)
    T.eq(reason, "nothing to do on arrival there")
end

return M
