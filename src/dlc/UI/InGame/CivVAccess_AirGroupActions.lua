-- Vox Populi's group aircraft commands. Its WorldView body binds them to
-- mouse modifiers only (MovementRButtonUp), so the Tab action menu offers
-- them instead:
-- * Shift + right-click on an enemy: the massed strike. Every aircraft of the
--   selected unit's type on its base strikes the target in turn.
-- * Shift + right-click on a friendly city or carrier: rebase every aircraft
--   of that type on the base that can reach it.
-- * Alt + right-click on the same: rebase only the damaged ones.
--
-- Runs in WorldView's Context (Boot is included from WorldView.lua), so the
-- VP body's globals are in scope: getOrderedAircraft with its two orderings,
-- g_MassedStrike and MassedStrikeUpdate. Using them rather than copies keeps
-- the aircraft set and order exactly the body's. The massed strike starts the
-- way the body's click handler starts it, by filling g_MassedStrike and
-- handing MassedStrikeUpdate to this Context's update, so VP's own sequencer
-- sends each strike as a network message once the previous one has resolved.
-- None of these exist on the other engines' WorldView bodies, and available()
-- gates every entry on them.

AirGroupActions = {}

-- Set while a massed strike this module launched is running, so its end can
-- be announced. A strike started by mouse is left to the screen.
local _strikeLaunched = false

function AirGroupActions.available(unit)
    return type(getOrderedAircraft) == "function"
        and type(MassedStrikeUpdate) == "function"
        and unit ~= nil
        and unit:GetDomainType() == DomainTypes.DOMAIN_AIR
end

-- Aircraft of the unit's type on its base, the unit itself included, in the
-- body's order for the command.
local function aircraftOnBase(unit, comparator)
    local out = {}
    for aircraft in getOrderedAircraft(unit:GetPlot(), unit:GetUnitClassType(), comparator) do
        out[#out + 1] = aircraft
    end
    return out
end

function AirGroupActions.strikeGroup(unit)
    return aircraftOnBase(unit, highHpThenHighLevelFirst)
end

-- Every aircraft of the type for the rebase-all command, healthiest first;
-- only the damaged ones, most damaged first, for the rebase-damaged command.
function AirGroupActions.rebaseGroup(unit, damagedOnly)
    if not damagedOnly then
        return aircraftOnBase(unit, highHpThenHighLevelFirst)
    end
    local out = {}
    for _, aircraft in ipairs(aircraftOnBase(unit, lowHpFirst)) do
        if aircraft:GetCurrHitPoints() < aircraft:GetMaxHitPoints() then
            out[#out + 1] = aircraft
        end
    end
    return out
end

-- The members of `group` that can rebase to (x, y) right now.
function AirGroupActions.reachers(group, x, y)
    local out = {}
    for _, aircraft in ipairs(group) do
        if aircraft:CanRebaseAt(aircraft:GetPlot(), x, y) then
            out[#out + 1] = aircraft
        end
    end
    return out
end

-- Rebase each aircraft in `movers` to (x, y). The PUSH_MISSION net message
-- acts on the selection, so each one is selected first, as the body does;
-- the selection announcements that would set off are held, and the unit the
-- menu was opened on is selected again at the end.
function AirGroupActions.rebase(actor, movers, x, y)
    UnitControlSelection.quietFor(5)
    for _, aircraft in ipairs(movers) do
        UI.SelectUnit(aircraft)
        Game.SelectionListGameNetMessage(GameMessageTypes.GAMEMESSAGE_PUSH_MISSION, GameInfoTypes.MISSION_REBASE, x, y)
    end
    UI.SelectUnit(actor)
end

-- UnitTargetMode commit override for the massed strike. Returns ok and the
-- text to speak. The body starts a strike only on a visible enemy unit or an
-- enemy city; a peaceful rival's tile, which the single air strike would turn
-- into a declare-war prompt, is refused.
function AirGroupActions.launchStrike(actor, plot)
    if not plot:IsVisibleEnemyUnit(actor:GetOwner()) and not plot:IsEnemyCity(actor) then
        return false, Text.key("TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_NO_ENEMY")
    end
    local ids = {}
    for _, aircraft in ipairs(AirGroupActions.strikeGroup(actor)) do
        ids[#ids + 1] = aircraft:GetID()
    end
    g_MassedStrike = {
        ePlayer = actor:GetOwner(),
        tAircraft = ids,
        iNext = 1,
        iX = plot:GetX(),
        iY = plot:GetY(),
        bCity = plot:IsEnemyCity(actor),
        bNoncombatAllowed = false,
    }
    _strikeLaunched = true
    -- The sequencer selects each aircraft before its strike; hold those
    -- selection announcements for the length of the run. Each strike's
    -- result is still spoken by the combat announcements.
    UnitControlSelection.holdQuiet(true)
    ContextPtr:SetUpdate(MassedStrikeUpdate)
    return true, Text.key("TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_LAUNCHED")
end

-- Called by WorldViewKeys' MassedStrikeUpdate wrapper after every step of
-- the run. g_MassedStrike goes nil on each of the body's exit paths.
function AirGroupActions.onStrikeStep()
    if not _strikeLaunched or g_MassedStrike ~= nil then
        return
    end
    _strikeLaunched = false
    UnitControlSelection.holdQuiet(false)
    SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_UNIT_MASSED_STRIKE_DONE"), SpeechPipeline.EVENT)
end
