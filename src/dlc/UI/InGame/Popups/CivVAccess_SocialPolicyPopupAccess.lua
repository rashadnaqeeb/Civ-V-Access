-- SocialPolicyPopup accessibility. BUTTONPOPUP_CHOOSEPOLICY wraps the BNW
-- social-policy screen as a tabbed BaseMenu: Policies (9 classical branches,
-- each drillable for its policies in unlock-order), left out on a screen
-- without the policies part, and Ideology (3 level groups of tenet slots, plus
-- public opinion and switch-ideology). The Ideology tab is a no-op "not yet
-- embraced" placeholder when the player has no ideology, and a disabled
-- notice when GAMEOPTION_NO_POLICIES is set.
--
-- Conquest of the New World Deluxe runs this wrapper inside its own copy of
-- the screen, which is the ideology part alone: it has no policy confirm, so
-- there is no Policies tab, and no public opinion or switch-ideology
-- controls, so those rows are left out.
--
-- Pure helpers (branch status, tier ordering, slot gating, speech composition,
-- preamble) live in CivVAccess_SocialPolicyLogic for offline-test coverage.
-- This file owns install-side wiring: item builders, activation dispatch,
-- confirm-sub pushes for the four game overlays (PolicyConfirm, ChooseTenet,
-- TenetConfirm, ChangeIdeologyConfirm), event listeners, and the priorShowHide
-- wrap that cleans up subs on hide.
--
-- Confirm subs are local helpers rather than ChooseConfirmSub because this
-- screen has no Controls.ConfirmText (ChooseConfirmSub's preamble source) and
-- its button names are Yes/No (not ConfirmYes/ConfirmNo). Each helper spells
-- out its overlay's Yes/No control names and hides the overlay on every exit
-- path via onDeactivate so Esc/No/Yes all leave a clean state.
--
-- popupInfo.Data2 == 2 opens to the Ideology tab. The SerialEventGameMessagePopup
-- listener captures that into _openToIdeologyTab and calls setInitialTabIndex
-- before install's onShow runs (the listener fires synchronously during the
-- base OnPopupMessage dispatch, well before UIManager:QueuePopup's ShowHide).
--
-- Load-from-game: popup Contexts re-initialize, so the listeners register
-- fresh on every include with no install-once guards. Dead prior-game
-- listeners throw on first global access and the engine catches them per-
-- listener; the current live one fires.

include("CivVAccess_PopupBoot")
include("CivVAccess_SocialPolicyLogic")

local priorInput = InputHandler
local priorShowHide = ShowHideHandler

-- No Policies tab on a screen without the policy confirm, as in Conquest of
-- the New World Deluxe's ideology-only copy; the Ideology tab is then the
-- only one.
local TAB_POLICIES = Controls.PolicyConfirm ~= nil and 1 or nil
local TAB_IDEOLOGY = TAB_POLICIES ~= nil and 2 or 1

local SUB_POLICY_CONFIRM = "PolicyConfirm"
local SUB_TENET_PICKER = "TenetPicker"
local SUB_TENET_CONFIRM = "TenetConfirm"
local SUB_CHANGE_IDEOLOGY = "ChangeIdeologyConfirm"

-- Set by the SerialEventGameMessagePopup listener when popupInfo.Data2 == 2.
-- Read by onShow (via setInitialTabIndex) and cleared so subsequent opens
-- without Data2=2 don't inherit the flag.
local _openToIdeologyTab = false

-- Espionage diplomat read-only view (VP-only). The diplomat panel fires
-- BUTTONPOPUP_CHOOSEPOLICY with Data3=1 and Data4=the rival player, repointing
-- the screen to that civ. Captured by the popup listener; while set, every
-- read uses the rival player and every commit path is suppressed. Reset on
-- every CHOOSEPOLICY open (the else branch), so a normal own-screen open never
-- inherits a stale rival.
local _espionageView = false
local _viewPlayerID = -1

local mainHandler

local function currentPlayer()
    if _espionageView and _viewPlayerID >= 0 then
        return Players[_viewPlayerID]
    end
    return Players[Game.GetActivePlayer()]
end

-- Spoken when the user activates an item the read-only spy view cannot change.
local function announceReadOnly()
    SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_FOREIGN_VIEW_READONLY"))
end

local function currentIdeology()
    local player = currentPlayer()
    if player == nil then
        return -1
    end
    return player:GetLateGamePolicyTree()
end

-- ========== Civilopedia anchors ==========
--
-- Pedia indexes individual policies by Description (CivilopediaScreen line
-- 931). Branches aren't direct articles, but every branch's FreePolicy IS
-- one and represents the branch in the pedia (the unlock-policy describes
-- the branch's identity), so the FreePolicy's Description is the right
-- anchor for branch-level rows.

local function branchPediaForRow(branch)
    if branch == nil then
        return nil
    end
    if branch.FreePolicy ~= nil then
        local opener = GameInfo.Policies[branch.FreePolicy]
        if opener ~= nil then
            return opener.Description
        end
    end
    return Text.key(branch.Description)
end

-- Pedia anchor for the active player's ideology branch (Freedom / Order /
-- Autocracy). Returns nil before an ideology is chosen; callers wire this
-- only on items that exist after that point.
local function ideologyBranchPedia()
    local id = currentIdeology()
    if id < 0 then
        return nil
    end
    return branchPediaForRow(GameInfo.PolicyBranchTypes[id])
end

-- Pedia anchor for a tenet slot. Filled slots pedia to the adopted
-- tenet's article; empty slots fall back to the ideology branch so Ctrl+I
-- still says something useful while planning the next pick. pediaNameFn
-- because the slot's filled state can change between activations.
local function tenetSlotPedia(level, slotIndex)
    local player = currentPlayer()
    if player == nil then
        return nil
    end
    local id = currentIdeology()
    if id < 0 then
        return nil
    end
    local tenetID = player:GetTenet(id, level, slotIndex)
    if tenetID >= 0 then
        local row = GameInfo.Policies[tenetID]
        if row ~= nil then
            return row.Description
        end
    end
    return branchPediaForRow(GameInfo.PolicyBranchTypes[id])
end

-- ========== Confirm subs ==========
--
-- Each overlay is a child of the SocialPolicyPopup Context toggled by the base
-- code's SetHide calls. Our sub doesn't own the visual state — the game's own
-- OnYes/OnNo handles that when the user commits via the sub. onDeactivate
-- redundantly hides the overlay as a backstop for the Esc path (where no base
-- callback runs).

local function pushPolicyConfirm(name, isBranch, successKey)
    local promptKey = isBranch and "TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_OPEN_BRANCH"
        or "TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_ADOPT_POLICY"
    local sub = BaseMenu.create({
        name = SUB_POLICY_CONFIRM,
        displayName = Text.key("TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_CONFIRM"),
        preamble = Text.format(promptKey, name),
        capturesAllInput = true,
        escapePops = true,
        escapeAnnounce = Text.key("TXT_KEY_CIVVACCESS_CANCELED"),
        items = {
            BaseMenuItems.Button({
                controlName = "Yes",
                textKey = "TXT_KEY_YES_BUTTON",
                activate = function()
                    HandlerStack.removeByName(SUB_POLICY_CONFIRM, false)
                    -- Confirm first: the commit's rebuild speaks a moved
                    -- focus and a changed preamble, which follow it.
                    SpeechPipeline.speak(Text.format(successKey, name))
                    local ok, err = pcall(OnYes)
                    if not ok then
                        Log.error("SocialPolicyPopupAccess OnYes failed: " .. tostring(err))
                    end
                end,
            }),
            BaseMenuItems.Button({
                controlName = "No",
                textKey = "TXT_KEY_NO_BUTTON",
                activate = function()
                    HandlerStack.removeByName(SUB_POLICY_CONFIRM, true)
                    local ok, err = pcall(OnNo)
                    if not ok then
                        Log.error("SocialPolicyPopupAccess OnNo failed: " .. tostring(err))
                    end
                end,
            }),
        },
    })
    sub.onDeactivate = function()
        if Controls.PolicyConfirm ~= nil then
            Controls.PolicyConfirm:SetHide(true)
        end
        if Controls.BGBlock ~= nil then
            Controls.BGBlock:SetHide(false)
        end
    end
    HandlerStack.push(sub)
end

local function pushTenetConfirm(name)
    local sub = BaseMenu.create({
        name = SUB_TENET_CONFIRM,
        displayName = Text.key("TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_CONFIRM"),
        preamble = Text.format("TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_ADOPT_TENET", name),
        capturesAllInput = true,
        escapePops = true,
        escapeAnnounce = Text.key("TXT_KEY_CIVVACCESS_CANCELED"),
        items = {
            BaseMenuItems.Button({
                controlName = "TenetConfirmYes",
                textKey = "TXT_KEY_YES_BUTTON",
                activate = function()
                    HandlerStack.removeByName(SUB_TENET_CONFIRM, false)
                    local ok, err = pcall(OnTenetConfirmYes)
                    if not ok then
                        Log.error("SocialPolicyPopupAccess OnTenetConfirmYes failed: " .. tostring(err))
                    end
                    HandlerStack.removeByName(SUB_TENET_PICKER, true)
                    SpeechPipeline.speak(Text.format("TXT_KEY_CIVVACCESS_SOCIALPOLICY_ADOPTED_TENET", name))
                end,
            }),
            BaseMenuItems.Button({
                controlName = "TenetConfirmNo",
                textKey = "TXT_KEY_NO_BUTTON",
                activate = function()
                    HandlerStack.removeByName(SUB_TENET_CONFIRM, true)
                    local ok, err = pcall(OnTenetConfirmNo)
                    if not ok then
                        Log.error("SocialPolicyPopupAccess OnTenetConfirmNo failed: " .. tostring(err))
                    end
                end,
            }),
        },
    })
    sub.onDeactivate = function()
        if Controls.TenetConfirm ~= nil then
            Controls.TenetConfirm:SetHide(true)
        end
    end
    HandlerStack.push(sub)
end

local function pushTenetPicker(level)
    local player = currentPlayer()
    local ideologyID = currentIdeology()
    if player == nil or ideologyID < 0 then
        return
    end
    local available = player:GetAvailableTenets(level) or {}
    local items = {}
    for _, tenetID in ipairs(available) do
        local tenetRow = GameInfo.Policies[tenetID]
        if tenetRow ~= nil then
            local id = tenetID
            local row = tenetRow
            local name = Text.key(row.Description)
            items[#items + 1] = BaseMenuItems.Choice({
                labelText = SocialPolicyLogic.buildTenetPickerChoice(row),
                sectionsFn = function()
                    return SocialPolicyLogic.buildTenetPickerSections(row)
                end,
                activate = function()
                    local ok, err = pcall(ChooseTenet, id, row.Description)
                    if not ok then
                        Log.error("SocialPolicyPopupAccess ChooseTenet failed: " .. tostring(err))
                        return
                    end
                    pushTenetConfirm(name)
                end,
                -- Ctrl+I jumps to the tenet's pedia article. The Civilopedia
                -- queues at eUtmost which hides SocialPolicyPopup, and our
                -- ShowHide cleanup tears down this picker (and fires the
                -- engine's OnCancel via onDeactivate). After closing the
                -- pedia the user lands back on the slot they activated and
                -- presses Enter to reopen the picker if they want to pick
                -- a different tenet -- accepted UX cost in exchange for any
                -- in-flow access to the tenet's article.
                pediaName = row.Description,
            })
        end
    end
    if #items == 0 then
        items[#items + 1] = BaseMenuItems.Text({
            labelText = Text.key("TXT_KEY_CIVVACCESS_SOCIALPOLICY_NO_TENETS"),
        })
    end
    local sub = BaseMenu.create({
        name = SUB_TENET_PICKER,
        displayName = Text.key("TXT_KEY_CIVVACCESS_SOCIALPOLICY_TENET_PICKER"),
        items = items,
        capturesAllInput = true,
        escapePops = true,
        escapeAnnounce = Text.key("TXT_KEY_CIVVACCESS_CANCELED"),
    })
    sub.onDeactivate = function()
        if Controls.ChooseTenet ~= nil then
            Controls.ChooseTenet:SetHide(true)
        end
        local ok, err = pcall(OnCancel)
        if not ok then
            Log.error("SocialPolicyPopupAccess OnCancel failed: " .. tostring(err))
        end
    end
    HandlerStack.push(sub)
end

local function pushChangeIdeologyConfirm()
    local sub = BaseMenu.create({
        name = SUB_CHANGE_IDEOLOGY,
        displayName = Text.key("TXT_KEY_CIVVACCESS_SCREEN_CHOOSE_CONFIRM"),
        -- LabelConfirmChangeIdeology is populated by ChooseChangeIdeology()
        -- with a full localized sentence (anarchy turns, tenet count delta,
        -- preferred ideology name, unhappiness). Speaking it verbatim gives
        -- the user all the info a sighted player sees.
        preamble = function()
            if Controls.LabelConfirmChangeIdeology ~= nil then
                local ok, text = pcall(function()
                    return Controls.LabelConfirmChangeIdeology:GetText()
                end)
                if ok and text ~= nil and text ~= "" then
                    return tostring(text)
                end
            end
            return Text.key("TXT_KEY_CIVVACCESS_SOCIALPOLICY_CONFIRM_SWITCH_IDEOLOGY")
        end,
        capturesAllInput = true,
        escapePops = true,
        escapeAnnounce = Text.key("TXT_KEY_CIVVACCESS_CANCELED"),
        items = {
            BaseMenuItems.Button({
                controlName = "ChangeIdeologyConfirmYes",
                textKey = "TXT_KEY_YES_BUTTON",
                activate = function()
                    HandlerStack.removeByName(SUB_CHANGE_IDEOLOGY, false)
                    -- Confirm first, as for adopting a policy.
                    SpeechPipeline.speak(Text.key("TXT_KEY_CIVVACCESS_SOCIALPOLICY_SWITCHED"))
                    local ok, err = pcall(OnChangeIdeologyConfirmYes)
                    if not ok then
                        Log.error("SocialPolicyPopupAccess OnChangeIdeologyConfirmYes failed: " .. tostring(err))
                    end
                end,
            }),
            BaseMenuItems.Button({
                controlName = "ChangeIdeologyConfirmNo",
                textKey = "TXT_KEY_NO_BUTTON",
                activate = function()
                    HandlerStack.removeByName(SUB_CHANGE_IDEOLOGY, true)
                    local ok, err = pcall(OnChangeIdeologyConfirmNo)
                    if not ok then
                        Log.error("SocialPolicyPopupAccess OnChangeIdeologyConfirmNo failed: " .. tostring(err))
                    end
                end,
            }),
        },
    })
    sub.onDeactivate = function()
        if Controls.ChangeIdeologyConfirm ~= nil then
            Controls.ChangeIdeologyConfirm:SetHide(true)
        end
    end
    HandlerStack.push(sub)
end

-- ========== Activation dispatch ==========

local function activatePolicy(policyRow, branchRow)
    if _espionageView then
        announceReadOnly()
        return
    end
    local player = currentPlayer()
    if player == nil then
        return
    end
    -- IsPolicyBlocked gate is load-bearing: game's PolicySelected fires
    -- BUTTONPOPUP_CONFIRM_POLICY_BRANCH_SWITCH when a policy is adoptable but
    -- blocked by an active opposing branch. That path does not set
    -- m_gPolicyID or show Controls.PolicyConfirm, so pushing our confirm sub
    -- unconditionally would land Yes on a stale m_gPolicyID. Skip the blocked
    -- path entirely; the user already hears "blocked" via policyStatus.
    if not player:CanAdoptPolicy(policyRow.ID) or player:IsPolicyBlocked(policyRow.ID) then
        return
    end
    local name = Text.key(policyRow.Description)
    local ok, err = pcall(PolicySelected, policyRow.ID)
    if not ok then
        Log.error("SocialPolicyPopupAccess PolicySelected failed: " .. tostring(err))
        return
    end
    pushPolicyConfirm(name, false, "TXT_KEY_CIVVACCESS_SOCIALPOLICY_ADOPTED")
end

local function activateBranchUnlock(branchRow)
    if _espionageView then
        announceReadOnly()
        return
    end
    local player = currentPlayer()
    if player == nil then
        return
    end
    if not player:CanUnlockPolicyBranch(branchRow.ID) or player:IsPolicyBranchBlocked(branchRow.ID) then
        return
    end
    local name = Text.key(branchRow.Description)
    local ok, err = pcall(PolicyBranchSelected, branchRow.ID)
    if not ok then
        Log.error("SocialPolicyPopupAccess PolicyBranchSelected failed: " .. tostring(err))
        return
    end
    pushPolicyConfirm(name, true, "TXT_KEY_CIVVACCESS_SOCIALPOLICY_OPENED")
end

local function activateSlot(level, slotIndex)
    if _espionageView then
        announceReadOnly()
        return
    end
    local player = currentPlayer()
    if player == nil then
        return
    end
    local ideologyID = currentIdeology()
    if ideologyID < 0 then
        return
    end
    local status = SocialPolicyLogic.slotStatus(player, ideologyID, level, slotIndex)
    if status ~= "available" then
        return
    end
    local ok, err = pcall(TenetSelect, level * 10 + slotIndex)
    if not ok then
        Log.error("SocialPolicyPopupAccess TenetSelect failed: " .. tostring(err))
        return
    end
    pushTenetPicker(level)
end

local function activateSwitchIdeology()
    if _espionageView then
        announceReadOnly()
        return
    end
    if Controls.SwitchIdeologyButton:IsDisabled() then
        return
    end
    local ok, err = pcall(ChooseChangeIdeology)
    if not ok then
        Log.error("SocialPolicyPopupAccess ChooseChangeIdeology failed: " .. tostring(err))
        return
    end
    pushChangeIdeologyConfirm()
end

-- ========== Branch drill-in items ==========

local function buildBranchChildren(branchRow)
    local items = {}
    local opener, interior, finisher = SocialPolicyLogic.sortBranchPolicies(branchRow)
    local branch = branchRow

    -- "Open branch" item when the branch can be unlocked right now. Lives at
    -- the top of the drill so the user encounters it first on entry. Omitted
    -- in the read-only spy view (no commit).
    local player = currentPlayer()
    if
        not _espionageView
        and player ~= nil
        and not player:IsPolicyBranchUnlocked(branch.ID)
        and player:CanUnlockPolicyBranch(branch.ID)
        and not player:IsPolicyBranchBlocked(branch.ID)
    then
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = "openBranch",
            labelFn = function()
                return Text.format("TXT_KEY_CIVVACCESS_SOCIALPOLICY_OPEN_BRANCH_ITEM", Text.key(branch.Description))
            end,
            onActivate = function()
                activateBranchUnlock(branch)
            end,
            pediaName = branchPediaForRow(branch),
        })
    end

    if opener ~= nil then
        local op = opener
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = op.Type,
            labelFn = function()
                return SocialPolicyLogic.buildPolicySpeech(currentPlayer(), op, branch, _espionageView)
            end,
            sectionsFn = function()
                return SocialPolicyLogic.buildPolicySections(currentPlayer(), op, branch, _espionageView)
            end,
            pediaName = op.Description,
        })
    end

    for _, policy in ipairs(interior) do
        local pol = policy
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = pol.Type,
            labelFn = function()
                return SocialPolicyLogic.buildPolicySpeech(currentPlayer(), pol, branch, _espionageView)
            end,
            sectionsFn = function()
                return SocialPolicyLogic.buildPolicySections(currentPlayer(), pol, branch, _espionageView)
            end,
            onActivate = function()
                activatePolicy(pol, branch)
            end,
            pediaName = pol.Description,
        })
    end

    if finisher ~= nil then
        local fin = finisher
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = fin.Type,
            labelFn = function()
                return SocialPolicyLogic.buildPolicySpeech(currentPlayer(), fin, branch, _espionageView)
            end,
            sectionsFn = function()
                return SocialPolicyLogic.buildPolicySections(currentPlayer(), fin, branch, _espionageView)
            end,
            pediaName = fin.Description,
        })
    end

    return items
end

-- ========== Ideology slot items ==========

local function buildLevelChildren(level)
    local items = {}
    local slotCount = SocialPolicyLogic.IDEOLOGY_LEVEL_SLOTS[level]
    for slotIndex = 1, slotCount do
        local lvl = level
        local idx = slotIndex
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = idx,
            labelFn = function()
                local ideologyID = currentIdeology()
                if ideologyID < 0 then
                    return ""
                end
                return SocialPolicyLogic.buildSlotSpeech(currentPlayer(), ideologyID, lvl, idx, _espionageView)
            end,
            -- Filled slots flatten the tenet's multi-line effect into one
            -- format string; section review keeps each effect line discrete.
            -- Returns nil for empty / blocked slots so the auto-split handles
            -- those short single-line forms.
            sectionsFn = function()
                local ideologyID = currentIdeology()
                if ideologyID < 0 then
                    return nil
                end
                return SocialPolicyLogic.buildSlotSections(currentPlayer(), ideologyID, lvl, idx, _espionageView)
            end,
            onActivate = function()
                activateSlot(lvl, idx)
            end,
            pediaNameFn = function()
                return tenetSlotPedia(lvl, idx)
            end,
        })
    end
    return items
end

-- ========== Tab item builders ==========

local function closeItem()
    return BaseMenuItems.Button({
        controlName = "CloseButton",
        focusKey = "close",
        textKey = "TXT_KEY_CLOSE",
        activate = function()
            OnClose()
        end,
    })
end

local function buildPoliciesTabItems()
    local items = {}
    for _, branch in ipairs(SocialPolicyLogic.classicalBranches()) do
        local br = branch
        -- focusKeys: EventPoliciesDirty rebuilds both tabs while the player
        -- is drilled into a branch or level (adopting a policy removes the
        -- branch's open item; adopting a tenet changes slot rows).
        items[#items + 1] = BaseMenuItems.Group({
            focusKey = br.Type,
            labelFn = function()
                return SocialPolicyLogic.buildBranchSpeech(currentPlayer(), br, _espionageView)
            end,
            sectionsFn = function()
                return SocialPolicyLogic.buildBranchSections(currentPlayer(), br, _espionageView)
            end,
            itemsFn = function()
                return buildBranchChildren(br)
            end,
            cached = false,
            pediaName = branchPediaForRow(br),
        })
    end
    items[#items + 1] = closeItem()
    return items
end

local function buildIdeologyTabItems()
    if Game.IsOption ~= nil and GameOptionTypes ~= nil and Game.IsOption(GameOptionTypes.GAMEOPTION_NO_POLICIES) then
        return {
            BaseMenuItems.Text({
                labelText = Text.key("TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_DISABLED"),
            }),
            closeItem(),
        }
    end

    local ideologyID = currentIdeology()
    if ideologyID < 0 then
        local items = {
            BaseMenuItems.Text({
                labelText = Text.key("TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_NOT_STARTED"),
            }),
        }
        -- Vox Populi can gate ideologies on a total policy count; surface the
        -- countdown when that threshold is configured (CP-only define and
        -- string; default -1 leaves needed negative, so the guard hides it).
        if Game.IsCustomModOption ~= nil and GameDefines.IDEOLOGY_UNLOCK_NUM_POLICIES_NEEDED ~= nil then
            local player = currentPlayer()
            if player ~= nil then
                local needed = GameDefines.IDEOLOGY_UNLOCK_NUM_POLICIES_NEEDED - player:GetNumPolicies(true, true)
                if needed > 0 then
                    items[#items + 1] = BaseMenuItems.Text({
                        labelText = TextFilter.filter(
                            Text.format("TXT_KEY_POLICYSCREEN_POLICIES_NEEDED_UNTIL_IDEOLOGY", needed)
                        ),
                    })
                end
            end
        end
        items[#items + 1] = closeItem()
        return items
    end

    local items = {}
    local levelKeys = {
        "TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_LEVEL_1",
        "TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_LEVEL_2",
        "TXT_KEY_CIVVACCESS_SOCIALPOLICY_IDEOLOGY_LEVEL_3",
    }
    local ideologyPedia = ideologyBranchPedia()
    for level = 1, 3 do
        local lvl = level
        items[#items + 1] = BaseMenuItems.Group({
            focusKey = "level" .. lvl,
            labelText = Text.key(levelKeys[level]),
            itemsFn = function()
                return buildLevelChildren(lvl)
            end,
            cached = false,
            pediaName = ideologyPedia,
        })
    end

    if Controls.PublicOpinion ~= nil then
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = "opinion",
            labelFn = function()
                local player = currentPlayer()
                if player == nil then
                    return ""
                end
                return SocialPolicyLogic.buildPublicOpinionSpeech(player)
            end,
            pediaName = "TXT_KEY_SOCIALPOLICY_IDEOLOGY_HEADING3_TITLE",
        })
    end

    -- Switch-ideology is a commit action, omitted in the read-only spy view.
    if not _espionageView and Controls.SwitchIdeologyButton ~= nil then
        items[#items + 1] = BaseMenuItems.Text({
            focusKey = "switchIdeology",
            labelFn = function()
                if Controls.SwitchIdeologyButton:IsDisabled() then
                    return Text.key("TXT_KEY_CIVVACCESS_SOCIALPOLICY_SWITCH_IDEOLOGY_DISABLED")
                end
                return Text.key("TXT_KEY_CIVVACCESS_SOCIALPOLICY_SWITCH_IDEOLOGY")
            end,
            onActivate = function()
                activateSwitchIdeology()
            end,
            pediaName = "TXT_KEY_SOCIALPOLICY_IDEOLOGY_HEADING3_TITLE",
        })
    end

    items[#items + 1] = closeItem()
    return items
end

-- ========== Lifecycle ==========

-- Wrap the base game's ShowHideHandler so that on hide we pop any sub
-- handlers we pushed before the install's outer wrapper removes the main
-- handler. Otherwise orphan subs stay on the stack and steal input from
-- whatever comes next (baseline, scanner, a re-opened popup).
local function wrappedPriorShowHide(bIsHide, bIsInit)
    if bIsHide then
        HandlerStack.removeByName(SUB_TENET_CONFIRM, false)
        HandlerStack.removeByName(SUB_TENET_PICKER, false)
        HandlerStack.removeByName(SUB_POLICY_CONFIRM, false)
        HandlerStack.removeByName(SUB_CHANGE_IDEOLOGY, false)
    end
    if priorShowHide ~= nil then
        local ok, err = pcall(priorShowHide, bIsHide, bIsInit)
        if not ok then
            Log.error("SocialPolicyPopupAccess prior ShowHide failed: " .. tostring(err))
        end
    end
end

local tabs = {}
if TAB_POLICIES ~= nil then
    tabs[TAB_POLICIES] = { name = "TXT_KEY_CIVVACCESS_SOCIALPOLICY_TAB_POLICIES", items = {} }
end
tabs[TAB_IDEOLOGY] = { name = "TXT_KEY_CIVVACCESS_SOCIALPOLICY_TAB_IDEOLOGY", items = {} }

mainHandler = BaseMenu.install(ContextPtr, {
    name = "SocialPolicyPopup",
    displayName = Text.key("TXT_KEY_CIVVACCESS_SCREEN_SOCIAL_POLICY"),
    preamble = function()
        -- The spy view suppresses the culture / cost / turns / free-pick
        -- preamble, matching the sighted espionage screen which blanks them.
        if _espionageView then
            return ""
        end
        local player = currentPlayer()
        if player == nil then
            return ""
        end
        return SocialPolicyLogic.buildPreamble(player)
    end,
    priorInput = priorInput,
    priorShowHide = wrappedPriorShowHide,
    onShow = function(handler)
        -- Title carries the rival's civ name in the spy view; reset to the
        -- own-screen title otherwise (the field persists across opens).
        if _espionageView and _viewPlayerID >= 0 then
            handler.displayName = Text.format(
                "TXT_KEY_CIVVACCESS_SOCIALPOLICY_FOREIGN_TITLE",
                Text.key(Players[_viewPlayerID]:GetCivilizationShortDescription())
            )
        else
            handler.displayName = Text.key("TXT_KEY_CIVVACCESS_SCREEN_SOCIAL_POLICY")
        end
        handler.setInitialTabIndex((_openToIdeologyTab or TAB_POLICIES == nil) and TAB_IDEOLOGY or TAB_POLICIES)
        _openToIdeologyTab = false
        -- _initialized survives the hide only on a Ctrl+I pedia round trip;
        -- rebuilding then would collapse the user's drill-in to the branch /
        -- level heading. Data changes still land through EventPoliciesDirty.
        if not handler._initialized then
            if TAB_POLICIES ~= nil then
                handler.setItems(buildPoliciesTabItems(), TAB_POLICIES)
            end
            handler.setItems(buildIdeologyTabItems(), TAB_IDEOLOGY)
        end
    end,
    tabs = tabs,
})

-- ========== Event listeners ==========
--
-- No install-once guards (CLAUDE.md rule): popup Contexts re-initialize on
-- load-from-game, so listeners register fresh on every include. Dead
-- prior-game listeners throw on global-access and the engine catches them
-- per-listener; the current live one fires.

Events.SerialEventGameMessagePopup.Add(function(popupInfo)
    if popupInfo.Type ~= ButtonPopupTypes.BUTTONPOPUP_CHOOSEPOLICY then
        return
    end
    _openToIdeologyTab = (popupInfo.Data2 == 2)
    -- VP espionage diplomat view: Data3>0 repoints the screen to the rival
    -- player in Data4. Reset on every open so a normal own-screen open clears
    -- a prior rival. Data3 is nil on vanilla, where this path never fires.
    if popupInfo.Data3 ~= nil and popupInfo.Data3 > 0 then
        _espionageView = true
        _viewPlayerID = popupInfo.Data4
    else
        _espionageView = false
        _viewPlayerID = -1
    end
end)

-- A side effect of the player's adopt / switch, which may fire inside that
-- key's handling: its speech follows the confirmation instead of cutting it.
local function onPoliciesDirty()
    if ContextPtr:IsHidden() then
        return
    end
    if TAB_POLICIES ~= nil then
        local ok1, err1 = pcall(function()
            mainHandler.setItems(buildPoliciesTabItems(), TAB_POLICIES)
        end)
        if not ok1 then
            Log.error("SocialPolicyPopupAccess Dirty/Policies rebuild failed: " .. tostring(err1))
        end
    end
    local ok2, err2 = pcall(function()
        mainHandler.setItems(buildIdeologyTabItems(), TAB_IDEOLOGY)
    end)
    if not ok2 then
        Log.error("SocialPolicyPopupAccess Dirty/Ideology rebuild failed: " .. tostring(err2))
    end
    mainHandler.refresh()
end

Events.EventPoliciesDirty.Add(function()
    SpeechPipeline.asGameEvent(onPoliciesDirty)
end)
