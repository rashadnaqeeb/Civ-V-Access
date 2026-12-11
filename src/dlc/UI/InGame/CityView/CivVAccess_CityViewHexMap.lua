-- Hex map sub-handler for the CityView accessibility hub. Owns:
--
-- - Cursor-driven tile inspection within the city's reach (city center,
--   workable ring, and every purchasable plot including culture grabs
--   beyond the ring).
-- - The scope predicate (hexMapScope) and per-tile announcer
--   (hexTileAnnouncement) installed on civvaccess_shared so the generic
--   Cursor module routes through them without knowing about CityView.
-- - The Enter actions (citizen toggle via TASK_CHANGE_WORKING_PLOT, plot
--   buy via Network.SendCityBuyPlot, the unaffordable / center / blocked
--   no-op branches).
-- - The Scanner / Surveyor binding pull-in (the hub's
--   capturesAllInput=true would otherwise wall those off). The scanner's
--   "Worked tiles" category (registered by ScannerBackendWorkedTiles) is
--   gated on civvaccess_shared.mapScope and so only populates here -- it
--   superseded the prior in-sub L chord.
--
-- Exposes `CityViewHexMap.push` for the hub to invoke from buildHubItems.
-- No other external surface; the orchestrator's
-- `CivVAccess_CityViewAccess` only reaches for `.push`.
--
-- Cursor / ScannerNav / PlotComposers / ScannerHandler / SurveyorCore
-- live in Boot's WorldView Context; Civ V sandboxes Lua globals per
-- Context so they aren't visible here directly. Boot publishes them
-- on civvaccess_shared.modules; capturing the refs at file-include
-- time gives us the same singleton state without re-including (which
-- would fragment _x/_y, _snapshot, etc. across Contexts). A nil here
-- would mean Boot hasn't completed for this lua_State -- pushHexMap
-- guards against that at call time and bails loudly.

CityViewHexMap = {}

local _hexDeps = civvaccess_shared.modules or {}
local Cursor = _hexDeps.Cursor
local ScannerNav = _hexDeps.ScannerNav
local ScannerHandler = _hexDeps.ScannerHandler
local SurveyorCore = _hexDeps.SurveyorCore
local PlotComposers = _hexDeps.PlotComposers
local HexGeom = _hexDeps.HexGeom

-- ===== Local helpers (duplicated from the orchestrator) =====

local function isTurnActive()
    return Players[Game.GetActivePlayer()]:IsTurnActive()
end

-- Write-action and intel guards. Duplicated from the orchestrator (same
-- rationale -- shared module table would be more ceremony than it saves).
-- isForeign handles ownership; refuseIfNotActiveOwn speaks the foreign
-- refusal only when the city is actually somebody else's, and silently
-- blocks on viewing-mode-on-own (PuppetCityPopup peek, etc.) where saying
-- "you do not own this city" would be a lie.
local function isForeign(city)
    return city ~= nil and city:GetOwner() ~= Game.GetActivePlayer()
end

local function refuseForeign(textKey)
    SpeechPipeline.speak(Text.key(textKey))
end

local function refuseIfNotActiveOwn(city, foreignKey)
    if isForeign(city) then
        refuseForeign(foreignKey)
        return true
    end
    return UI.IsCityScreenViewingMode()
end

-- ===== Hex-map predicates =====

-- GetCityIndexPlot iterates the FULL 37-plot 3-hex ring regardless of
-- city size, so a plot being "in the ring" at this level just means it's
-- in the navigation radius -- NOT that the city actually owns it or can
-- work it. Use this for the engine-facing plot index (TASK_CHANGE_WORKING_PLOT
-- wants the ring-relative index) but NEVER as the "is this plot mine"
-- signal -- that's isInWorkingArea below.
local function plotIndexInRing(city, plot)
    if plot == nil or city == nil then
        return nil
    end
    local px, py = plot:GetX(), plot:GetY()
    for i = 0, city:GetNumCityPlots() - 1 do
        local p = city:GetCityIndexPlot(i)
        if p ~= nil and p:GetX() == px and p:GetY() == py then
            return i
        end
    end
    return nil
end

-- Is the plot actually part of this city's working area (owned by this
-- city, within its effective reach -- not just within the max 3-hex ring).
-- plot:GetWorkingCity() is the engine's "which of my cities claims this
-- tile" accessor; a size-1 city's small effective radius means most of
-- its navigation ring returns nil / a different city here. Guard the
-- owner comparison too so a neighbour's city with the same per-player
-- id doesn't falsely match.
local function isInWorkingArea(city, plot)
    if city == nil or plot == nil then
        return false
    end
    local workingCity = plot:GetWorkingCity()
    if workingCity == nil then
        return false
    end
    return workingCity:GetID() == city:GetID() and workingCity:GetOwner() == city:GetOwner()
end

-- The other city of the same owner that currently holds a tile inside this
-- city's ring, or nil. These are the tiles the city screen marks as worked by
-- (or assigned to) another city: clicking one hands it to the city being
-- viewed, whose governor then decides whether to work it. Ownership of the
-- tile does not change, only which city may work it.
local function otherCityHolding(city, plot)
    if city == nil or plot == nil or plot:IsCity() then
        return nil
    end
    if plot:GetOwner() ~= city:GetOwner() then
        return nil
    end
    local holder = plot:GetWorkingCity()
    if holder == nil then
        return nil
    end
    if holder:GetID() == city:GetID() and holder:GetOwner() == city:GetOwner() then
        return nil
    end
    if plotIndexInRing(city, plot) == nil then
        return nil
    end
    return holder
end

-- Community Patch lets a puppet pull in tiles its owner's other cities hold,
-- the one write a puppet's viewing-mode screen allows. Mirrors the body's
-- CanSwapPuppetPlot for the parts otherCityHolding has not already checked.
-- The base game has no such rule, so viewing mode blocks the action there.
local function puppetMayTakeTiles(city)
    return Game.IsCustomModOption ~= nil
        and city:IsPuppet()
        and not city:IsIgnoreCityForHappiness()
        and city:GetOwner() == Game.GetActivePlayer()
end

-- Would the engine hand this held tile to the viewed city on Enter? Mirrors
-- each engine's DoAlterWorkingPlot so the announcement never promises a swap
-- that the engine then drops.
-- * Base game: refused only when a puppet holds the tile by an assignment
--   (its working-city override), and from a view-only city screen.
-- * Community Patch: refused while either city is in resistance or being
--   razed, or the tile is blockaded; from a view-only screen, allowed only
--   for an eligible puppet. The engine tests the tile's natural city, which
--   Lua can't read; that is the holder unless a third city borrowed it.
local function canSwapTile(city, holder, plot)
    if isForeign(city) then
        return false
    end
    if Game.IsCustomModOption == nil then
        if UI.IsCityScreenViewingMode() then
            return false
        end
        local override = plot:GetWorkingCityOverride()
        return override == nil or not override:IsPuppet()
    end
    if UI.IsCityScreenViewingMode() and not puppetMayTakeTiles(city) then
        return false
    end
    if city:IsResistance() or city:IsIgnoreCityForHappiness() then
        return false
    end
    if holder:IsResistance() or holder:IsIgnoreCityForHappiness() then
        return false
    end
    return not plot:IsBlockaded(city:GetOwner())
end

-- Worked and pinned are orthogonal engine flags, not a single state:
-- pinned tiles whose citizen was displaced (enemy adjacent, blockade) end
-- up pinned-but-not-worked, and the flag doesn't auto-clear. Report each
-- axis independently. Blocked is the can't-be-worked bucket (CanWork false)
-- and short-circuits the worked word since "not worked, blocked" would be
-- redundant. Pinned is appended afterward when set regardless of the
-- worked-axis outcome so the rare pinned+blocked or pinned+not-worked
-- states still surface.
local function workedStateTokens(city, plot)
    local tokens = {}
    if not city:CanWork(plot) then
        tokens[#tokens + 1] = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_BLOCKED")
    elseif city:IsWorkingPlot(plot) then
        tokens[#tokens + 1] = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_WORKED")
    else
        tokens[#tokens + 1] = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_NOT_WORKED")
    end
    if city:IsForcedWorkingPlot(plot) then
        tokens[#tokens + 1] = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_PINNED")
    end
    return tokens
end

local function hexTileAnnouncement(plot)
    local city = UI.GetHeadSelectedCity()
    if city == nil or plot == nil then
        return ""
    end
    local parts = {}
    local px, py = plot:GetX(), plot:GetY()
    local isCenter = (px == city:GetX() and py == city:GetY())
    -- Four disjoint cases that lead the announcement:
    -- 1) Center -- the yield line and glance cover it; skip state.
    -- 2) In working area (this city owns and can reach the tile) -- emit
    --    worked / pinned / blocked tokens.
    -- 3) Held by another of the owner's cities -- "swappable", or "not
    --    swappable" when the engine would refuse the swap. Not the holder's
    --    worked state: "worked" / "not worked" would read as this city's.
    --    The economy line below names the holder ("controlled by X").
    -- 4) Purchasable -- emit buy cost (affordable or "cannot afford").
    if not isCenter then
        local holder = otherCityHolding(city, plot)
        if isInWorkingArea(city, plot) then
            for _, t in ipairs(workedStateTokens(city, plot)) do
                parts[#parts + 1] = t
            end
        elseif holder ~= nil then
            if canSwapTile(city, holder, plot) then
                parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_SWAPPABLE")
            else
                parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_NOT_SWAPPABLE")
            end
        elseif city:CanBuyPlotAt(px, py, true) then
            -- On a foreign / spy city, suppress the gold cost. The number
            -- is mod-authored intel vanilla doesn't surface on the espionage
            -- view; the bare "purchasable" token still tells the user the
            -- tile would be available to its owner. Affordability is also
            -- skipped because the gold being asked is the foreign player's,
            -- not ours.
            if isForeign(city) then
                parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_PURCHASABLE_FOREIGN")
            else
                local cost = city:GetBuyPlotCost(px, py)
                if city:CanBuyPlotAt(px, py, false) then
                    parts[#parts + 1] = Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_BUY_COST", cost)
                else
                    parts[#parts + 1] = Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_BUY_UNAFFORDABLE", cost)
                end
            end
        end
    end
    -- contextCity collapses economy's "controlled by <this city>" line to just
    -- "controlled" -- the user already knows which city they're managing.
    -- Split-ring tiles (another of our cities owns the plot) still get the
    -- full "controlled by X" since that IS distinguishing info.
    local yieldText = PlotComposers.economy(plot, { contextCity = city })
    if yieldText ~= nil and yieldText ~= "" then
        parts[#parts + 1] = yieldText
    end
    local glance = PlotComposers.glance(plot, {})
    if glance ~= nil and glance ~= "" then
        parts[#parts + 1] = glance
    end
    if #parts == 0 then
        return ""
    end
    return table.concat(parts, ". ") .. "."
end

local function hexMapScope(x, y)
    local c = UI.GetHeadSelectedCity()
    if c == nil then
        return false
    end
    -- City center always in scope.
    if x == c:GetX() and y == c:GetY() then
        return true
    end
    local plot = Map.GetPlot(x, y)
    if plot == nil then
        return false
    end
    -- Any tile this city actually owns (covers worked, blocked, out-of-
    -- current-radius-but-owned edge cases).
    if isInWorkingArea(c, plot) then
        return true
    end
    -- Tiles in the ring that another of the owner's cities holds, which
    -- this city can take over.
    if otherCityHolding(c, plot) ~= nil then
        return true
    end
    -- Any purchasable tile, including unaffordable ones so the user can
    -- hear the cost and decide to save for it.
    if c:CanBuyPlotAt(x, y, true) then
        return true
    end
    return false
end

local function activateHexTile()
    local city = UI.GetHeadSelectedCity()
    if city == nil or not isTurnActive() then
        return
    end
    local cx, cy = Cursor.position()
    if cx == nil then
        return
    end
    local plot = Map.GetPlot(cx, cy)
    if plot == nil then
        return
    end
    -- City center is a no-op; announcement already told the user.
    if cx == city:GetX() and cy == city:GetY() then
        return
    end
    -- Owned tile in this city's working area: try to toggle citizen
    -- assignment. The engine's TASK_CHANGE_WORKING_PLOT wants the 37-plot
    -- ring index, which plotIndexInRing resolves. Skip when CanWork is
    -- false (blocked, out of radius) -- the task wouldn't apply and speech
    -- already explained why.
    if isInWorkingArea(city, plot) then
        if refuseIfNotActiveOwn(city, "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_WORK_TILE") then
            return
        end
        if not city:CanWork(plot) then
            return
        end
        local ringIdx = plotIndexInRing(city, plot)
        if ringIdx == 0 then
            return
        end
        if ringIdx == nil then
            -- isInWorkingArea said this plot is one of ours but it's not
            -- in the 37-plot ring GetCityIndexPlot enumerates. Vanilla's
            -- max city radius is 3 so this shouldn't reach, but the
            -- engine drops citizen-toggle silently if we still send the
            -- task; log so the failure is visible if a mod or future
            -- expansion widens the working area.
            Log.warn(
                "CityView hex: plot ("
                    .. tostring(cx)
                    .. ","
                    .. tostring(cy)
                    .. ") in working area but outside ring of city "
                    .. tostring(city:GetID())
            )
            return
        end
        Network.SendDoTask(city:GetID(), TaskTypes.TASK_CHANGE_WORKING_PLOT, ringIdx, -1, false, false, false, false)
        TickPump.runOnce(function()
            SpeechPipeline.speak(hexTileAnnouncement(Map.GetPlot(cx, cy)))
        end)
        return
    end
    -- Tile held by another of our cities: the same task hands it to this
    -- city and lets the governor decide whether to work it. canSwapTile
    -- screens out the requests the engine would drop, which are refused
    -- here with the same "not swappable" the tile announces. The re-read
    -- after sending still speaks whatever the engine settled on.
    local holder = otherCityHolding(city, plot)
    if holder ~= nil then
        if isForeign(city) then
            refuseForeign("TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_WORK_TILE")
            return
        end
        if not canSwapTile(city, holder, plot) then
            SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_TILE_NOT_SWAPPABLE"))
            return
        end
        local ringIdx = plotIndexInRing(city, plot)
        Network.SendDoTask(city:GetID(), TaskTypes.TASK_CHANGE_WORKING_PLOT, ringIdx, -1, false, false, false, false)
        TickPump.runOnce(function()
            SpeechPipeline.speak(hexTileAnnouncement(Map.GetPlot(cx, cy)))
        end)
        return
    end
    if city:CanBuyPlotAt(cx, cy, true) then
        -- Refuse before the network call AND before the audio cue. Vanilla
        -- disables BuyPlotButton in viewing mode; we surface the same
        -- "purchasable" token in the announcer but block the action so the
        -- engine's silent reject doesn't read as success.
        if isForeign(city) then
            refuseForeign("TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_BUY_PLOT")
            return
        end
        -- CP blocks tile purchase while the annex / puppet / raze choice
        -- on a fresh capture is pending.
        if city.IsIgnoreCityForHappiness ~= nil and city:IsIgnoreCityForHappiness() then
            return
        end
        if UI.IsCityScreenViewingMode() then
            -- CP deliberately enables tile purchase on Venice's puppets,
            -- which always open in viewing mode; mirror its gate (own city
            -- that can buy a plot at all). The CP probe keeps vanilla's
            -- viewing-mode block unchanged.
            local veniceException = Game.IsCustomModOption ~= nil and city.CanBuyAnyPlot ~= nil and city:CanBuyAnyPlot()
            if not veniceException then
                return
            end
        end
        if not city:CanBuyPlotAt(cx, cy, false) then
            SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_CANNOT_AFFORD"))
            return
        end
        Network.SendCityBuyPlot(city:GetID(), cx, cy)
        Events.AudioPlay2DSound("AS2D_INTERFACE_BUY_TILE")
        TickPump.runOnce(function()
            SpeechPipeline.speak(hexTileAnnouncement(Map.GetPlot(cx, cy)))
        end)
    end
end

-- Chords the hub reaches the user with while the hex sub is up: F1 reads
-- the header, Period / Comma switch cities.
local HUB_PASSTHROUGH = {
    [tostring(Keys.VK_F1) .. "/0"] = true,
    ["190/0"] = true, -- VK_OEM_PERIOD
    ["188/0"] = true, -- VK_OEM_COMMA
}

local function chordId(b)
    return tostring(b.key) .. "/" .. tostring(b.mods or 0)
end

-- No-op bindings (help = false) for every keyed hub chord that `own` does
-- not bind and HUB_PASSTHROUGH does not let through.
local function hubChordBlocks(hub, own, noop)
    local taken = {}
    for _, b in ipairs(own) do
        if b.key ~= nil then
            taken[chordId(b)] = true
        end
    end
    local blocks = {}
    if hub == nil or hub.name ~= "CityView" then
        Log.warn("CityView hex: hub not on top at push (" .. tostring(hub and hub.name) .. "); no hub chord blocks")
        return blocks
    end
    for _, b in ipairs(hub.bindings) do
        if b.key ~= nil then
            local id = chordId(b)
            if not taken[id] and not HUB_PASSTHROUGH[id] then
                taken[id] = true
                blocks[#blocks + 1] = HandlerStack.bind(b.key, b.mods or 0, noop, false)
            end
        end
    end
    return blocks
end

local function pushHexMap()
    local city = UI.GetHeadSelectedCity()
    if city == nil then
        return
    end
    -- Required module refs. Cursor + ScannerNav + PlotComposers + HexGeom are
    -- load-bearing; ScannerHandler / SurveyorCore are optional extras wired
    -- at push time. A missing Cursor means the sub is unusable -- bail before
    -- any shared state mutation so a broken Boot doesn't leave mapScope
    -- dangling and permanently jam the world cursor.
    if Cursor == nil or ScannerNav == nil or PlotComposers == nil or HexGeom == nil then
        Log.error("CityView hex: civvaccess_shared.modules missing required entries; hex sub unavailable")
        return
    end

    local MOD_NONE = 0
    local MOD_CTRL = 2
    local function moveDir(dir)
        return function()
            SpeechPipeline.speak(Cursor.move(dir))
        end
    end
    local function popSelf()
        HandlerStack.removeByName("CityView.HexMap", true)
    end
    -- capturesAllInput stays false so `.` / `,` (next/prev city) and F1
    -- (read screen header) keep bubbling to the hub. Every other hub chord
    -- is taken below (see hubChordBlocks). Type-ahead is already isolated:
    -- InputRouter feeds it to the active handler's handleSearchInput, which
    -- the hex sub does not expose, so printable keys never reach the hub's
    -- search either.
    local function noop() end

    -- The hub's capturesAllInput=true swallows every key not bound on a
    -- handler above it, so Scanner / Surveyor bindings from Baseline would
    -- be dead while CityView is up. Pull them in at push time. Scanner's
    -- gatherEntries already respects civvaccess_shared.mapScope, so its
    -- snapshot is auto-scoped to this city. Surveyor deliberately sweeps
    -- its radius ignoring the scope predicate: its radius cap is the
    -- real bound, and scoping it would hide info a sighted player
    -- glances at. Their bindings carry their help lines, so ? lists
    -- every key. The bindings order is the help order.
    local bind = HandlerStack.bind
    local HELP_MOVE = {
        keyLabel = "TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_KEY_MOVE",
        description = "TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_DESC_MOVE",
    }
    local bindings = {
        bind(Keys.Q, MOD_NONE, moveDir(DirectionTypes.DIRECTION_NORTHWEST), HELP_MOVE),
        bind(Keys.E, MOD_NONE, moveDir(DirectionTypes.DIRECTION_NORTHEAST), HELP_MOVE),
        bind(Keys.A, MOD_NONE, moveDir(DirectionTypes.DIRECTION_WEST), HELP_MOVE),
        bind(Keys.D, MOD_NONE, moveDir(DirectionTypes.DIRECTION_EAST), HELP_MOVE),
        bind(Keys.Z, MOD_NONE, moveDir(DirectionTypes.DIRECTION_SOUTHWEST), HELP_MOVE),
        bind(Keys.C, MOD_NONE, moveDir(DirectionTypes.DIRECTION_SOUTHEAST), HELP_MOVE),
        bind(Keys.VK_RETURN, MOD_NONE, activateHexTile, {
            keyLabel = "TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_KEY_ENTER",
            description = "TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_DESC_ENTER",
        }),
        bind(Keys.VK_ESCAPE, MOD_NONE, popSelf, {
            keyLabel = "TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_KEY_BACK",
            description = "TXT_KEY_CIVVACCESS_CITYVIEW_HEX_HELP_DESC_BACK",
        }),
        -- Tile readouts ported from BaselineHandler so the same chord
        -- speaks the same answer in the hex sub. Cursor.economy / .combat
        -- read the live plot, so the hex-sub scoping flows through naturally.
        bind(Keys.W, MOD_NONE, function()
            SpeechPipeline.speak(Cursor.economy())
        end, {
            keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_ECONOMY",
            description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_ECONOMY",
        }),
        bind(Keys.X, MOD_NONE, function()
            SpeechPipeline.speak(Cursor.combat())
        end, {
            keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_COMBAT",
            description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_COMBAT",
        }),
        bind(Keys.I, MOD_CTRL, function()
            Cursor.pedia()
        end, {
            keyLabel = "TXT_KEY_CIVVACCESS_CURSOR_HELP_KEY_PEDIA",
            description = "TXT_KEY_CIVVACCESS_CURSOR_HELP_DESC_PEDIA",
        }),
    }
    -- Surveyor keys come first so their per-feature help reads before
    -- the scanner's generic page-cycling chords -- the user's mental
    -- model is "specific (Q radius, A resources...) above general
    -- (PageUp/Down to walk a snapshot)".
    if type(SurveyorCore) == "table" and type(SurveyorCore.getBindings) == "function" then
        for _, b in ipairs(SurveyorCore.getBindings().bindings) do
            bindings[#bindings + 1] = b
        end
    else
        Log.warn("CityView hex: SurveyorCore not loaded; surveyor keys unreachable in hex sub")
    end
    if type(ScannerHandler) == "table" and type(ScannerHandler.create) == "function" then
        for _, b in ipairs(ScannerHandler.create().bindings) do
            bindings[#bindings + 1] = b
        end
    else
        Log.warn("CityView hex: ScannerHandler not loaded; scanner keys unreachable in hex sub")
    end

    -- The hub stays under the sub, so any hub chord the sub doesn't bind
    -- would act on the hub's hidden menu item while the user is on the
    -- tiles: arrows would move its cursor, Space activate it, Shift+Left /
    -- Right adjust it, Alt+Up / Down read its sections. Take each such
    -- chord with a silent no-op, except F1 and Period / Comma, which are
    -- meant to reach the hub. Built from the hub's live bindings so a
    -- chord added to the hub is covered too.
    for _, b in ipairs(hubChordBlocks(HandlerStack.active(), bindings, noop)) do
        bindings[#bindings + 1] = b
    end

    -- Install scope + announcer right before push so onActivate's Cursor.jumpTo
    -- sees them. HandlerStack.push invokes onActivate before recording the
    -- handler on the stack and returns false if it threw, in which case the
    -- handler is NOT on the stack and onDeactivate will never fire -- so we
    -- have to roll back the hooks manually below.
    civvaccess_shared.mapScope = hexMapScope
    civvaccess_shared.mapAnnouncer = hexTileAnnouncement
    -- Start the city-hex scanner unscoped by direction: a direction set out on
    -- the map would otherwise compound with mapScope and could prune the small
    -- city radius to nothing, indistinguishable from a genuinely empty result.
    civvaccess_shared.scannerDirection = nil

    local pushed = HandlerStack.push({
        name = "CityView.HexMap",
        displayName = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HUB_HEX"),
        -- False so `.` / `,` (next/prev city) and F1 (read screen header)
        -- still bubble to the hub. Bare arrow keys are bound above as
        -- no-ops because they would otherwise reach the hub's BaseMenu and
        -- shift its item cursor invisibly while the user is navigating
        -- tiles -- the user can't see the menu cursor and the next pop
        -- back would land on a surprising item.
        capturesAllInput = false,
        bindings = bindings,
        onActivate = function()
            -- Mode landmark first (interrupt clears any hub speech), then
            -- jumpTo routes the city-center tile read through our announcer
            -- hook. Queue rather than interrupt so the mode word isn't eaten
            -- by the tile read that follows it.
            SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HEX_MODE"))
            local c = UI.GetHeadSelectedCity()
            if c ~= nil then
                local tileSpeech = Cursor.jumpTo(c:GetX(), c:GetY())
                if tileSpeech ~= nil and tileSpeech ~= "" then
                    SpeechPipeline.speak(tileSpeech, SpeechPipeline.MORE)
                end
            end
        end,
        onDeactivate = function()
            civvaccess_shared.mapScope = nil
            civvaccess_shared.mapAnnouncer = nil
            -- The scanner bindings are folded into this sub (see above), so a
            -- direction set in city-hex mode would otherwise leak out and
            -- silently filter the whole-map scanner with no audible cue.
            civvaccess_shared.scannerDirection = nil
        end,
    })
    if not pushed then
        civvaccess_shared.mapScope = nil
        civvaccess_shared.mapAnnouncer = nil
        civvaccess_shared.scannerDirection = nil
    end
end

function CityViewHexMap.push()
    pushHexMap()
end

-- Test seam: the hub-chord blocks are otherwise built only inside push,
-- which needs a live city.
CityViewHexMap._hubChordBlocks = hubChordBlocks

return CityViewHexMap
