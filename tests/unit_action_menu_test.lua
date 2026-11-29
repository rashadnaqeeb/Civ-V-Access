-- Tab unit action menu: the live result lines a mission entry carries,
-- mirroring the numbers UnitPanel.lua prints in the button tooltip (a Great
-- Scientist's science, a Great Writer's culture, a Great Merchant's gold and
-- influence). Driven through UnitActionMenu.open and the entry's announce,
-- the path the player hears. A missing line is silent: the player just never
-- learns what the great person would yield.

local T = require("support")
local Setup = require("menu_test_setup")
local M = {}

local STRINGS = {
    TXT_KEY_MISSION_DISCOVER_TECH = "Discover Technology",
    TXT_KEY_MISSION_DISCOVER_TECH_HELP = "This order will consume the Great Person and grant science.",
    TXT_KEY_MISSION_CONDUCT_TRADE_MISSION = "Conduct Trade Mission",
    TXT_KEY_MISSION_CONDUCT_TRADE_MISSION_HELP = "This order will consume the Great Person.",
    TXT_KEY_MISSION_START_GOLDENAGE = "Start Golden Age",
    TXT_KEY_MISSION_START_GOLDENAGE_HELP = "Starts a Golden Age for {1_Num} turns.",
    TXT_KEY_COMMAND_DELETE = "Delete Unit",
    TXT_KEY_COMMAND_DELETE_HELP = "Disband the unit.",
    TXT_KEY_SCRAP_HELP = "Performing this action within your territory will provide {1_Num} [ICON_GOLD] Gold.",
    TXT_KEY_INTERFACEMODE_AIR_STRIKE = "Air Strike",
    TXT_KEY_INTERFACEMODE_REBASE = "Rebase",
    TXT_KEY_CITY_ROME = "Rome",
}

local VP_GLOBALS =
    { "getOrderedAircraft", "highHpThenHighLevelFirst", "lowHpFirst", "MassedStrikeUpdate", "g_MassedStrike" }

local function clearVP()
    for _, name in ipairs(VP_GLOBALS) do
        _G[name] = nil
    end
end

local function setup(actionRows)
    clearVP()
    Setup.fresh()
    T.installLocaleStrings(STRINGS)
    UnitControl = {
        actionKeyLabel = function()
            return nil
        end,
    }
    local actions = {}
    for i, row in ipairs(actionRows) do
        row.Visible = true
        actions[i - 1] = row
    end
    _G.GameInfoActions = actions
    Game.CanHandleAction = function()
        return true
    end
    dofile("src/dlc/UI/InGame/CivVAccess_AirGroupActions.lua")
    dofile("src/dlc/UI/InGame/CivVAccess_UnitActionMenu.lua")
end

local function makeUnit(overrides)
    local plot = {}
    local u = {
        MovesLeft = function()
            return 60
        end,
        GetPlot = function()
            return plot
        end,
    }
    for k, v in pairs(overrides) do
        u[k] = v
    end
    return u
end

-- Open the menu for `unit` and return what its first entry speaks.
local function firstEntrySpeech(unit)
    UnitActionMenu.open(unit)
    local menu = HandlerStack.active()
    T.truthy(menu ~= nil and menu._items ~= nil and menu._items[1] ~= nil, "menu opened with an entry")
    return menu._items[1]:announce(menu)
end

local function assertContains(text, needle)
    T.truthy(text:find(needle, 1, true) ~= nil, "expected '" .. needle .. "' in: " .. tostring(text))
end

local function assertLacks(text, needle)
    T.truthy(text:find(needle, 1, true) == nil, "did not expect '" .. needle .. "' in: " .. tostring(text))
end

function M.test_discover_entry_speaks_science_amount()
    setup({
        {
            Type = "MISSION_DISCOVER",
            TextKey = "TXT_KEY_MISSION_DISCOVER_TECH",
            Help = "TXT_KEY_MISSION_DISCOVER_TECH_HELP",
        },
    })
    local speech = firstEntrySpeech(makeUnit({
        GetDiscoverAmount = function()
            return 734
        end,
    }))
    assertContains(speech, "Discover Technology")
    assertContains(speech, "consume the Great Person")
    assertContains(speech, "+734 [ICON_RESEARCH]")
end

-- Vanilla trade mission: influence and gold both read off the unit's plot,
-- zero amounts dropped; VP's extra lines stay out on the vanilla seam.
function M.test_trade_entry_speaks_nonzero_influence_and_gold()
    setup({
        {
            Type = "MISSION_TRADE",
            TextKey = "TXT_KEY_MISSION_CONDUCT_TRADE_MISSION",
            Help = "TXT_KEY_MISSION_CONDUCT_TRADE_MISSION_HELP",
        },
    })
    local unit = makeUnit({})
    local plotSeen
    unit.GetTradeInfluence = function(_, plot)
        plotSeen = plot
        return 0
    end
    unit.GetTradeGold = function()
        return 420
    end
    local speech = firstEntrySpeech(unit)
    T.eq(plotSeen, unit:GetPlot(), "influence read at the unit's own plot")
    assertContains(speech, "+420 [ICON_GOLD]")
    assertLacks(speech, "ICON_INFLUENCE")
end

-- Missions.Help for the golden-age mission carries an unfilled {1_Num}; the
-- entry must fill it from the seam rather than read the static help.
function M.test_golden_age_entry_fills_turn_count()
    setup({
        {
            Type = "MISSION_GOLDEN_AGE",
            TextKey = "TXT_KEY_MISSION_START_GOLDENAGE",
            Help = "TXT_KEY_MISSION_START_GOLDENAGE_HELP",
        },
    })
    local speech = firstEntrySpeech(makeUnit({
        GetGoldenAgeTurns = function()
            return 9
        end,
    }))
    assertContains(speech, "Golden Age for 9 turns")
    assertLacks(speech, "{1_Num}")
end

function M.test_delete_entry_appends_scrap_gold_only_when_positive()
    local rows = {
        { Type = "COMMAND_DELETE", TextKey = "TXT_KEY_COMMAND_DELETE", Help = "TXT_KEY_COMMAND_DELETE_HELP" },
    }
    setup(rows)
    local speech = firstEntrySpeech(makeUnit({
        GetScrapGold = function()
            return 35
        end,
    }))
    assertContains(speech, "provide 35 [ICON_GOLD] Gold")

    setup(rows)
    speech = firstEntrySpeech(makeUnit({
        GetScrapGold = function()
            return 0
        end,
    }))
    assertContains(speech, "Disband the unit")
    assertLacks(speech, "provide")
end

-- ===== Vox Populi group aircraft commands (AirGroupActions) =====
-- VP's WorldView binds them to Shift / Alt + right-click only; the menu is
-- the keyboard route. The VP body's helpers are globals in WorldView's
-- Context, stood in for here; without them every entry stays out.

local AIR = 2

-- Stand-ins for the VP WorldView globals: same-type aircraft on the plot,
-- sorted by the comparator the command passes.
local function installVP(aircraft)
    _G.getOrderedAircraft = function(plot, unitClass, comparator)
        local list = {}
        for _, a in ipairs(aircraft) do
            if a:GetPlot() == plot and a:GetUnitClassType() == unitClass then
                list[#list + 1] = a
            end
        end
        table.sort(list, comparator)
        local i = 0
        return function()
            i = i + 1
            return list[i]
        end
    end
    _G.highHpThenHighLevelFirst = function(a, b)
        return a:GetCurrHitPoints() > b:GetCurrHitPoints()
    end
    _G.lowHpFirst = function(a, b)
        return a:GetCurrHitPoints() < b:GetCurrHitPoints()
    end
    _G.MassedStrikeUpdate = function() end
end

-- An aircraft on `plot`. `reach` is the set of "x,y" keys it can rebase to.
local function makeAircraft(id, hp, plot, reach)
    return makeUnit({
        GetID = function()
            return id
        end,
        GetOwner = function()
            return 0
        end,
        GetX = function()
            return 0
        end,
        GetY = function()
            return 0
        end,
        GetDomainType = function()
            return AIR
        end,
        GetUnitClassType = function()
            return 7
        end,
        GetCurrHitPoints = function()
            return hp
        end,
        GetMaxHitPoints = function()
            return 100
        end,
        GetPlot = function()
            return plot
        end,
        CanRebaseAt = function(_, _, x, y)
            return reach ~= nil and reach[x .. "," .. y] == true
        end,
    })
end

local function airSetup(rows)
    setup(rows)
    DomainTypes = DomainTypes or {}
    DomainTypes.DOMAIN_AIR = AIR
end

local AIRSTRIKE_ROW = { Type = "INTERFACEMODE_AIRSTRIKE", TextKey = "TXT_KEY_INTERFACEMODE_AIR_STRIKE" }
local REBASE_ROW = { Type = "INTERFACEMODE_REBASE", TextKey = "TXT_KEY_INTERFACEMODE_REBASE" }

local function openMenu(unit)
    UnitActionMenu.open(unit)
    return HandlerStack.active()
end

function M.test_massed_strike_entry_follows_air_strike_with_the_group_size()
    airSetup({ AIRSTRIKE_ROW })
    local base = {}
    local lead = makeAircraft(1, 100, base)
    installVP({ lead, makeAircraft(2, 60, base) })
    local menu = openMenu(lead)
    T.eq(#menu._items, 2, "air strike plus massed strike")
    assertContains(menu._items[1]:announce(menu), "Air Strike")
    assertContains(menu._items[2]:announce(menu), "Massed strike, 2 aircraft")
    clearVP()
end

-- A lone aircraft's massed strike is its own air strike, and a WorldView
-- body without VP's sequencer has no massed strike at all.
function M.test_massed_strike_entry_needs_a_second_aircraft_and_vp()
    airSetup({ AIRSTRIKE_ROW })
    local base = {}
    local lone = makeAircraft(1, 100, base)
    installVP({ lone })
    T.eq(#openMenu(lone)._items, 1, "lone aircraft: air strike only")

    airSetup({ AIRSTRIKE_ROW })
    local lead = makeAircraft(1, 100, base)
    T.eq(#openMenu(lead)._items, 1, "no VP body: air strike only")
end

-- The entry opens the air strike's own target mode with the massed strike
-- as its Enter commit.
function M.test_massed_strike_entry_enters_target_mode_with_the_launch()
    airSetup({ AIRSTRIKE_ROW })
    local base = {}
    local lead = makeAircraft(1, 100, base)
    installVP({ lead, makeAircraft(2, 60, base) })
    local handled, entered
    Game.HandleAction = function(iAction)
        handled = iAction
    end
    UI.GetInterfaceMode = function()
        return 99
    end
    UnitTargetMode = {
        enter = function(actor, iAction, mode, opts)
            entered = { actor = actor, iAction = iAction, mode = mode, opts = opts }
        end,
    }
    local menu = openMenu(lead)
    menu._items[2]:activate(menu)
    T.eq(handled, 0, "air strike action handled")
    T.eq(entered.actor, lead, "target mode for the selected aircraft")
    T.eq(entered.mode, 99, "in the air strike's interface mode")
    T.eq(entered.opts.commit, AirGroupActions.launchStrike, "Enter launches the massed strike")
    T.eq(entered.opts.label, "Massed strike", "entry names the verb")
    clearVP()
end

local function strikePlot(enemy)
    return {
        IsVisibleEnemyUnit = function()
            return enemy
        end,
        IsEnemyCity = function()
            return false
        end,
        GetX = function()
            return 4
        end,
        GetY = function()
            return 6
        end,
    }
end

-- The launch fills g_MassedStrike the way VP's click handler does (aircraft
-- ids healthiest first) and hands the sequencer to the Context's update; the
-- end of the run is announced once.
function M.test_launch_strike_starts_vp_sequencer_and_announces_the_end()
    airSetup({})
    local base = {}
    local lead = makeAircraft(1, 60, base)
    installVP({ lead, makeAircraft(2, 100, base) })
    local update
    ContextPtr = {
        SetUpdate = function(_, fn)
            update = fn
        end,
    }
    local quiet = {}
    UnitControlSelection = {
        holdQuiet = function(on)
            quiet[#quiet + 1] = on
        end,
    }

    local ok, text = AirGroupActions.launchStrike(lead, strikePlot(false))
    T.falsy(ok, "no enemy at war: refused")
    T.eq(text, "no enemy at war with you here")
    T.eq(g_MassedStrike, nil, "nothing launched")
    T.eq(update, nil, "sequencer not armed")

    ok, text = AirGroupActions.launchStrike(lead, strikePlot(true))
    T.truthy(ok, "enemy: launched")
    T.eq(text, "massed strike launched")
    T.eq(g_MassedStrike.tAircraft[1], 2, "healthiest aircraft strikes first")
    T.eq(g_MassedStrike.tAircraft[2], 1)
    T.eq(g_MassedStrike.iX, 4)
    T.eq(g_MassedStrike.iY, 6)
    T.eq(update, MassedStrikeUpdate, "VP's sequencer drives the run")
    T.eq(quiet[1], true, "selection announcements held for the run")

    AirGroupActions.onStrikeStep()
    T.eq(#Setup.speaks, 0, "nothing spoken mid-run")
    g_MassedStrike = nil
    AirGroupActions.onStrikeStep()
    AirGroupActions.onStrikeStep()
    T.eq(#Setup.speaks, 1, "end announced once")
    T.eq(Setup.speaks[1].text, "massed strike finished")
    T.eq(quiet[2], false, "selection announcements released")
    clearVP()
end

-- Rebase damaged: only the damaged aircraft, most damaged first, each
-- selected so the net message acts on it, then the menu's unit reselected.
function M.test_rebase_damaged_moves_only_damaged_aircraft_most_damaged_first()
    airSetup({ REBASE_ROW })
    local base = {}
    local rome = { "5,5" }
    local reach = { [rome[1]] = true }
    local lead = makeAircraft(1, 100, base, reach)
    local hurt = makeAircraft(2, 70, base, reach)
    local worse = makeAircraft(3, 40, base, reach)
    installVP({ lead, hurt, worse })
    local romePlot = {
        GetPlotIndex = function()
            return 55
        end,
        GetX = function()
            return 5
        end,
        GetY = function()
            return 5
        end,
    }
    Game.GetActivePlayer = function()
        return 0
    end
    Players = {
        [0] = {
            Cities = function()
                local done = false
                return function()
                    if done then
                        return nil
                    end
                    done = true
                    return {
                        Plot = function()
                            return romePlot
                        end,
                        GetNameKey = function()
                            return "TXT_KEY_CITY_ROME"
                        end,
                    }
                end
            end,
            Units = function()
                return function()
                    return nil
                end
            end,
        },
    }
    Map.PlotDistance = function()
        return 3
    end
    local selected, pushed = {}, {}
    UI.SelectUnit = function(u)
        selected[#selected + 1] = u:GetID()
    end
    -- GameMessageTypes is a read-only engine global in luacheck's view, set
    -- through _G for the test and put back after.
    local savedMessageTypes = _G.GameMessageTypes
    _G.GameMessageTypes = { GAMEMESSAGE_PUSH_MISSION = 11 }
    GameInfoTypes = GameInfoTypes or {}
    GameInfoTypes.MISSION_REBASE = 22
    Game.SelectionListGameNetMessage = function(msg, mission, x, y)
        pushed[#pushed + 1] = { msg = msg, mission = mission, x = x, y = y }
    end
    local quietFrames
    UnitControlSelection = {
        quietFor = function(frames)
            quietFrames = frames
        end,
    }

    local menu = openMenu(lead)
    T.eq(#menu._items, 3, "rebase, rebase all, rebase damaged")
    assertContains(menu._items[2]:announce(menu), "Rebase all of this type")
    assertContains(menu._items[3]:announce(menu), "Rebase damaged of this type")
    local dests = menu._items[3]._itemsFn()
    T.eq(#dests, 1, "one reachable destination")
    assertContains(dests[1]:announce(menu), "Rome, 3 tiles, 2 aircraft")

    dests[1]:activate(menu)
    T.truthy(quietFrames ~= nil, "selection announcements held")
    T.eq(table.concat(selected, ","), "3,2,1", "most damaged first, then the menu's unit again")
    T.eq(#pushed, 2, "one rebase per damaged aircraft")
    T.eq(pushed[1].msg, 11, "pushed as a mission")
    T.eq(pushed[1].mission, 22)
    T.eq(pushed[1].x, 5)
    T.eq(pushed[2].y, 5)
    _G.GameMessageTypes = savedMessageTypes
    clearVP()
end

return M
