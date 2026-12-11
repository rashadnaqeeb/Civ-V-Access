-- Edit-mode sub-handler for BaseMenuItems.Textfield. Pushed above the menu
-- when Textfield.activate fires. capturesAllInput is false so every printable
-- character / Backspace / caret arrow falls through the mod's InputRouter to
-- the engine-focused EditBox.
--
-- The sub also sets _editMode = true, a flag that BaseMenuCore's install
-- InputHandler reads to swallow the Enter KEYUP (msg 257). Without that
-- swallow, the engine's default Enter-release revokes focus from the EditBox
-- we just took focus on and typed characters end up nowhere. The flag is the
-- only coupling back to Core; setting it from this file is fine because
-- install reads it off the active handler by name.
--
-- Enter commits: reads the current text and invokes priorCallback with
-- bIsEnter=true so non-CallOnChar EditBoxes (OptionsMenu's email, SMTP host,
-- MaxTurns / TurnTimer fields) still persist to OptionsManager / PreGame,
-- then parks focus + pops. Esc restores the snapshot.
--
-- The pop triggers BaseMenu.onActivate which re-announces the current item
-- (with its updated value). We then speak the committed value or
-- "<label> restored" so the user hears explicit confirmation.

BaseMenuEditMode = {}

function BaseMenuEditMode.push(menu, textfieldItem)
    local editBox = textfieldItem._control
    local priorCallback = textfieldItem.priorCallback
    local errCtx = "BaseMenu '" .. menu.name .. "' textfield '" .. tostring(textfieldItem.controlName) .. "'"

    local function safe(op, fn)
        local ok, result = pcall(fn)
        if not ok then
            Log.error(errCtx .. " " .. op .. " failed: " .. tostring(result))
        end
        return ok, result
    end

    -- Civ V's focused EditBox keeps a typing buffer separate from the
    -- displayed text; TakeFocus and arrow-key activity clear the buffer
    -- to empty, so a GetText on a focused field can return "" even when
    -- the field visually shows the LoadDefaults-set value. Prefer the
    -- screen-supplied valueFn (e.g. SetCivNames reads PreGame) so the
    -- restore on Esc puts the real pre-edit value back rather than "".
    local originalText = BaseMenuItems._textfieldCanonicalForRestore(textfieldItem) or ""

    safe("clear SetText", function()
        editBox:SetText("")
    end)

    -- Wrapping callback chains every typed character to the screen's
    -- validator so typing keeps driving the screen's own state (e.g.
    -- SetMaxTurns). It deliberately drops the Enter commit: a focused Civ V
    -- EditBox fires its registered callback natively on Enter (with a truthy
    -- enter flag) on top of our VK_RETURN binding, so forwarding it here
    -- would run priorCallback twice per Enter. For an idempotent setter that
    -- double is invisible; for a non-idempotent one (chat's SendChat) it
    -- sends the message twice. exit() owns the single Enter commit.
    local function wrappingCallback(t, control, bIsEnter)
        if bIsEnter then
            return
        end
        if priorCallback then
            safe("prior callback", function()
                priorCallback(t, control, false)
            end)
        end
    end

    safe("RegisterCallback", function()
        editBox:RegisterCallback(wrappingCallback)
    end)

    local subName = menu.name .. "/" .. tostring(textfieldItem.controlName) .. "_Edit"
    local sub = {
        name = subName,
        capturesAllInput = false,
        _editMode = true,
    }

    -- Hiding releases focus only for a box that is EditMode="1" in its
    -- XML; a box without it keeps keyboard focus through the hide once an
    -- edit ends with Esc (Enter ends the edit natively). Boxes used here
    -- need EditMode="1" (the Save menu's NameBox gets it in its override).
    --
    -- Release engine keyboard focus on every removal path (commit, Esc,
    -- drain, dead-env purge). Civ V drops focus only when the focused
    -- control is hidden; popup-seated boxes hide with their Context, but
    -- persistent boxes (ChatEntry, the off-screen WorldView rename fields)
    -- otherwise keep focus after the sub pops -- later keystrokes keep
    -- filling the typing buffer and a later native Enter re-fires the
    -- screen's restored callback with that garbage. Hide to drop focus,
    -- reshow next tick so visible boxes stay visible (the ChatAccess
    -- pattern, seated here so every EditMode screen gets it).
    --
    -- Releases nest: the box reshows only when the last pending release
    -- has had its tick, so a release started later (the Esc restore below)
    -- is not cut short by an earlier one's reshow. The count lives on the
    -- item so the Textfield stays navigable while hidden for this.
    local function releaseFocus()
        textfieldItem._focusReleases = (textfieldItem._focusReleases or 0) + 1
        safe("focus release SetHide", function()
            editBox:SetHide(true)
        end)
        TickPump.runOnce(function()
            textfieldItem._focusReleases = textfieldItem._focusReleases - 1
            if textfieldItem._focusReleases > 0 then
                return
            end
            safe("focus release reshow", function()
                editBox:SetHide(false)
            end)
        end)
    end
    sub.onDeactivate = releaseFocus

    local function exit(restore)
        if restore then
            -- Restore via ClearString + SetText, deferred one tick. The
            -- EditBox still has focus from edit-mode's TakeFocus, and a
            -- synchronous SetText(originalText) doesn't survive: the Esc
            -- input chain (WM_CHAR 0x1B, WM_KEYUP) processes after our
            -- handler returns and wipes the EditBox's text. Deferring
            -- lets that finish before we write. ClearString is the
            -- canonical Civ V "wipe" (vanilla code uses it instead of
            -- SetText("")) and is included before the restoring SetText
            -- as belt-and-suspenders for resetting the typing buffer.
            -- Note: textfieldCurrentValue's announce on subsequent reads
            -- falls back to the screen's valueFn when GetText returns
            -- empty, so this restore is primarily for the visible display.
            --
            -- Rewriting the text can hand the box keyboard focus back (the
            -- menu then hears no arrows while typed keys land in the box),
            -- so the focus release runs again after it. A Textfield whose
            -- priorCallback only validates (restoreValidates) also hears the
            -- restored value the way a keystroke would (enter flag false), so
            -- state derived from the text (Save's enabled state) matches what
            -- was put back. Opt-in, never the default: some screens' callback
            -- commits whatever is in the box regardless of its arguments (the
            -- lobby's OnConnectIPEdit joins the address), and a cancel must
            -- never commit.
            TickPump.runOnce(function()
                safe("ClearString before restore", function()
                    editBox:ClearString()
                end)
                safe("restore SetText", function()
                    editBox:SetText(originalText)
                end)
                if priorCallback ~= nil and textfieldItem.restoreValidates then
                    safe("restore callback", function()
                        priorCallback(originalText, editBox, false)
                    end)
                end
                releaseFocus()
                -- The menu's re-read at the pop spoke the box before this
                -- restore; read the field again now that it holds the
                -- restored text. Spoken in the Esc's answer, so the held
                -- earlier re-read is dropped in favour of this one.
                if menu.isLive() and menu.currentItem() == textfieldItem then
                    menu.announceCurrent(true)
                end
            end)
        elseif priorCallback ~= nil then
            -- Single Enter commit. The focused EditBox also fires its
            -- registered callback natively on Enter, but that trailing fire
            -- is dropped (wrappingCallback ignores Enter, and the raw
            -- priorCallback is not re-armed until next tick), so this manual
            -- call is the only one that reaches the screen. Invoke with
            -- bIsEnter=true so the screen commits the value the way a native
            -- Enter would.
            local okG, typed = safe("commit GetText", function()
                return editBox:GetText()
            end)
            local committed = (okG and typed) or ""
            safe("commit callback", function()
                priorCallback(committed, editBox, true)
            end)
        end
        if priorCallback ~= nil then
            -- EditBox:RegisterCallback rejects nil, so only restore when
            -- there was a real prior callback to put back. The wrapping
            -- callback we installed earlier stays bound but no-ops when
            -- priorCallback is nil, and the next edit-mode push replaces
            -- it anyway.
            --
            -- On the commit path, defer the restore one tick. The Enter that
            -- triggered this exit also reaches the focused EditBox at the
            -- engine level and fires its registered callback. Re-arming the
            -- raw priorCallback synchronously would let that trailing native
            -- Enter run it a second time -- the double (a second SendChat for
            -- chat). Leaving wrappingCallback bound until next tick means the
            -- trailing Enter lands on it and is dropped, so our manual commit
            -- above stays the only one. By next tick the Enter sequence is
            -- over, and the restore re-arms the screen's own callback for a
            -- later direct Enter (a sighted user typing into the box outside
            -- edit mode). Esc has no trailing commit, so it restores at once.
            if restore then
                safe("restore RegisterCallback", function()
                    editBox:RegisterCallback(priorCallback)
                end)
            else
                TickPump.runOnce(function()
                    safe("restore RegisterCallback", function()
                        editBox:RegisterCallback(priorCallback)
                    end)
                end)
            end
        end
        -- Speak the outcome before the pop: the menu underneath re-reads
        -- its focused item on re-exposure, and a re-read that follows a
        -- line the key already spoke queues behind it. The player hears the
        -- committed value (blank sentinel if empty) or the restore, then
        -- where focus is, including a row the commit's rebuild moved to.
        if restore then
            SpeechPipeline.speak(
                Text.format("TXT_KEY_CIVVACCESS_TEXTFIELD_RESTORED", BaseMenuItems.labelOf(textfieldItem))
            )
        else
            SpeechPipeline.speak(BaseMenuItems._textfieldCurrentValue(textfieldItem))
        end
        HandlerStack.removeByName(subName, true)
    end

    -- Edit-mode overrides the menu's Esc binding with "Cancel edit" semantics.
    -- The help lines carry the edit-mode meaning (not the menu's "Cancel")
    -- while edit mode is on top -- the keyLabel dedupe in
    -- collectHelpEntries drops the menu's line in favor of ours.
    sub.bindings = {
        HandlerStack.bind(Keys.VK_ESCAPE, 0, function()
            exit(true)
        end, {
            keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_ESC",
            description = "TXT_KEY_CIVVACCESS_HELP_DESC_CANCEL_EDIT",
        }),
        HandlerStack.bind(Keys.VK_RETURN, 0, function()
            exit(false)
        end, {
            keyLabel = "TXT_KEY_CIVVACCESS_HELP_KEY_ENTER",
            description = "TXT_KEY_CIVVACCESS_HELP_DESC_COMMIT_EDIT",
        }),
    }

    SpeechPipeline.speak(Text.format("TXT_KEY_CIVVACCESS_TEXTFIELD_EDITING", BaseMenuItems.labelOf(textfieldItem)))

    HandlerStack.push(sub)

    -- Defer TakeFocus: calling it synchronously from inside a KEYDOWN
    -- handler leaves focus in a state the engine revokes when the matching
    -- KEYUP runs ~1 frame later, and subsequent WM_CHARs arrive with no
    -- focused widget. Letting the Enter pair complete before we steal focus
    -- sidesteps that.
    TickPump.runOnce(function()
        if HandlerStack.active() ~= sub then
            -- User exited edit mode before the tick fired (Esc before the
            -- first frame). Don't steal focus.
            return
        end
        safe("TakeFocus", function()
            editBox:TakeFocus()
        end)
    end)
end

return BaseMenuEditMode
