-- F11 squad menu: an orchestrator BaseMenu listing the squads plus an "add
-- new squad" row, and a per-squad editor BaseMenu (pushed over it) for the
-- one squad's members and settings. Modeled on ScannerFavorites' custom-
-- category menus -- same pushed-editor idiom, same cached=false / setItems
-- liveness, same shared-EditBox rename field.
--
-- The per-squad editor (SquadMenuCore.openSquad) has a second entry point: the
-- map layer's Alt+Down opens it straight onto the focused squad, bypassing the
-- orchestrator. It stands alone there -- see the openSquad header.
--
-- Liveness. The editor's member rows are rebuilt via menu.setItems on every
-- removal so a removed unit's row disappears; engine squad mutations apply a
-- tick or more after the call, so those rebuilds wait for the engine through
-- SquadFocusCore.whenApplied rather than reading stale state. The orchestrator's
-- squad list is rebuilt via setItems on add / delete (the structural changes
-- to the list); a rename only changes a row's label, which the row's labelFn
-- re-reads live on re-exposure, so no list rebuild is needed there.
--
-- The engine holds membership and the synced per-unit end-mode; the roster
-- holds the squad's existence, name, escort flag, and intended wake mode.
-- Escort is read at move time (no engine push). The wake-mode cycler pushes
-- the new mode to every member through the seam so the engine state tracks
-- the roster intent.

SquadMenuCore = {}

local speak = SpeechPipeline.speakInterrupt

-- The live orchestrator handler, captured at open() so the editor's delete /
-- add paths can refresh its squad list after a structural change.
local _orch = nil

-- Forward declaration: buildSquadItems' delete path rebuilds the orchestrator
-- list, and buildTopItems' squad rows open the editor, so the two builders
-- reference each other. Defined below.
local buildTopItems

local function activePlayer()
    return Players[Game.GetActivePlayer()]
end

local function members(num)
    return EngineData.squadMembers(activePlayer(), num)
end

local function repMember(num)
    return members(num)[1]
end

-- A squad is moving when any live member is mid-move; the engine carries the
-- move on the unit, so it is read through a representative member.
local function squadIsMoving(num)
    local rep = repMember(num)
    return rep ~= nil and EngineData.squadIsMoving(rep)
end

-- Wipe the shared rename EditBox so the field announces the squad's current
-- name via valueFn rather than a name typed for a prior squad (the box keeps
-- a typing buffer GetText reads from). Mirrors ScannerFavorites.openEditor.
local function clearRenameBox()
    local box = Controls.CivVAccessSquadRenameEntry
    if box ~= nil then
        box:ClearString()
        box:SetText("")
    end
end

-- ===== Per-squad editor items =====

local function buildSquadItems(num)
    local items = {}

    -- Live member rows: Enter removes the unit and rebuilds the list so the
    -- removed row disappears. The removal lands a tick or more later, so the
    -- rebuild waits until the engine no longer has the unit in this squad.
    for _, member in ipairs(members(num)) do
        local unit = member
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = "unit:" .. unit:GetID(),
            labelFn = function()
                return SquadSpeech.unitRow(unit)
            end,
            onActivate = function(_, menu)
                local ownerID, unitID = unit:GetOwner(), unit:GetID()
                EngineData.removeFromSquad(unit)
                speak(Text.format("TXT_KEY_CIVVACCESS_SQUAD_REMOVED", SquadRoster.getName(num)))
                SquadFocusCore.whenApplied(function()
                    local u = Players[ownerID]:GetUnitByID(unitID)
                    return u == nil or EngineData.squadNumber(u) ~= num
                end, function()
                    menu.setItems(buildSquadItems(num))
                end, "remove unit " .. tostring(unitID) .. " from squad " .. tostring(num))
            end,
        })
    end

    -- Move: hand off to the map destination picker. The picker needs the
    -- cursor on the world map, so the menus (this editor and the orchestrator
    -- when open) are popped first; SquadMoveMode.enter then announces the
    -- squad and "choose destination", so no confirmation is spoken here.
    items[#items + 1] = BaseMenuItems.Text({
        textKey = "TXT_KEY_CIVVACCESS_SQUAD_MOVE_BUTTON",
        focusKey = "move",
        onActivate = function()
            HandlerStack.removeByName("SquadEditor", false)
            HandlerStack.removeByName("SquadMenu", false)
            SquadMoveMode.enter(num)
        end,
    })

    -- Cancel move: only present while the squad is actually moving. Cancels
    -- the engine move, then rebuilds the list so this row disappears (the
    -- squad is no longer moving) once the cancel lands a tick or more later.
    if squadIsMoving(num) then
        items[#items + 1] = BaseMenuItems.Text({
            textKey = "TXT_KEY_CIVVACCESS_SQUAD_CANCEL_MOVE",
            focusKey = "cancel",
            onActivate = function(_, menu)
                EngineData.cancelSquadMove(repMember(num))
                speak(Text.format("TXT_KEY_CIVVACCESS_SQUAD_MOVE_CANCELED", SquadRoster.getName(num)))
                SquadFocusCore.whenApplied(function()
                    return not squadIsMoving(num)
                end, function()
                    menu.setItems(buildSquadItems(num))
                end, "cancel move of squad " .. tostring(num))
            end,
        })
    end

    -- Escort-civilians toggle. Read at move time, so flipping it needs no
    -- engine push -- it only updates the roster.
    items[#items + 1] = BaseMenuItems.VirtualToggle({
        textKey = "TXT_KEY_CIVVACCESS_SQUAD_ESCORT",
        focusKey = "escort",
        getValue = function()
            return SquadRoster.getEscort(num)
        end,
        setValue = function(v)
            SquadRoster.setEscort(num, v)
        end,
    })

    -- Wake-mode cycler: sentry on arrival / wake on arrival / wake when all
    -- arrive (0/1/2). Each press advances the mode, re-pushes it to every
    -- member through the seam (the engine can't store a per-squad default),
    -- and speaks the new mode.
    items[#items + 1] = BaseMenuItems.Text({
        focusKey = "wake",
        labelFn = function()
            return Text.format(
                "TXT_KEY_CIVVACCESS_SQUAD_WAKE_LABEL",
                SquadSpeech.wakeModeName(SquadRoster.getWakeMode(num))
            )
        end,
        onActivate = function()
            local next = (SquadRoster.getWakeMode(num) + 1) % 3
            SquadRoster.setWakeMode(num, next)
            local rep = repMember(num)
            if rep ~= nil then
                EngineData.setSquadEndMovementMode(rep, next)
            end
            speak(Text.format("TXT_KEY_CIVVACCESS_SQUAD_WAKE_LABEL", SquadSpeech.wakeModeName(next)))
        end,
    })

    -- Rename. Reads the live name through valueFn (the focused EditBox's
    -- buffer is unreliable for display); priorCallback commits on Enter, and
    -- a blank result resets to the default "Squad N" via SquadRoster.rename.
    items[#items + 1] = BaseMenuItems.Textfield({
        controlName = "CivVAccessSquadRenameEntry",
        textKey = "TXT_KEY_MODDING_HEADING_NAME",
        focusKey = "rename",
        valueFn = function()
            return SquadRoster.getName(num)
        end,
        priorCallback = function(text, _, bIsEnter)
            if bIsEnter then
                SquadRoster.rename(num, text)
            end
        end,
    })

    -- Delete at the bottom: clear the engine-side membership, drop the roster
    -- entry (no renumber), pop the editor, and refresh the orchestrator list.
    items[#items + 1] = BaseMenuItems.Text({
        textKey = "TXT_KEY_CIVVACCESS_SQUAD_DELETE",
        focusKey = "delete",
        onActivate = function()
            local name = SquadRoster.getName(num)
            for _, unit in ipairs(members(num)) do
                EngineData.removeFromSquad(unit)
            end
            SquadRoster.delete(num)
            HandlerStack.removeByName("SquadEditor", false)
            if _orch ~= nil then
                _orch.setItems(buildTopItems())
            end
            speak(Text.format("TXT_KEY_CIVVACCESS_SQUAD_DELETED", name))
        end,
    })

    return items
end

-- Open one squad's editor. Reached two ways: Enter on an orchestrator row
-- (F11), and the map layer's Alt+Down straight onto the focused squad. The
-- editor stands alone -- its delete path guards the orchestrator refresh on
-- _orch ~= nil -- so opening it without the orchestrator on the stack is safe.
function SquadMenuCore.openSquad(num)
    clearRenameBox()
    local handler = BaseMenu.create({
        name = "SquadEditor",
        displayName = SquadRoster.getName(num),
        items = buildSquadItems(num),
        capturesAllInput = true,
        escapePops = true,
        escapeAnnounce = Text.key("TXT_KEY_CIVVACCESS_CANCELED"),
    })
    HandlerStack.push(handler)
end

-- ===== Orchestrator items =====

-- Forward-declared above (buildSquadItems references it in the delete path);
-- defined here.
buildTopItems = function()
    local items = {}
    for _, num in ipairs(SquadRoster.getList()) do
        local squadNum = num
        -- The row reads the full status (name first, then unit count, movement
        -- with destination, wake mode, escort); fullStatus leads with the name,
        -- so the row is the name followed by its status. Re-read live on
        -- re-exposure, so a move finishing or a member dying updates the row.
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = "squad:" .. squadNum,
            labelFn = function()
                return SquadSpeech.fullStatus(squadNum)
            end,
            onActivate = function()
                SquadMenuCore.openSquad(squadNum)
            end,
        })
    end
    items[#items + 1] = BaseMenuItems.Text({
        textKey = "TXT_KEY_CIVVACCESS_SQUAD_ADD_NEW",
        focusKey = "add",
        onActivate = function(_, menu)
            local num = SquadRoster.allocate()
            menu.setItems(buildTopItems())
            -- Land the cursor on the freshly created squad row so the next
            -- Enter opens it.
            local list = SquadRoster.getList()
            for i, n in ipairs(list) do
                if n == num then
                    menu.setIndex(i)
                    break
                end
            end
            speak(Text.format("TXT_KEY_CIVVACCESS_SQUAD_CREATED", SquadRoster.getName(num)))
        end,
    })
    return items
end

function SquadMenuCore.open()
    HandlerStack.removeByName("SquadMenu", false)
    local handler = BaseMenu.create({
        name = "SquadMenu",
        displayName = Text.key("TXT_KEY_CIVVACCESS_SQUAD_MENU_NAME"),
        items = buildTopItems(),
        capturesAllInput = true,
        escapePops = true,
        escapeAnnounce = Text.key("TXT_KEY_CIVVACCESS_CANCELED"),
    })
    _orch = handler
    HandlerStack.push(handler)
end
