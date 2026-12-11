-- Production queue sub-handler for the CityView accessibility hub. Owns:
--
-- - The slot-label composers (slotOneLabel for the currently-producing
--   item with its production meter percentage, slotNLabel for queued
--   slots without the meter). Both delegate to slotHelpText for the
--   per-item live contributions read (yields, abilities, strength,
--   specialist slots) sourced from InfoTooltipInclude's helpers, so
--   each slot announces what it will deliver -- not just the prose
--   description -- alongside its turns / percent line.
-- - The slot drill-in (Move up / Move down / Move to top / Move to
--   bottom / Remove / Back) with engine
--   net-message dispatch (GAMEMESSAGE_SWAP_ORDER / POP_ORDER) and the
--   rebuild that follows once the engine has applied the mutation.
-- - The Production handler itself (push), its item builder
--   (queue slots + queue-mode toggle + Choose Production + Purchase),
--   and the wrapped onActivate that rebuilds the slot list on a popup
--   pop-back via TickPump (the engine's queue mutation isn't visible
--   through GetOrderQueueLength until the next tick).
--
-- Exposes `CityViewProduction.push` for the hub to invoke from
-- buildHubItems. No other external surface; the orchestrator's
-- `CivVAccess_CityViewAccess` only reaches for `.push`.

CityViewProduction = {}

-- ===== Local helpers (duplicated from the orchestrator) =====
-- Both helpers are tiny; duplication beats exposing private state on a
-- shared module table here. Drift risk is low because each is one
-- engine-call deep.

local function isTurnActive()
    return Players[Game.GetActivePlayer()]:IsTurnActive()
end

-- Write-action guards. Duplicated from the orchestrator (same rationale --
-- shared module table would be more ceremony than it saves). isForeign
-- handles ownership; refuseIfNotActiveOwn speaks the foreign-refusal
-- message only when the city is actually somebody else's, and silently
-- blocks on viewing-mode-on-own (PuppetCityPopup peek, etc.) where saying
-- "you do not own this city" would be a lie. See the orchestrator file
-- for the full predicate-split rationale.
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

-- ===== Order metadata =====

local ORDER_INFO_TABLE = {
    [OrderTypes.ORDER_TRAIN] = function()
        return GameInfo.Units
    end,
    [OrderTypes.ORDER_CONSTRUCT] = function()
        return GameInfo.Buildings
    end,
    [OrderTypes.ORDER_CREATE] = function()
        return GameInfo.Projects
    end,
    [OrderTypes.ORDER_MAINTAIN] = function()
        return GameInfo.Processes
    end,
}

local function orderName(orderType, data1)
    local tableFn = ORDER_INFO_TABLE[orderType]
    if tableFn == nil then
        return ""
    end
    local info = tableFn()[data1]
    if info == nil then
        return ""
    end
    return Text.key(info.Description)
end

-- Live contributions + prose help for a queue slot, with cost replaced
-- by the slot's production-remaining figure. ProductionHelpText.forOrder
-- (includeCost=false) returns the helper's yield / strength / ability
-- breakdown plus the synthesized maintenance line and the prose Help,
-- without the helper's "Cost: X" line; we prepend a "Production
-- remaining" line computed against the slot's accumulated production
-- (zero on slot 2+, the engine's stored amount on slot 1) so the
-- player hears what's still owed against the item rather than the
-- item's full base cost. Processes (ORDER_MAINTAIN) skip the
-- remaining-line because they don't accumulate progress.

local function slotHelpText(orderType, data1, city, zeroIdx)
    local body = ProductionHelpText.forOrder(city, orderType, data1, false) or ""
    -- Only the head slot has accumulated production against it; queued
    -- slots show full needed because the engine doesn't pre-allocate
    -- progress to slot 2+.
    local remaining = ProductionHelpText.remainingLine(city, orderType, data1, zeroIdx == 0)
    if remaining == nil then
        return body
    end
    if body == "" then
        return remaining
    end
    return remaining .. "[NEWLINE]" .. body
end

local function slotTurnsLeft(city, orderType, data1, zeroIdx)
    if orderType == OrderTypes.ORDER_TRAIN then
        return city:GetUnitProductionTurnsLeft(data1, zeroIdx)
    elseif orderType == OrderTypes.ORDER_CONSTRUCT then
        return city:GetBuildingProductionTurnsLeft(data1, zeroIdx)
    elseif orderType == OrderTypes.ORDER_CREATE then
        return city:GetProjectProductionTurnsLeft(data1, zeroIdx)
    end
    return -1
end

local function isGeneratingProduction(city)
    return city:GetCurrentProductionDifferenceTimes100(false, false) > 0
end

-- Append the Vox Populi "(invested)" marker to the slot's name when the
-- building has had Gold invested in it, so it leads the slot's spoken line
-- (right after the name). Empty on vanilla and on non-building orders.
local function nameWithInvested(city, orderType, data1)
    local name = orderName(orderType, data1)
    local invested = ProductionHelpText.investedTag(city, orderType, data1)
    if invested ~= "" then
        return name .. ", " .. invested
    end
    return name
end

local function slotOneLabel(city, orderType, data1)
    local name = nameWithInvested(city, orderType, data1)
    local help = slotHelpText(orderType, data1, city, 0)
    if orderType == OrderTypes.ORDER_MAINTAIN then
        return Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT1_PROCESS", name, help)
    end
    local needed = city:GetProductionNeeded()
    local stored = city:GetProductionTimes100() / 100
    -- CP counts banked overflow toward the visible meter; without it the
    -- spoken percent understates what the screen shows there.
    if city.GetTotalOverflowProductionTimes100 ~= nil then
        stored = stored + city:GetTotalOverflowProductionTimes100() / 100
    end
    local pct = (needed > 0) and math.floor((stored / needed) * 100) or 0
    if isGeneratingProduction(city) then
        local turns = slotTurnsLeft(city, orderType, data1, 0)
        return Text.formatPlural("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT1_TRAIN", turns, name, turns, pct, help)
    end
    return Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT1_TRAIN_INFINITE", name, pct, help)
end

local function slotNLabel(city, displaySlot, zeroIdx, orderType, data1)
    local name = nameWithInvested(city, orderType, data1)
    if orderType == OrderTypes.ORDER_MAINTAIN then
        return Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT_PROCESS", displaySlot, name)
    end
    local help = slotHelpText(orderType, data1, city, zeroIdx)
    if isGeneratingProduction(city) then
        local turns = slotTurnsLeft(city, orderType, data1, zeroIdx)
        return Text.formatPlural("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT_TRAIN", turns, displaySlot, name, turns, help)
    end
    return Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_SLOT_TRAIN_INFINITE", displaySlot, name, help)
end

local buildProductionQueueItems -- forward; the mutation path rebuilds the queue list.

-- The live Production queue handler, so a slot mutation can rebuild it once
-- the engine has applied the change. A handle on the live menu, not game
-- state.
local queueHandler

-- Order identities currently in the city's queue, slot order.
local function queueSnapshot(city)
    local out = {}
    for i = 0, city:GetOrderQueueLength() - 1 do
        local orderType, data1 = city:GetOrderFromQueue(i)
        out[#out + 1] = tostring(orderType) .. ":" .. tostring(data1)
    end
    return out
end

local function sameQueue(a, b)
    if #a ~= #b then
        return false
    end
    for i = 1, #a do
        if a[i] ~= b[i] then
            return false
        end
    end
    return true
end

-- Upper bound on waiting for a queue net message to apply. Single player
-- applies within a frame or two; a multiplayer round trip takes longer.
local MUTATION_WAIT_TICKS = 120

-- After Move up / down / to top / to bottom / Remove. The net message only
-- changes the queue a tick or more later, so rebuilding at once would key
-- and announce the old order. Drop the drill-in silently, wait until the
-- live queue matches `expected` (the order list the mutation produces),
-- then rebuild the queue list with focus on `targetSlot` (1-based; the
-- moved item, or the removed slot's neighbour) and speak it after the
-- action's confirmation.
local function rebuildQueueAfterMutation(expected, targetSlot)
    HandlerStack.removeByName("CityView.ProdActions", false)
    local handler = queueHandler
    local ticks = 0
    local function settle()
        local city = UI.GetHeadSelectedCity()
        if city == nil or handler ~= queueHandler then
            return
        end
        if not sameQueue(queueSnapshot(city), expected) then
            ticks = ticks + 1
            if ticks < MUTATION_WAIT_TICKS then
                TickPump.runOnce(settle)
                return
            end
            Log.warn("CityViewProduction: queue did not reach the expected order; rebuilding from the live queue")
        end
        handler.setItems(buildProductionQueueItems(), nil, { silent = true })
        local slots = #expected
        if slots > 0 then
            handler.setIndex(math.max(1, math.min(targetSlot, slots)))
        end
        if HandlerStack.active() == handler then
            handler.announceCurrent(true)
        end
    end
    TickPump.runOnce(settle)
end

-- The order list after moving slot `from` to slot `to` (1-based).
local function movedQueue(city, from, to)
    local q = queueSnapshot(city)
    local item = table.remove(q, from)
    table.insert(q, to, item)
    return q
end

local function pushQueueSlotActions(zeroIdx, slotName)
    local items = {}

    local city = UI.GetHeadSelectedCity()
    if city == nil then
        return
    end
    local qLength = city:GetOrderQueueLength()
    local orderType, data1 = city:GetOrderFromQueue(zeroIdx)

    if zeroIdx > 0 then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_UP"),
            onActivate = function()
                if
                    refuseIfNotActiveOwn(UI.GetHeadSelectedCity(), "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION")
                then
                    return
                end
                if not isTurnActive() then
                    return
                end
                local expected = movedQueue(UI.GetHeadSelectedCity(), zeroIdx + 1, zeroIdx)
                Game.SelectedCitiesGameNetMessage(GameMessageTypes.GAMEMESSAGE_SWAP_ORDER, zeroIdx - 1)
                SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_UP"))
                rebuildQueueAfterMutation(expected, zeroIdx)
            end,
        })
    end

    if zeroIdx < qLength - 1 then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_DOWN"),
            onActivate = function()
                if
                    refuseIfNotActiveOwn(UI.GetHeadSelectedCity(), "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION")
                then
                    return
                end
                if not isTurnActive() then
                    return
                end
                local expected = movedQueue(UI.GetHeadSelectedCity(), zeroIdx + 1, zeroIdx + 2)
                Game.SelectedCitiesGameNetMessage(GameMessageTypes.GAMEMESSAGE_SWAP_ORDER, zeroIdx)
                SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_DOWN"))
                rebuildQueueAfterMutation(expected, zeroIdx + 2)
            end,
        })
    end

    -- Move to top / bottom: the engine has no relocate primitive, so each
    -- lifts/sinks the slot one position at a time via adjacent SWAP_ORDER
    -- (swapOrder(i) swaps slot i with i+1). The index sequence is fixed at
    -- send time and only the slot owner can mutate the queue, so every
    -- client applies the same replicated swaps in order -- MP-safe.
    if zeroIdx > 0 then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_TOP"),
            onActivate = function()
                if
                    refuseIfNotActiveOwn(UI.GetHeadSelectedCity(), "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION")
                then
                    return
                end
                if not isTurnActive() then
                    return
                end
                local expected = movedQueue(UI.GetHeadSelectedCity(), zeroIdx + 1, 1)
                for i = zeroIdx - 1, 0, -1 do
                    Game.SelectedCitiesGameNetMessage(GameMessageTypes.GAMEMESSAGE_SWAP_ORDER, i)
                end
                SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_TOP"))
                rebuildQueueAfterMutation(expected, 1)
            end,
        })
    end

    if zeroIdx < qLength - 1 then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVE_BOTTOM"),
            onActivate = function()
                if
                    refuseIfNotActiveOwn(UI.GetHeadSelectedCity(), "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION")
                then
                    return
                end
                if not isTurnActive() then
                    return
                end
                local last = UI.GetHeadSelectedCity():GetOrderQueueLength()
                local expected = movedQueue(UI.GetHeadSelectedCity(), zeroIdx + 1, last)
                for i = zeroIdx, last - 2 do
                    Game.SelectedCitiesGameNetMessage(GameMessageTypes.GAMEMESSAGE_SWAP_ORDER, i)
                end
                SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_MOVED_BOTTOM"))
                rebuildQueueAfterMutation(expected, last)
            end,
        })
    end

    -- Invest (Vox Populi): spend Gold to cut this building's production cost.
    -- Shown only when the engine allows an investment for it right now (VP on,
    -- a building, not already invested, affordable). Fires standalone -- no
    -- Choose Production / Purchase popup is opened.
    if BuildingInvest.canInvest(city, orderType, data1) then
        items[#items + 1] = BaseMenuItems.Text({
            labelFn = function()
                local c = UI.GetHeadSelectedCity()
                if c == nil then
                    return ""
                end
                return BuildingInvest.costLabel(c, data1)
            end,
            onActivate = function()
                local c = UI.GetHeadSelectedCity()
                if c == nil then
                    return
                end
                if refuseIfNotActiveOwn(c, "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION") then
                    return
                end
                if not isTurnActive() then
                    return
                end
                -- Gold on hand or a purchase cooldown can change between building
                -- this item and pressing it; re-check before committing.
                if not BuildingInvest.canInvest(c, orderType, data1) then
                    SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_BUTTON_DISABLED"))
                    return
                end
                -- Drop the drill-in silently first: the invest confirmation and
                -- its cost-reduction follow-up are the feedback. The queue list
                -- underneath re-reads the slot live, so its "(invested)" marker
                -- and reduced remaining surface on the next visit.
                HandlerStack.removeByName("CityView.ProdActions", false)
                BuildingInvest.perform(c, data1)
            end,
        })
    end

    items[#items + 1] = BaseMenuItems.Text({
        labelText = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_REMOVE"),
        onActivate = function()
            if refuseIfNotActiveOwn(UI.GetHeadSelectedCity(), "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION") then
                return
            end
            if not isTurnActive() then
                return
            end
            local expected = queueSnapshot(UI.GetHeadSelectedCity())
            table.remove(expected, zeroIdx + 1)
            Game.SelectedCitiesGameNetMessage(GameMessageTypes.GAMEMESSAGE_POP_ORDER, zeroIdx)
            SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_REMOVED"))
            rebuildQueueAfterMutation(expected, zeroIdx + 1)
        end,
    })

    items[#items + 1] = BaseMenuItems.Text({
        labelText = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_BACK"),
        onActivate = function()
            HandlerStack.removeByName("CityView.ProdActions", true)
        end,
    })

    CityViewHub.pushSub("ProdActions", Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_ACTIONS", slotName), items)
end

-- Rebuilt on every re-activation of the Production sub-handler so the slot
-- list matches the engine's queue after a Choose Production / Purchase popup
-- closes over it. Stable tags on the fixed-position entries let the re-
-- activation path restore the cursor onto the same role item after queue
-- length changes.
buildProductionQueueItems = function()
    local city = UI.GetHeadSelectedCity()
    if city == nil then
        return {}
    end

    local items = {}

    local qLength = city:GetOrderQueueLength()
    if qLength == 0 then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_EMPTY"),
            focusKey = "empty",
        })
    else
        -- Each slot is keyed by the order it held at build time, with an
        -- occurrence count so two queued copies of the same unit stay
        -- distinct; a reorder or removal then keeps focus on that order.
        local seen = {}
        for i = 0, qLength - 1 do
            local zeroIdx = i
            local displaySlot = i + 1
            local builtType, builtData = city:GetOrderFromQueue(zeroIdx)
            local orderId = tostring(builtType) .. ":" .. tostring(builtData)
            seen[orderId] = (seen[orderId] or 0) + 1
            local item = BaseMenuItems.Text({
                focusKey = "order:" .. orderId .. ":" .. seen[orderId],
                labelFn = function()
                    local c = UI.GetHeadSelectedCity()
                    if c == nil then
                        return ""
                    end
                    local orderType, data1 = c:GetOrderFromQueue(zeroIdx)
                    if orderType == nil or orderType == -1 then
                        return ""
                    end
                    if zeroIdx == 0 then
                        return slotOneLabel(c, orderType, data1)
                    end
                    return slotNLabel(c, displaySlot, zeroIdx, orderType, data1)
                end,
                -- Pedia resolves live: the slot's identity shifts when the
                -- user reorders or removes entries. Only ORDER_TRAIN and
                -- ORDER_CONSTRUCT map to pediable entries (units and
                -- buildings); projects and processes are skipped (they have
                -- no Civilopedia entry in vanilla).
                pediaNameFn = function()
                    local c = UI.GetHeadSelectedCity()
                    if c == nil then
                        return nil
                    end
                    local orderType, data1 = c:GetOrderFromQueue(zeroIdx)
                    if orderType ~= OrderTypes.ORDER_TRAIN and orderType ~= OrderTypes.ORDER_CONSTRUCT then
                        return nil
                    end
                    return orderName(orderType, data1)
                end,
                onActivate = function()
                    local c = UI.GetHeadSelectedCity()
                    if c == nil then
                        return
                    end
                    local orderType, data1 = c:GetOrderFromQueue(zeroIdx)
                    if orderType == nil or orderType == -1 then
                        return
                    end
                    local slotName = orderName(orderType, data1)
                    pushQueueSlotActions(zeroIdx, slotName)
                end,
            })
            items[#items + 1] = item
        end
    end

    -- Queue mode toggle. GetCheck() reads vanilla's checkbox state; SetCheck
    -- + OnHideQueue(newVal) writes and fires vanilla's handler so the
    -- chunk-local `productionQueueOpen` tracks too.
    local toggle = BaseMenuItems.Text({
        focusKey = "queue_mode",
        labelFn = function()
            local on = Controls.HideQueueButton ~= nil and Controls.HideQueueButton:IsChecked()
            local state = Text.key(on and "TXT_KEY_CIVVACCESS_CHECK_ON" or "TXT_KEY_CIVVACCESS_CHECK_OFF")
            return Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_QUEUE_MODE", state)
        end,
        onActivate = function(self, menu)
            -- Controls.HideQueueButton is a global UI flag, not per-city.
            -- Toggling from a spy-screen visit would mutate the user's own
            -- queue-mode setting permanently -- vanilla has no analogue
            -- (this toggle is mod-authored). Refuse on foreign; also block
            -- silently in viewing-mode-on-own peeks for the same reason.
            if refuseIfNotActiveOwn(UI.GetHeadSelectedCity(), "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION") then
                return
            end
            if Controls.HideQueueButton == nil then
                return
            end
            local newVal = not Controls.HideQueueButton:IsChecked()
            Controls.HideQueueButton:SetCheck(newVal)
            if type(OnHideQueue) == "function" then
                OnHideQueue(newVal)
            end
            SpeechPipeline.speak(self:announce(menu))
        end,
    })
    items[#items + 1] = toggle

    -- Automate Production (CP engines; the checkbox only exists in CP's
    -- XML, which doubles as the probe). CP hides it for puppets -- their
    -- production is engine-managed -- so the item isn't built there.
    if Controls.AutomateProduction ~= nil and not city:IsPuppet() then
        local automate = BaseMenuItems.Text({
            focusKey = "automate",
            labelFn = function()
                local c = UI.GetHeadSelectedCity()
                local on = (c ~= nil) and c:IsProductionAutomated()
                local state = Text.key(on and "TXT_KEY_CIVVACCESS_CHECK_ON" or "TXT_KEY_CIVVACCESS_CHECK_OFF")
                return Text.format("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_AUTOMATE", state)
            end,
            onActivate = function(self, menu)
                local c = UI.GetHeadSelectedCity()
                if c == nil then
                    return
                end
                if refuseIfNotActiveOwn(c, "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION") then
                    return
                end
                if not isTurnActive() then
                    return
                end
                local newVal = not c:IsProductionAutomated()
                Game.SelectedCitiesGameNetMessage(
                    GameMessageTypes.GAMEMESSAGE_DO_TASK,
                    TaskTypes.TASK_SET_AUTOMATED_PRODUCTION,
                    -1,
                    -1,
                    newVal,
                    false
                )
                Controls.AutomateProduction:SetCheck(newVal)
                -- Speak the updated label next tick so labelFn reads the
                -- post-commit state.
                TickPump.runOnce(function()
                    SpeechPipeline.speak(self:announce(menu))
                end)
            end,
        })
        items[#items + 1] = automate
    end

    local chooseProd = BaseMenuItems.Text({
        focusKey = "choose_production",
        labelText = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_CHOOSE"),
        onActivate = function()
            local c = UI.GetHeadSelectedCity()
            if c == nil then
                return
            end
            if refuseIfNotActiveOwn(c, "TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION") then
                return
            end
            -- CP disables both production buttons while the annex / puppet
            -- / raze choice on a fresh capture is pending. Silent, same as
            -- the disabled-button viewing-mode convention.
            if c.IsIgnoreCityForHappiness ~= nil and c:IsIgnoreCityForHappiness() then
                return
            end
            local queueModeOn = Controls.HideQueueButton ~= nil and Controls.HideQueueButton:IsChecked()
            Events.SerialEventGameMessagePopup({
                Type = ButtonPopupTypes.BUTTONPOPUP_CHOOSEPRODUCTION,
                Data1 = c:GetID(),
                Data2 = -1,
                Data3 = -1,
                Option1 = (queueModeOn and c:GetOrderQueueLength() > 0),
                Option2 = false,
            })
        end,
    })
    items[#items + 1] = chooseProd

    local purchase = BaseMenuItems.Text({
        focusKey = "purchase",
        labelText = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_PROD_PURCHASE"),
        onActivate = function()
            local c = UI.GetHeadSelectedCity()
            if c == nil then
                return
            end
            -- Foreign-only refuse: Venice (MayNotAnnex) can purchase in
            -- their own puppets even when UI.IsCityScreenViewingMode() is
            -- true, matching vanilla's g_bTheVeniceException at
            -- ProductionPopup.lua:91-92. Using refuseIfNotActiveOwn here
            -- would silently swallow Venice's purchase whenever the flag
            -- happened to be left on by a prior peek path. The popup's own
            -- gate (CivVAccess_ChooseProductionPopupAccess) enforces the
            -- Venice + Option2=true contract; non-Venice puppet attempts
            -- hit "puppet" and close from there.
            if isForeign(c) then
                refuseForeign("TXT_KEY_CIVVACCESS_CITYVIEW_FOREIGN_NO_PRODUCTION")
                return
            end
            -- See the choose-production gate: pending annex / puppet /
            -- raze choice disables purchasing too under CP.
            if c.IsIgnoreCityForHappiness ~= nil and c:IsIgnoreCityForHappiness() then
                return
            end
            local queueModeOn = Controls.HideQueueButton ~= nil and Controls.HideQueueButton:IsChecked()
            Events.SerialEventGameMessagePopup({
                Type = ButtonPopupTypes.BUTTONPOPUP_CHOOSEPRODUCTION,
                Data1 = c:GetID(),
                Data2 = -1,
                Data3 = -1,
                Option1 = (queueModeOn and c:GetOrderQueueLength() > 0),
                Option2 = true,
            })
        end,
    })
    items[#items + 1] = purchase

    return items
end

local function pushProductionQueue()
    local city = UI.GetHeadSelectedCity()
    if city == nil then
        return
    end

    local items = buildProductionQueueItems()

    local handler = BaseMenu.create({
        name = "CityView.Production",
        displayName = Text.key("TXT_KEY_CIVVACCESS_CITYVIEW_HUB_PRODUCTION"),
        items = items,
        escapePops = true,
        capturesAllInput = false,
    })

    -- Re-expose after a Choose Production / Purchase popup (or a slot drill-
    -- in) rebuilds the item list against the current queue; each item's
    -- focusKey keeps the cursor on the same order or role item when the
    -- queue length shifted the entries below it.
    --
    -- Deferred to next tick because Game.CityPushOrder's queue mutation
    -- isn't observable through city:GetOrderQueueLength() until the engine
    -- ticks past the current frame; a synchronous rebuild right after the
    -- popup hides reads qLen=0 and produces the same empty-queue list.
    -- origOnActivate still runs first so the cursor item announces now
    -- from the old list -- fixed-position entries (choose / purchase /
    -- toggle) carry identical labels across the rebuild, and the user's
    -- cursor can only sit on one of those when returning from the popup.
    -- First open (_initialized=false) skips the rebuild because
    -- pushProductionQueue built items fresh against the live queue a
    -- moment earlier.
    local origOnActivate = handler.onActivate
    handler.onActivate = function()
        local wasInitialized = handler._initialized
        origOnActivate()
        if not wasInitialized then
            return
        end
        TickPump.runOnce(function()
            handler.setItems(buildProductionQueueItems())
        end)
    end

    queueHandler = handler
    HandlerStack.push(handler)
end

function CityViewProduction.push()
    pushProductionQueue()
end

return CityViewProduction
