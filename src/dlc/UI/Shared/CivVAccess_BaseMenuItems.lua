-- Polymorphic item factories for the BaseMenu container. Each factory validates
-- its spec, resolves control references, and returns a table with a common
-- method interface: isNavigable / isActivatable / announce / activate / adjust.
-- The BaseMenu container calls these methods without knowing the item kind, so
-- new kinds (drill-in, production picker) slot in without touching BaseMenu.
--
-- Shared speech composition: table.concat(parts, ", ") + optional "disabled"
-- suffix + tooltip (deduped against existing segments). The tooltip dedupe
-- drops sentences that repeat a label/value the user just heard.
--
-- Common spec fields (all item kinds):
--   controlName              XML id on Controls. Required unless `control` is
--                            supplied for InstanceManager-built widgets with
--                            no stable Controls.X entry.
--   control                  direct userdata, wins over controlName.
--   textKey / labelText      label source (TXT_KEY or pre-localized literal).
--   labelFn                  fn(control) returning a label string; used when
--                            the label is driven by the engine at runtime.
--   tooltipKey / tooltipText static tooltip sources (TXT_KEY vs literal).
--   tooltipFn                fn(control) returning a dynamic tooltip string.
--   focusKey                 identity of the game object the row stands for
--                            (string / number); keeps focus on that row
--                            across BaseMenu.setItems rebuilds.

BaseMenuItems = {}

local STEP_SMALL = 0.01
local STEP_BIG = 0.10

-- Verbosity-gated kind tag map. Items whose `kind` is in this table get the
-- localized tag spoken at the END of every announcement when the Verbosity
-- setting is on. The pulldown spoken tag is "combo box", following
-- screen-reader convention rather than the internal kind name. Choice and
-- text are absent on purpose: a flat list entry has no clean screen-reader
-- name, and informational rows are silent. Textfield is also absent here
-- because its announce already speaks TXT_KEY_CIVVACCESS_TEXTFIELD_EDIT
-- inline (predates this setting); leaving textfield to its inline tag
-- avoids a behavior change for users with verbosity off and keeps the
-- existing "label, edit, value" ordering on the one item kind that has
-- always been verbose.
--
-- Per-item override: any spec may set `verboseKindKey` to a TXT_KEY string,
-- which wins over the kind-based lookup in composeSpeech. Lets individual
-- Choice instances opt in to a tag (Civilopedia's relationship links use
-- TXT_KEY_CIVVACCESS_KIND_LINK) without globally tagging every Choice.
local KIND_TAG_KEY = {
    button = "TXT_KEY_CIVVACCESS_KIND_BUTTON",
    checkbox = "TXT_KEY_CIVVACCESS_KIND_CHECKBOX",
    slider = "TXT_KEY_CIVVACCESS_KIND_SLIDER",
    pulldown = "TXT_KEY_CIVVACCESS_KIND_PULLDOWN",
    group = "TXT_KEY_CIVVACCESS_KIND_GROUP",
}

-- Label / tooltip resolution ----------------------------------------------

local function resolveLabel(item)
    if item.labelText ~= nil then
        return item.labelText
    end
    if item.labelFn ~= nil then
        local ok, result = pcall(item.labelFn, item._control)
        if not ok then
            Log.error("BaseMenuItems labelFn '" .. tostring(item.controlName) .. "' failed: " .. tostring(result))
            return ""
        end
        return result or ""
    end
    return Text.key(item.textKey)
end

local function resolveTooltip(item)
    if item.tooltipFn ~= nil then
        local ok, result = pcall(item.tooltipFn, item._control)
        if not ok then
            Log.error("BaseMenuItems tooltipFn '" .. tostring(item.controlName) .. "' failed: " .. tostring(result))
            return nil
        end
        if result == nil or result == "" then
            return nil
        end
        return tostring(result)
    end
    if item.tooltipText ~= nil and item.tooltipText ~= "" then
        return item.tooltipText
    end
    if item.tooltipKey == nil then
        return nil
    end
    local t = Text.key(item.tooltipKey)
    if t == nil or t == "" then
        return nil
    end
    return t
end

-- Drop any tooltip sentence that duplicates an existing ", "-separated
-- segment in `base`. Sentences separated by ". " in localized tooltip text.
--
-- Tooltip sentences join the base with ". " and join each other with ". "
-- as well, so multi-line engine tooltips (GetTourismTooltip,
-- GetThemingTooltip, etc.) get readable pauses between lines instead of
-- one undelimited blob. [NEWLINE] tokens inside the tooltip are normalized
-- to ". " up front so each engine line participates in both the dedup
-- pass and the period-joined output. ":%." artifacts the normalization
-- can leave behind (line ends with ":") are cleaned up downstream by
-- TextFilter's `:%.` rule.
--
-- Sentence boundaries are period-followed-by-whitespace (or end of string),
-- not bare period. A bare period inside a number ("1.06 Gold") or
-- abbreviation is not a boundary; trade-route tooltips report fractional
-- values via the engine's "{1_Num: number #.#}" format and any sentence
-- splitter that treats every "." as terminal mangles them into "1. 06".
-- Split a tooltip into the sentences not already present in `base`, with
-- [NEWLINE] normalized to sentence breaks and decimal-safe period splitting.
-- Returns an array (possibly empty). The single source of truth for both the
-- joined announcement (appendTooltip) and the Alt+Up/Down section list
-- (buildSections), so the sections always match what is actually spoken.
local function novelTooltipSentences(base, tooltip)
    if tooltip == nil or tooltip == "" then
        return {}
    end

    tooltip = tooltip:gsub("%[NEWLINE%]", ". ")

    local seen = {}
    if base ~= nil and base ~= "" then
        for segment in string.gmatch(base, "([^,]+)") do
            local trimmed = segment:match("^%s*(.-)%s*$")
            if trimmed ~= "" then
                seen[trimmed] = true
            end
        end
    end

    -- Mark every period-followed-by-whitespace boundary with NUL, then
    -- split on NUL. The period itself is dropped (the join below supplies
    -- one back); any period not followed by whitespace (e.g. the "." in
    -- "1.06") survives untouched inside its segment.
    local marked = tooltip:gsub("%.%s+", "\0")
    local novel = {}
    for sentence in string.gmatch(marked, "([^%z]+)") do
        local trimmed = sentence:match("^%s*(.-)%s*$")
        -- Strip a single trailing period so the join's ". " separator
        -- doesn't double up ("Foo." + ". " + "Bar" -> "Foo.. Bar").
        trimmed = trimmed:gsub("%.$", "")
        if trimmed ~= "" and not seen[trimmed] then
            novel[#novel + 1] = trimmed
        end
    end
    return novel
end

local function appendTooltip(base, tooltip)
    if tooltip == nil or tooltip == "" then
        return base
    end
    if base == nil or base == "" then
        return tooltip
    end

    local novel = novelTooltipSentences(base, tooltip)
    if #novel == 0 then
        return base
    end
    -- When base already ends in terminal punctuation (the label can be a
    -- localized sentence, e.g. a build's blocked-reason text ending in a
    -- period), join with a single space; the ". " separator would
    -- otherwise double the period ("...Fort." -> "...Fort.. ").
    local sep = base:match("[%.%!%?%:%;%,]%s*$") and " " or ". "
    return base .. sep .. table.concat(novel, ". ")
end

BaseMenuItems.appendTooltip = appendTooltip

-- Split a raw string on the engine's [NEWLINE] token. Section breaks are
-- taken from the unstripped text (per the design: a line break in the
-- source text becomes a section boundary), so this runs before TextFilter.
local function splitOnNewline(s)
    local parts = {}
    local cursor = 1
    while true do
        local a, b = string.find(s, "%[NEWLINE%]", cursor)
        if a == nil then
            parts[#parts + 1] = string.sub(s, cursor)
            break
        end
        parts[#parts + 1] = string.sub(s, cursor, a - 1)
        cursor = b + 1
    end
    return parts
end

-- Append the filtered, [NEWLINE]-split pieces of `raw` to `out`, dropping
-- any piece that filters to empty so Alt+Up/Down never lands on silence.
local function addFilteredSplit(out, raw)
    if raw == nil or raw == "" then
        return
    end
    for _, piece in ipairs(splitOnNewline(raw)) do
        local f = TextFilter.filter(piece)
        if f ~= nil and f ~= "" then
            out[#out + 1] = f
        end
    end
end

-- Break an item's announcement into reviewable sections for Alt+Up/Down.
-- The sections, in spoken order: each control part, a disabled marker when
-- present, then each novel (deduped) tooltip sentence -- every one further
-- split on raw [NEWLINE] and filtered. The Verbosity additions (position
-- count, kind tag) are intentionally excluded: they are review noise, not
-- the content the user is trying to parse. `controlParts` is the same parts
-- array composeSpeech joins for the spoken string; `disabled` mirrors its
-- disabled branch so the dedup base matches.
function BaseMenuItems.buildSections(controlParts, disabled, tooltip)
    local parts = {}
    for _, p in ipairs(controlParts) do
        parts[#parts + 1] = p
    end
    if disabled then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_BUTTON_DISABLED")
    end
    local sections = {}
    for _, part in ipairs(parts) do
        addFilteredSplit(sections, part)
    end
    local base = table.concat(parts, ", ")
    for _, sentence in ipairs(novelTooltipSentences(base, tooltip)) do
        addFilteredSplit(sections, sentence)
    end
    return sections
end

-- Split raw engine text on [NEWLINE] and append each filtered, non-empty
-- piece to `out`. Exposed so non-menu surfaces (tech tree landing prose)
-- can section a [NEWLINE]-delimited blob the same way buildSections does.
function BaseMenuItems.addSections(out, raw)
    addFilteredSplit(out, raw)
end

-- Section review navigator (Alt+Up / Alt+Down / Alt+Home / Alt+End), shared
-- across every screen that wants per-section review of the focused item. Each
-- consumer passes a `holder` table it owns (a BaseMenu/BaseTable handler, or a
-- screen-state table for the tech tree) that carries _sections / _sectionPos.
-- set() refreshes the list and rewinds the cursor; next() / prev() walk it,
-- clamping at the ends by re-speaking the edge section (mirrors the
-- message-buffer bracket keys); first() / last() jump to either end. The
-- Verbosity additions are never part of the section list -- callers build it
-- from content only.
BaseMenuItems.SectionReview = {}

function BaseMenuItems.SectionReview.set(holder, sections)
    holder._sections = sections
    holder._sectionPos = 0
end

local function speakSectionAt(holder, idx)
    local sections = holder._sections
    if sections == nil or #sections == 0 then
        return
    end
    if idx < 1 then
        idx = 1
    elseif idx > #sections then
        idx = #sections
    end
    holder._sectionPos = idx
    SpeechPipeline.speak(sections[idx])
end

function BaseMenuItems.SectionReview.next(holder)
    speakSectionAt(holder, (holder._sectionPos or 0) + 1)
end

function BaseMenuItems.SectionReview.prev(holder)
    local pos = holder._sectionPos or 0
    -- From the fresh state (cursor before the first section) Alt+Up enters
    -- at the first section rather than staying silent.
    speakSectionAt(holder, pos <= 1 and 1 or pos - 1)
end

function BaseMenuItems.SectionReview.first(holder)
    speakSectionAt(holder, 1)
end

function BaseMenuItems.SectionReview.last(holder)
    local sections = holder._sections
    speakSectionAt(holder, sections ~= nil and #sections or 1)
end
BaseMenuItems.labelOf = resolveLabel
BaseMenuItems.tooltipOf = resolveTooltip

-- Single source of the activation ack sound. Item activates call this only
-- when an action actually ran successfully (pcall returned ok for handler-
-- bound kinds; unconditional for kinds whose action is the click itself,
-- like opening a pulldown sub-menu). A thrown handler or a no-op kind
-- (Text without onActivate) stays silent so the user doesn't hear
-- confirmation for something that didn't happen.
function BaseMenuItems.clickAck()
    Events.AudioPlay2DSound("AS2D_IF_SELECT")
end

-- Shared navigability / activability --------------------------------------

local function isNavigable(self)
    if self._control == nil or self._control:IsHidden() then
        return false
    end
    if self._visibilityControl ~= nil and self._visibilityControl:IsHidden() then
        return false
    end
    return true
end

local function isActivatable(self)
    if not isNavigable(self) then
        return false
    end
    return not self._control:IsDisabled()
end

-- Resolve an item's Alt+Up/Down section list. A spec-supplied sectionsFn
-- wins and is taken verbatim (final strings); it is pcall-wrapped so a
-- broken builder logs and falls back to the auto-split rather than killing
-- the announce. Otherwise the control parts plus tooltip are auto-split via
-- buildSections.
local function resolveItemSections(item, controlParts, disabled, tooltip)
    if item.sectionsFn ~= nil then
        local ok, sections = pcall(item.sectionsFn)
        if ok and type(sections) == "table" then
            return sections
        end
        if not ok then
            Log.error("BaseMenuItems sectionsFn failed: " .. tostring(sections))
        end
    end
    return BaseMenuItems.buildSections(controlParts, disabled, tooltip)
end

-- Returns (spokenString, sections). The second value feeds the Alt+Up/Down
-- section reviewer in BaseMenuCore; callers that only want the string
-- (search corpus, etc.) let Lua drop it.
local function composeSpeech(item, parts)
    -- Snapshot the control parts before the verbose/disabled mutations so
    -- the section list reflects content only, not review metadata.
    local controlParts = {}
    for _, p in ipairs(parts) do
        controlParts[#controlParts + 1] = p
    end
    -- Verbosity-gated kind tag: appended before disabled/tooltip so the
    -- spoken order is "label, [value,] kind, [disabled,] [tooltip]". Off
    -- by setting -> identical to pre-verbosity speech. A spec-supplied
    -- verboseKindKey wins over the kind-based default so a single item
    -- can advertise a different role (Civilopedia link Choices speak
    -- "link" without affecting other Choice instances).
    if Verbosity.isOn() then
        local kindKey = item.verboseKindKey or KIND_TAG_KEY[item.kind]
        if kindKey ~= nil then
            parts[#parts + 1] = Text.key(kindKey)
        end
    end
    -- Dispatch through the method so item kinds without a _control (Choice,
    -- future drill-in kinds) use their own isActivatable rather than the
    -- shared control-based one which would always return false for them.
    local disabled = not item:isActivatable()
    if disabled then
        parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_BUTTON_DISABLED")
    end
    local base = table.concat(parts, ", ")
    local tooltip = resolveTooltip(item)
    return appendTooltip(base, tooltip), resolveItemSections(item, controlParts, disabled, tooltip)
end

-- Resolution helpers ------------------------------------------------------

local function resolveControl(spec, kind)
    if spec.control ~= nil then
        return spec.control
    end
    Log.check(type(spec.controlName) == "string", kind .. " needs controlName or control")
    local c = Controls[spec.controlName]
    if c == nil then
        Log.warn("BaseMenuItems " .. kind .. ": missing control '" .. spec.controlName .. "'")
    end
    return c
end

local function assertLabel(spec, kind)
    Log.check(
        type(spec.textKey) == "string" or type(spec.labelText) == "string" or type(spec.labelFn) == "function",
        kind .. " needs textKey, labelText, or labelFn"
    )
end

local function assertTooltip(spec, kind)
    Log.check(
        spec.tooltipFn == nil or type(spec.tooltipFn) == "function",
        kind .. ".tooltipFn must be a function if provided"
    )
end

local function copyCommonFields(spec, item)
    item.controlName = spec.controlName
    item.textKey = spec.textKey
    item.labelText = spec.labelText
    item.labelFn = spec.labelFn
    item.tooltipKey = spec.tooltipKey
    item.tooltipText = spec.tooltipText
    item.tooltipFn = spec.tooltipFn
    -- Per-item verbosity-tag override; see composeSpeech.
    item.verboseKindKey = spec.verboseKindKey
    -- Optional explicit Alt+Up/Down section list. When set, announce uses
    -- its return as the section list verbatim (final, ready-to-speak
    -- strings) instead of auto-splitting the flattened label/tooltip. For
    -- items whose spoken string is a long comma-joined blob the engine
    -- structure is already lost in (e.g. a tech in the choose-tech popup),
    -- the builder hands the reviewer the discrete pieces it joined. The
    -- spoken string is unaffected.
    item.sectionsFn = spec.sectionsFn
    -- Civilopedia search string for the Ctrl+I shortcut in BaseMenu.create.
    -- Items that map to a pediable entity (building, wonder, specialist,
    -- unit, etc.) set pediaName to the entity's already-localized display
    -- name (the string Events.SearchForPediaEntry matches on); dynamic
    -- items whose underlying entity changes across navigates use pediaNameFn
    -- to re-resolve at Ctrl+I time. Absent fields mean Ctrl+I no-ops.
    item.pediaName = spec.pediaName
    item.pediaNameFn = spec.pediaNameFn
    -- Identity of the game object the row stands for (unit / city / player
    -- ID, GameInfo Type, save file name, ...). BaseMenu.setItems re-finds
    -- the focused item by this key after a rebuild so focus follows the
    -- thing rather than its list position. Never the control userdata:
    -- InstanceManager recreates rows on rebuild. nil keeps positional focus.
    item.focusKey = spec.focusKey
end

-- Button ------------------------------------------------------------------

function BaseMenuItems.Button(spec)
    assertLabel(spec, "Button")
    assertTooltip(spec, "Button")
    Log.check(type(spec.activate) == "function", "Button '" .. tostring(spec.controlName) .. "' needs activate fn")
    local item = {
        kind = "button",
        _control = resolveControl(spec, "Button"),
        _activate = spec.activate,
    }
    copyCommonFields(spec, item)
    item.isNavigable = isNavigable
    item.isActivatable = isActivatable
    function item:announce(menu)
        return composeSpeech(self, { resolveLabel(self) })
    end
    function item:activate(menu)
        local ok, err = pcall(self._activate)
        if not ok then
            Log.error(
                "BaseMenu '"
                    .. tostring(menu.name)
                    .. "' button '"
                    .. tostring(self.controlName)
                    .. "' activate failed: "
                    .. tostring(err)
            )
            return
        end
        BaseMenuItems.clickAck()
    end
    function item:adjust(menu, dir, big) end
    return item
end

-- Text --------------------------------------------------------------------
--
-- Informational list entry with no widget backing. Navigable (Up/Down land
-- on it); by default activation is a no-op. Items that supply onActivate
-- run that hook and, on success, play the click ack. Items without
-- onActivate re-speak their label on Enter so the user gets keypress
-- feedback without a misleading click.
--
-- visibilityControl / visibilityControlName gate isNavigable the same way
-- they do on the widget-backed items: the line drops out of the list while
-- the named control IsHidden. Used for read-only lines that mirror a
-- control the engine shows only some of the time (e.g. the leader-screen
-- war score, hidden during peace).
--
-- Used by the Help overlay where each entry is "keyLabel, description"
-- read-only text -- there's no XML control, no disabled state, no tooltip
-- dedup needed. Reuses composeSpeech would call _control:IsDisabled which
-- would NPE, so announce builds the speech directly.

function BaseMenuItems.Text(spec)
    assertLabel(spec, "Text")
    assertTooltip(spec, "Text")
    Log.check(
        spec.onActivate == nil or type(spec.onActivate) == "function",
        "Text onActivate must be a function if provided"
    )
    local item = { kind = "text", _visibilityControl = spec.visibilityControl }
    if item._visibilityControl == nil and spec.visibilityControlName ~= nil then
        item.visibilityControlName = spec.visibilityControlName
        item._visibilityControl = Controls[spec.visibilityControlName]
        if item._visibilityControl == nil then
            Log.warn("BaseMenuItems Text: missing visibility control '" .. spec.visibilityControlName .. "'")
        end
    end
    copyCommonFields(spec, item)
    -- Optional activation hook. Called with (self, menu) under pcall;
    -- errors surface via Log.error so a broken handler can't silently
    -- kill the menu. Click ack fires only on pcall success.
    item._onActivate = spec.onActivate
    function item:isNavigable()
        if self._visibilityControl ~= nil and self._visibilityControl:IsHidden() then
            return false
        end
        return true
    end
    function item:isActivatable()
        return self:isNavigable()
    end
    function item:announce(menu)
        local label = resolveLabel(self)
        local tooltip = resolveTooltip(self)
        return appendTooltip(label, tooltip), resolveItemSections(self, { label }, false, tooltip)
    end
    function item:activate(menu)
        if self._onActivate == nil then
            -- No action to perform; re-speak the label so the user hears
            -- that the keypress registered on a read-only item.
            SpeechPipeline.speak(self:announce(menu))
            return
        end
        local ok, err = pcall(self._onActivate, self, menu)
        if not ok then
            Log.error("BaseMenu '" .. tostring(menu and menu.name) .. "' Text onActivate failed: " .. tostring(err))
            return
        end
        BaseMenuItems.clickAck()
    end
    function item:adjust(menu, dir, big) end
    return item
end

-- Checkbox ----------------------------------------------------------------

local function checkboxValue(item)
    local on = item._control:IsChecked()
    return Text.key(on and "TXT_KEY_CIVVACCESS_CHECK_ON" or "TXT_KEY_CIVVACCESS_CHECK_OFF")
end

function BaseMenuItems.Checkbox(spec)
    assertLabel(spec, "Checkbox")
    assertTooltip(spec, "Checkbox")
    Log.check(
        spec.activateCallback == nil or type(spec.activateCallback) == "function",
        "Checkbox.activateCallback must be a function if provided"
    )
    local item = {
        kind = "checkbox",
        _control = resolveControl(spec, "Checkbox"),
        _activateCallback = spec.activateCallback,
        -- A live userdata gate, for callers that resolved the container
        -- themselves (dynamic rows whose gate is looked up per entry).
        _visibilityControl = spec.visibilityControl,
    }
    if item._visibilityControl == nil and spec.visibilityControlName ~= nil then
        item.visibilityControlName = spec.visibilityControlName
        item._visibilityControl = Controls[spec.visibilityControlName]
        if item._visibilityControl == nil then
            Log.warn(
                "BaseMenuItems Checkbox '"
                    .. tostring(spec.controlName)
                    .. "': missing visibility control '"
                    .. spec.visibilityControlName
                    .. "'"
            )
        end
    end
    copyCommonFields(spec, item)
    item.isNavigable = isNavigable
    item.isActivatable = isActivatable
    function item:announce(menu)
        return composeSpeech(self, { resolveLabel(self), checkboxValue(self) })
    end
    function item:activate(menu)
        local c = self._control
        local newValue = not c:IsChecked()
        c:SetCheck(newValue)
        -- Prefer an explicit activateCallback: base-game screens that wire
        -- checkboxes via Controls.X:RegisterCallback(Mouse.eLClick, ...)
        -- rather than RegisterCheckHandler are not captured by the probe.
        local cb = self._activateCallback or PullDownProbe.checkBoxCallbackFor(c)
        local committed = false
        if cb == nil then
            Log.warn(
                "BaseMenu checkbox '"
                    .. tostring(self.controlName)
                    .. "': callback not captured, game state will not update"
            )
        else
            local ok, err = pcall(cb, newValue)
            if not ok then
                Log.error("BaseMenu checkbox '" .. tostring(self.controlName) .. "' callback failed: " .. tostring(err))
            else
                committed = true
            end
        end
        if committed then
            BaseMenuItems.clickAck()
        end
        SpeechPipeline.speak(self:announce(menu))
    end
    function item:adjust(menu, dir, big) end
    return item
end

-- Choice ------------------------------------------------------------------
--
-- Flat list entry for a selection screen (Select{MapType,MapSize,Difficulty,
-- GameSpeed,Civilization}, pulldown-style sub-menus, scrollable picker
-- screens). Unlike Button, Choice does not require a stable Controls.X
-- reference: selection screens build their entries via InstanceManager and
-- each entry's data lives in GameInfo / captured closures, not in a named
-- control.
--
-- Spec:
--   textKey / labelText / labelFn   label source (one required)
--   tooltipKey / tooltipText / tooltipFn  optional tooltip
--   activate                         fn() called on Enter / Space
--   selectedFn                       optional fn() -> bool. When truthy,
--                                    the announcement prepends "selected"
--                                    and activate re-announces after the
--                                    spec's activate fires, so the user
--                                    hears confirmation on a browse-then-
--                                    commit screen (ScenariosMenu etc.
--                                    where the list highlights a row and
--                                    a separate Start commits). Leave nil
--                                    for select-and-close screens where
--                                    activation pops the handler anyway.
--   disabledFn                       optional fn() -> bool. When truthy,
--                                    isActivatable returns false, so the
--                                    announcement carries the standard
--                                    disabled marker after the label and
--                                    Enter re-speaks instead of activating.
--                                    For rows the screen keeps listed while
--                                    the engine rejects them (espionage
--                                    missions short on network points);
--                                    put the reason on the tooltip.
--   visibilityControl                optional live userdata; isNavigable
--                                    returns false while it IsHidden
--   visibilityControlName            alternative: look up Controls.X
--
-- No _control field: items without a widget are always navigable unless
-- a visibility control gates them. Selection is expected to drive the
-- screen's own close / commit path (e.g. OnBack), which fires ShowHide and
-- pops the handler; Choice itself does not touch the handler stack.

function BaseMenuItems.Choice(spec)
    assertLabel(spec, "Choice")
    assertTooltip(spec, "Choice")
    Log.check(type(spec.activate) == "function", "Choice needs activate fn")
    Log.check(
        spec.selectedFn == nil or type(spec.selectedFn) == "function",
        "Choice.selectedFn must be a function if provided"
    )
    Log.check(
        spec.disabledFn == nil or type(spec.disabledFn) == "function",
        "Choice.disabledFn must be a function if provided"
    )
    local item = {
        kind = "choice",
        _activate = spec.activate,
        _selectedFn = spec.selectedFn,
        _disabledFn = spec.disabledFn,
        _visibilityControl = spec.visibilityControl,
    }
    if item._visibilityControl == nil and spec.visibilityControlName ~= nil then
        item.visibilityControlName = spec.visibilityControlName
        item._visibilityControl = Controls[spec.visibilityControlName]
        if item._visibilityControl == nil then
            Log.warn("BaseMenuItems Choice: missing visibility control '" .. spec.visibilityControlName .. "'")
        end
    end
    copyCommonFields(spec, item)
    function item:isNavigable()
        if self._visibilityControl ~= nil and self._visibilityControl:IsHidden() then
            return false
        end
        return true
    end
    function item:isActivatable()
        if not self:isNavigable() then
            return false
        end
        if self._disabledFn ~= nil then
            local ok, dis = pcall(self._disabledFn)
            if not ok then
                Log.error("BaseMenuItems Choice disabledFn failed: " .. tostring(dis))
            elseif dis then
                return false
            end
        end
        return true
    end
    function item:announce(menu)
        local parts = {}
        if self._selectedFn ~= nil then
            local ok, sel = pcall(self._selectedFn)
            if not ok then
                Log.error("BaseMenuItems Choice selectedFn failed: " .. tostring(sel))
            elseif sel then
                parts[#parts + 1] = Text.key("TXT_KEY_CIVVACCESS_CHOICE_SELECTED")
            end
        end
        parts[#parts + 1] = resolveLabel(self)
        return composeSpeech(self, parts)
    end
    function item:activate(menu)
        local ok, err = pcall(self._activate)
        if not ok then
            Log.error("BaseMenu '" .. tostring(menu.name) .. "' choice activate failed: " .. tostring(err))
            return
        end
        BaseMenuItems.clickAck()
        -- Re-announce gives audio confirmation on browse-then-commit
        -- screens whose activate just flips a selection flag (the menu
        -- stays open, no other speech to collide with). Skip when the
        -- user's activate popped this handler off the stack: select-and-
        -- close screens (Select* pickers, Pulldown sub-menus) close
        -- synchronously inside activate, and the parent's own
        -- onActivate interrupting line is already in flight -- adding our
        -- own would race against it and produce a stutter.
        if self._selectedFn ~= nil and HandlerStack.active() == menu then
            SpeechPipeline.speak(self:announce(menu))
        end
    end
    function item:adjust(menu, dir, big) end
    return item
end

-- Slider ------------------------------------------------------------------

local function sliderCompositeLabel(item)
    local labelCtrl = item._labelControl
    if labelCtrl == nil then
        return nil
    end
    local ok, value = pcall(function()
        return labelCtrl:GetText()
    end)
    if not ok or value == nil or value == "" then
        return nil
    end
    return tostring(value)
end

local function clampUnit(v)
    if v < 0 then
        return 0
    end
    if v > 1 then
        return 1
    end
    return v
end

-- Returns true only when the captured callback ran cleanly. The adjust
-- loop uses this to decide whether the spoken label can still update: if
-- no callback fired (none captured, or it errored), the label is frozen,
-- so the loop must stop after a single step rather than running to an end.
local function fireSliderCallback(item, newValue)
    local cb = PullDownProbe.sliderCallbackFor(item._control)
    if cb == nil then
        Log.warn(
            "BaseMenu slider '" .. tostring(item.controlName) .. "': callback not captured, game state will not update"
        )
        return false
    end
    local void1
    local okV, v = pcall(function()
        return item._control:GetVoid1()
    end)
    if okV then
        void1 = v
    end
    local ok, err = pcall(cb, newValue, void1)
    if not ok then
        Log.error("BaseMenu slider '" .. tostring(item.controlName) .. "' callback failed: " .. tostring(err))
        return false
    end
    return true
end

function BaseMenuItems.Slider(spec)
    assertLabel(spec, "Slider")
    assertTooltip(spec, "Slider")
    Log.check(
        type(spec.labelControlName) == "string",
        "Slider '" .. tostring(spec.controlName) .. "' needs labelControlName"
    )
    local labelCtrl = Controls[spec.labelControlName]
    if labelCtrl == nil then
        Log.warn(
            "BaseMenuItems Slider '"
                .. tostring(spec.controlName)
                .. "': missing label control '"
                .. spec.labelControlName
                .. "'"
        )
    end
    local item = {
        kind = "slider",
        _control = resolveControl(spec, "Slider"),
        _labelControl = labelCtrl,
        labelControlName = spec.labelControlName,
        step = spec.step or STEP_SMALL,
        bigStep = spec.bigStep or STEP_BIG,
    }
    copyCommonFields(spec, item)
    item.isNavigable = isNavigable
    item.isActivatable = isActivatable
    function item:announce(menu)
        -- Civ V's composite slider label is populated by the screen's
        -- RegisterSliderCallback with a "Label: Value" string; the textKey
        -- is just a format template. Read the label control when populated;
        -- otherwise fall back to the textKey.
        local composite = sliderCompositeLabel(self)
        local parts
        if composite ~= nil and composite ~= "" then
            parts = { composite }
        else
            parts = { resolveLabel(self) }
        end
        return composeSpeech(self, parts)
    end
    function item:activate(menu)
        SpeechPipeline.speak(self:announce(menu))
    end
    function item:adjust(menu, dir, big)
        if not isActivatable(self) then
            return
        end
        local delta = (big and self.bigStep or self.step) * dir
        local c = self._control
        -- A slider whose value maps to a coarser display (e.g. the
        -- city-states slider quantizes the [0,1] track into integer
        -- counts) can hold the same spoken label across several unit
        -- steps. Stepping once would re-announce the unchanged value, so
        -- keep stepping until the label changes or we reach an end. The
        -- spoken value then advances by exactly one per keypress.
        -- Sliders with no live value label (composite nil), or whose
        -- callback did not fire (so the label can't move), break after a
        -- single step, preserving the continuous behaviour.
        local prevLabel = sliderCompositeLabel(self)
        local cur = c:GetValue()
        while true do
            local next = clampUnit(cur + delta)
            if next == cur then
                break
            end
            c:SetValue(next)
            local fired = fireSliderCallback(self, next)
            cur = next
            if not fired or prevLabel == nil or sliderCompositeLabel(self) ~= prevLabel then
                break
            end
        end
        SpeechPipeline.speak(self:announce(menu))
    end
    return item
end

-- Pulldown ----------------------------------------------------------------

local function pulldownCurrentValue(item)
    local c = item._control
    local ok, btn = pcall(function()
        return c:GetButton()
    end)
    if not ok or btn == nil then
        return nil
    end
    local ok2, text = pcall(function()
        return btn:GetText()
    end)
    if not ok2 or text == nil or text == "" then
        return nil
    end
    return tostring(text)
end

-- Pulldowns override the shared isActivatable to also check the inner
-- button's IsDisabled. Base code commonly disables the clickable area via
-- pulldown:GetButton():SetDisabled(true) rather than the pulldown userdata
-- itself -- e.g., AdvancedSetup disables the Map Size pulldown's button when
-- the selected map locks to one size. Without this both-sides check, the
-- pulldown would still report activatable and let the user open a no-op
-- sub-menu.
local function pulldownIsActivatable(self)
    if not isNavigable(self) then
        return false
    end
    if self._control:IsDisabled() then
        return false
    end
    local ok, btn = pcall(function()
        return self._control:GetButton()
    end)
    if ok and btn ~= nil then
        local okD, disabled = pcall(function()
            return btn:IsDisabled()
        end)
        if okD and disabled then
            return false
        end
    end
    return true
end

-- Label plus selected value, for the two item kinds that present a pulldown.
local function pulldownValueParts(item)
    -- Team-style pulldowns don't set the button's text; instead a sibling
    -- label (e.g. Controls.TeamLabel) holds the selected value. Callers pass
    -- valueFn to source the value from there.
    local v
    if item._valueFn ~= nil then
        local ok, result = pcall(item._valueFn, item._control)
        if ok and result ~= nil then
            v = tostring(result)
        end
    end
    if v == nil then
        v = pulldownCurrentValue(item)
    end
    local label = resolveLabel(item)
    -- If labelFn was sourced from the button's own text (the civ / slot
    -- pulldown pattern), label and value are identical; emit once rather
    -- than "X, X".
    if v ~= nil and v ~= "" and v ~= label then
        return { label, v }
    end
    return { label }
end

-- Child item class for pulldown entries. Not a public factory; built inline
-- when Pulldown.activate opens the sub-menu.
--
-- Two activation modes:
--   useVoids = true  -> invoke callback(button:GetVoid1(), button:GetVoid2()).
--                      This is the top-level RegisterSelectionCallback path
--                      used by most pulldowns (Select* pulldowns set voids
--                      on each entry and the callback dispatches by id).
--   useVoids = false -> invoke callback() with no args. Used when the
--                      callback came from per-button RegisterCallback (the
--                      map-script option dropdowns wire each entry's button
--                      with its own closure capturing the option id and
--                      value; the closure takes no args).
--
-- isSelected: pre-computed boolean that the Pulldown activator sets when
-- this entry's text matches the pulldown's current value. When true, the
-- announce prepends "selected" so the user can identify the committed
-- pick while browsing the sub-menu. No re-announce-on-activate: a sub-
-- menu entry's activate pops the sub, and the parent's re-announce on
-- pop already speaks the new value.
--
-- onSelected: optional spec.onSelected(v1, v2) hook fired after the engine
-- callback has run successfully. Lets the parent screen rebuild dependent
-- state (e.g. CultureOverview's per-civ row list when the perspective
-- pulldown picks a new player). Skipped when the engine callback raises so
-- a failed selection doesn't trigger a partial rebuild.
--
-- pediaNameFn: optional thunk naming the entry's Civilopedia article, for
-- BaseMenu's Ctrl+I (spec.entryPediaNameFn with inst+index closed over).
local function buildChoice(
    button,
    callback,
    useVoids,
    parentControlName,
    announceOverride,
    isSelected,
    onSelected,
    pediaNameFn
)
    local choice = {
        kind = "choice",
        _button = button,
        _callback = callback,
        _useVoids = useVoids,
        _isSelected = isSelected,
        _onSelected = onSelected,
        pediaNameFn = pediaNameFn,
    }
    function choice:isNavigable()
        return self._button ~= nil
    end
    function choice:isActivatable()
        return self._button ~= nil
    end
    function choice:announce(menu)
        local text
        -- Pulldowns with a spec.entryAnnounceFn (civ pulldowns, etc.)
        -- supply per-entry rich text that replaces the button-text
        -- default. Override is a thunk the Pulldown activate built with
        -- the inst+index closed over.
        if announceOverride ~= nil then
            local ok, t = pcall(announceOverride)
            if not ok then
                Log.warn(
                    "BaseMenu pulldown '" .. tostring(parentControlName) .. "' entryAnnounceFn failed: " .. tostring(t)
                )
            elseif t ~= nil and t ~= "" then
                text = tostring(t)
            end
        end
        if text == nil then
            local ok, t = pcall(function()
                return self._button:GetText()
            end)
            if not ok or t == nil or t == "" then
                Log.warn("BaseMenu pulldown '" .. tostring(parentControlName) .. "' entry has no text")
                return ""
            end
            text = t
            -- Per-entry tooltip (info.Help for handicaps, civ.Description for
            -- civs, possibleValue.ToolTip for map-script options). Best-effort:
            -- some Button userdata may not expose GetToolTipString.
            local tipOk, tip = pcall(function()
                return self._button:GetToolTipString()
            end)
            if tipOk and tip ~= nil and tip ~= "" then
                text = BaseMenuItems.appendTooltip(text, tostring(tip))
            end
        end
        if self._isSelected then
            return Text.format("TXT_KEY_CIVVACCESS_CHOICE_SELECTED_NAMED", text)
        end
        return text
    end
    function choice:activate(menu)
        local ok, err
        local v1, v2
        if self._useVoids then
            pcall(function()
                v1 = self._button:GetVoid1()
                v2 = self._button:GetVoid2()
            end)
            ok, err = pcall(self._callback, v1, v2)
        else
            ok, err = pcall(self._callback)
        end
        if not ok then
            Log.error("BaseMenu pulldown '" .. tostring(parentControlName) .. "' callback failed: " .. tostring(err))
        else
            BaseMenuItems.clickAck()
            if self._onSelected ~= nil then
                local okS, errS = pcall(self._onSelected, v1, v2)
                if not okS then
                    Log.error(
                        "BaseMenu pulldown '"
                            .. tostring(parentControlName)
                            .. "' onSelected failed: "
                            .. tostring(errS)
                    )
                end
            end
        end
        HandlerStack.removeByName(menu.name, true)
    end
    function choice:adjust(menu, dir, big) end
    return choice
end

function BaseMenuItems.Pulldown(spec)
    assertLabel(spec, "Pulldown")
    assertTooltip(spec, "Pulldown")
    Log.check(
        spec.valueFn == nil or type(spec.valueFn) == "function",
        "Pulldown.valueFn must be a function if provided"
    )
    Log.check(
        spec.entryAnnounceFn == nil or type(spec.entryAnnounceFn) == "function",
        "Pulldown.entryAnnounceFn must be a function if provided"
    )
    Log.check(
        spec.onSelected == nil or type(spec.onSelected) == "function",
        "Pulldown.onSelected must be a function if provided"
    )
    Log.check(
        spec.entrySelectedFn == nil or type(spec.entrySelectedFn) == "function",
        "Pulldown.entrySelectedFn must be a function if provided"
    )
    Log.check(
        spec.entryPediaNameFn == nil or type(spec.entryPediaNameFn) == "function",
        "Pulldown.entryPediaNameFn must be a function if provided"
    )
    local item = {
        kind = "pulldown",
        _control = resolveControl(spec, "Pulldown"),
        _valueFn = spec.valueFn,
        _entryAnnounceFn = spec.entryAnnounceFn,
        -- Optional (inst, index) -> bool naming the committed entry. The
        -- default matches each entry's button text against the pulldown's
        -- own label, which finds nothing when the entry text lives on a
        -- sibling control (LekMod's civ entries name the civ on CivName and
        -- leave Button blank) or when the value sits in a separate label
        -- (the staging room's civ / team / slot pulldowns). With it the
        -- sub-menu opens on the committed entry instead of the first.
        _entrySelectedFn = spec.entrySelectedFn,
        -- Optional (inst, index) -> string naming an entry's Civilopedia
        -- article, so Ctrl+I in the sub-menu opens it (the civ pulldowns
        -- name each civilization's).
        _entryPediaNameFn = spec.entryPediaNameFn,
        _onSelected = spec.onSelected,
    }
    if spec.visibilityControlName ~= nil then
        item.visibilityControlName = spec.visibilityControlName
        item._visibilityControl = Controls[spec.visibilityControlName]
        if item._visibilityControl == nil then
            Log.warn(
                "BaseMenuItems Pulldown '"
                    .. tostring(spec.controlName)
                    .. "': missing visibility control '"
                    .. spec.visibilityControlName
                    .. "'"
            )
        end
    end
    copyCommonFields(spec, item)
    item.isNavigable = isNavigable
    item.isActivatable = pulldownIsActivatable
    function item:announce(menu)
        return composeSpeech(self, pulldownValueParts(self))
    end
    -- The sub-menu's Choices, one per entry the probe captured, plus the
    -- index of the committed entry. Returns nil (after logging) when there
    -- is nothing to choose from. Shared by activate and the sub-menu's
    -- onScreenReshown rebuild, so a rebuild sees exactly what opening does.
    function item:_buildChoices(menuName)
        local pulldown = self._control
        local topCallback = PullDownProbe.callbackFor(pulldown)
        local entries = PullDownProbe.entriesFor(pulldown)
        if entries == nil or #entries == 0 then
            Log.warn(
                "BaseMenu '" .. menuName .. "' pulldown '" .. tostring(self.controlName) .. "': no entries captured"
            )
            return nil
        end
        -- Two wiring patterns. Most pulldowns have a single
        -- RegisterSelectionCallback that dispatches by void. Map-script
        -- option dropdowns instead wire each entry's button with its own
        -- RegisterCallback(Mouse.eLClick, fn) closure. Prefer the top-level
        -- path when present; otherwise fall back to per-entry button
        -- callbacks (captured by the button probe).
        local childItems = {}
        local currentText = pulldownCurrentValue(self)
        local initialIndex
        local fallbackUsed = 0
        local entryAnnounceFn = self._entryAnnounceFn
        local entrySelectedFn = self._entrySelectedFn
        local entryPediaNameFn = self._entryPediaNameFn
        local onSelected = self._onSelected
        for i, inst in ipairs(entries) do
            local cb = topCallback
            local useVoids = topCallback ~= nil
            if cb == nil then
                cb = PullDownProbe.buttonCallbackFor(inst.Button, Mouse.eLClick)
                if cb ~= nil then
                    fallbackUsed = fallbackUsed + 1
                end
            end
            local idx = i
            local announceOverride
            if entryAnnounceFn ~= nil then
                announceOverride = function()
                    return entryAnnounceFn(inst, idx)
                end
            end
            local pediaNameFn
            if entryPediaNameFn ~= nil then
                pediaNameFn = function()
                    return entryPediaNameFn(inst, idx)
                end
            end
            local isSelected = false
            if entrySelectedFn ~= nil then
                local ok, sel = pcall(entrySelectedFn, inst, i)
                if not ok then
                    Log.warn(
                        "BaseMenu pulldown '"
                            .. tostring(self.controlName)
                            .. "' entrySelectedFn failed: "
                            .. tostring(sel)
                    )
                elseif sel == true then
                    isSelected = true
                end
            elseif currentText ~= nil then
                local ok, t = pcall(function()
                    return inst.Button:GetText()
                end)
                if ok and t ~= nil and tostring(t) == currentText then
                    isSelected = true
                end
            end
            if isSelected and initialIndex == nil then
                initialIndex = i
            end
            childItems[i] = buildChoice(
                inst.Button,
                cb,
                useVoids,
                self.controlName,
                announceOverride,
                isSelected,
                onSelected,
                pediaNameFn
            )
        end
        if topCallback == nil and fallbackUsed == 0 then
            Log.warn(
                "BaseMenu '"
                    .. menuName
                    .. "' pulldown '"
                    .. tostring(self.controlName)
                    .. "': no top-level callback and no per-entry fallbacks captured"
            )
            return nil
        end
        return childItems, initialIndex
    end
    function item:activate(menu)
        local childItems, initialIndex = self:_buildChoices(menu.name)
        if childItems == nil then
            SpeechPipeline.speak(self:announce(menu))
            return
        end
        BaseMenuItems.clickAck()
        local child = BaseMenu.create({
            name = menu.name .. "/" .. tostring(self.controlName) .. "_PullDown",
            displayName = resolveLabel(self),
            items = childItems,
            initialIndex = initialIndex,
            escapePops = true,
        })
        -- A Ctrl+I pedia trip leaves this sub-menu open while the screen
        -- beneath is hidden and shown again, and a screen's show can rebuild
        -- its pulldowns, destroying the entry buttons these Choices hold.
        -- Install calls this once the screen is back (BaseMenu.install /
        -- TabbedShell.install transitSubs); re-capture from the live entries.
        -- setItems keeps the cursor index, and the entry order is the
        -- screen's own, so the user stays on the entry they looked up.
        local pulldownItem = self
        local menuName = menu.name
        function child.onScreenReshown()
            local fresh = pulldownItem:_buildChoices(menuName)
            if fresh ~= nil then
                child.setItems(fresh)
            end
        end
        HandlerStack.push(child)
    end
    function item:adjust(menu, dir, big) end
    return item
end

-- Pulldown slider ---------------------------------------------------------
--
-- The same widget as Pulldown, presented as a slider: Left / Right walk its
-- entries in list order and commit each one as they land, rather than Enter
-- opening a sub-menu to pick from. For pulldowns holding a run of numbers
-- (the LekMod draft's bans and picks per player), where drilling into a list
-- and walking it is a lot of keypresses for a value the user is nudging.
--
-- The entries come from the probe, so the range is whatever the screen built:
-- nothing here knows what the values are or how many there should be, and a
-- screen that rebuilds its list with different bounds needs no change our
-- side. Landing on an entry fires the pulldown's own selection callback with
-- that entry's voids -- the same commit the sub-menu's Choice makes -- so the
-- value takes the screen's own path.
--
-- Spec: the common label / tooltip fields, Pulldown's optional valueFn for
-- screens that keep the selected value in a sibling label, and step / bigStep
-- counted in entries (1 and 5).

local function pulldownEntryText(inst)
    local ok, text = pcall(function()
        return inst.Button:GetText()
    end)
    if not ok or text == nil then
        return nil
    end
    return tostring(text)
end

-- Commit one entry. Mirrors Choice's two wiring patterns: a top-level
-- selection callback taking the entry's voids, or a per-entry button callback
-- for the screens that wire each entry with its own closure.
local function firePulldownEntry(item, inst)
    local callback = PullDownProbe.callbackFor(item._control)
    if callback ~= nil then
        local v1, v2
        pcall(function()
            v1 = inst.Button:GetVoid1()
            v2 = inst.Button:GetVoid2()
        end)
        local ok, err = pcall(callback, v1, v2)
        if not ok then
            Log.error(
                "BaseMenu pulldown slider '" .. tostring(item.controlName) .. "' callback failed: " .. tostring(err)
            )
        end
        return
    end
    local perEntry = PullDownProbe.buttonCallbackFor(inst.Button, Mouse.eLClick)
    if perEntry == nil then
        Log.warn(
            "BaseMenu pulldown slider '"
                .. tostring(item.controlName)
                .. "': no selection callback captured, the value will not change"
        )
        return
    end
    local ok, err = pcall(perEntry)
    if not ok then
        Log.error(
            "BaseMenu pulldown slider '" .. tostring(item.controlName) .. "' entry callback failed: " .. tostring(err)
        )
    end
end

function BaseMenuItems.PulldownSlider(spec)
    assertLabel(spec, "PulldownSlider")
    assertTooltip(spec, "PulldownSlider")
    Log.check(
        spec.valueFn == nil or type(spec.valueFn) == "function",
        "PulldownSlider.valueFn must be a function if provided"
    )
    local item = {
        kind = "slider",
        _control = resolveControl(spec, "PulldownSlider"),
        _valueFn = spec.valueFn,
        step = spec.step or 1,
        bigStep = spec.bigStep or 5,
    }
    copyCommonFields(spec, item)
    item.isNavigable = isNavigable
    item.isActivatable = pulldownIsActivatable
    function item:announce(menu)
        return composeSpeech(self, pulldownValueParts(self))
    end
    function item:activate(menu)
        SpeechPipeline.speak(self:announce(menu))
    end
    function item:adjust(menu, dir, big)
        if not self:isActivatable() then
            SpeechPipeline.speak(self:announce(menu))
            return
        end
        local entries = PullDownProbe.entriesFor(self._control)
        if entries == nil or #entries == 0 then
            Log.warn(
                "BaseMenu '"
                    .. tostring(menu.name)
                    .. "' pulldown slider '"
                    .. tostring(self.controlName)
                    .. "': no entries captured"
            )
            SpeechPipeline.speak(self:announce(menu))
            return
        end
        local current = pulldownCurrentValue(self)
        local index
        for i, inst in ipairs(entries) do
            if pulldownEntryText(inst) == current then
                index = i
                break
            end
        end
        -- A value no entry carries (a screen that left a stale label, or a
        -- range that shrank under another setting): step in from the end the
        -- user is heading away from, so the first press lands on a real entry
        -- instead of doing nothing.
        if index == nil then
            index = dir > 0 and 0 or #entries + 1
        end
        local target = index + (big and self.bigStep or self.step) * dir
        if target < 1 then
            target = 1
        end
        if target > #entries then
            target = #entries
        end
        if target ~= index then
            firePulldownEntry(self, entries[target])
        end
        SpeechPipeline.speak(self:announce(menu))
    end
    return item
end

-- Group -------------------------------------------------------------------
--
-- Nested drill-in item. Announces its label like a button; on Right / Enter
-- the menu switches to the group's children list (one level deeper). The
-- children list can be provided statically as `items`, or lazily as
-- `itemsFn` returning the child list on first access. The result is cached
-- on the instance: subsequent drills into the same Group object reuse the
-- same child objects so indices stay stable and child state (Textfield
-- originalText, cached closures) is preserved across navigation. To force
-- a rebuild (e.g. after Add AI / Remove / Defaults), rebuild the parent
-- list with fresh Group instances rather than mutating an existing one.
--
-- Spec:
--   textKey / labelText / labelFn    label source (one required)
--   tooltipKey / tooltipText / tooltipFn  optional tooltip
--   items                            static array of child items; OR
--   itemsFn                          fn() -> array
--   cached                           default true; when false the itemsFn
--                                    rebuilds on every drill. Use for
--                                    dynamic lists whose contents can
--                                    change between drills without an
--                                    explicit rebuild hook (e.g. game-
--                                    option checkboxes reshaped by a
--                                    map-script pulldown selection).
--                                    Ignored when `items` is provided.
--   visibilityControlName / visibilityControl  gates isNavigable on the
--                                    parent's list (screen-wide conditions
--                                    like random-world-size hiding the
--                                    slots group)
--   keepWhenShown                    when true, the group stays navigable
--                                    whenever its visibility control is
--                                    shown, even with zero navigable
--                                    children. For rows whose own label
--                                    carries essential read-only state
--                                    (e.g. an MP staging slot: after the
--                                    host readies up every editable child
--                                    hides, but the slot must stay reachable
--                                    so the player can still review who is
--                                    in it and whether they are ready).
--                                    Requires a visibility control; ignored
--                                    without one.
--
-- Groups are not leaves: activate drills; adjust is a no-op (Right drilling
-- is handled by the menu container via kind checks).
--
-- A Group with no navigable children is itself non-navigable: the parent's
-- nav (Up/Down, cross-group jump, search corpus, first-valid-on-open) skips
-- it so empty drillables don't appear in the list (e.g. a Wonders group on
-- the production chooser disappears when the city has no wonders to build).
-- The keepWhenShown opt-out reverses this for rows that must persist as a
-- read-only label; drilling such an empty group just re-announces its label.
-- For cached=false groups this re-evaluates each check, so children() may
-- be invoked once per nav step; cached=true groups pay it once.

function BaseMenuItems.Group(spec)
    assertLabel(spec, "Group")
    assertTooltip(spec, "Group")
    Log.check(type(spec.items) == "table" or type(spec.itemsFn) == "function", "Group needs items or itemsFn")
    local item = {
        kind = "group",
        _items = spec.items,
        _itemsFn = spec.itemsFn,
        _cached = spec.cached ~= false,
        _keepWhenShown = spec.keepWhenShown == true,
        _cache = nil,
    }
    if spec.visibilityControl ~= nil then
        item._visibilityControl = spec.visibilityControl
    elseif spec.visibilityControlName ~= nil then
        item.visibilityControlName = spec.visibilityControlName
        item._visibilityControl = Controls[spec.visibilityControlName]
        if item._visibilityControl == nil then
            Log.warn("BaseMenuItems Group: missing visibility control '" .. spec.visibilityControlName .. "'")
        end
    end
    copyCommonFields(spec, item)
    function item:isNavigable()
        if self._visibilityControl ~= nil and self._visibilityControl:IsHidden() then
            return false
        end
        if self._keepWhenShown and self._visibilityControl ~= nil then
            return true
        end
        for _, child in ipairs(self:children()) do
            if child:isNavigable() then
                return true
            end
        end
        return false
    end
    function item:isActivatable()
        return self:isNavigable()
    end
    function item:children()
        if self._cached and self._cache ~= nil then
            return self._cache
        end
        local built
        if self._itemsFn ~= nil then
            local ok, result = pcall(self._itemsFn)
            if not ok then
                Log.error(
                    "BaseMenuItems Group '"
                        .. tostring(self.textKey or self.labelText or "?")
                        .. "' itemsFn failed: "
                        .. tostring(result)
                )
                built = {}
            else
                built = result or {}
            end
        else
            built = self._items or {}
        end
        if self._cached then
            self._cache = built
        end
        return built
    end
    function item:announce(menu)
        return composeSpeech(self, { resolveLabel(self) })
    end
    -- The menu container handles drill semantics (kind == "group" branch in
    -- onEnter / onRight); activate is here for symmetry so any caller that
    -- uses item:activate gets the same drill effect via the container.
    function item:activate(menu)
        -- No-op here: drilling is handled by the container. We could
        -- forward to the container, but doing so would duplicate the kind
        -- check already present in onEnter.
    end
    function item:adjust(menu, dir, big) end
    return item
end

-- Textfield ---------------------------------------------------------------

-- Try the screen-supplied valueFn for a canonical reading of the field's
-- current value. Used for screens where Civ V's EditBox GetText is
-- unreliable (the focused EditBox keeps a separate typing buffer that's
-- cleared by TakeFocus and by arrow-key navigation, so GetText returns ""
-- even when SetText put text into the displayed area). Returns nil if the
-- field doesn't carry a valueFn or the call errors / yields no value.
local function tryValueFn(item)
    if type(item.valueFn) ~= "function" then
        return nil
    end
    local ok, v = pcall(item.valueFn, item)
    if not ok then
        Log.error("BaseMenuItems Textfield '" .. tostring(item.controlName) .. "' valueFn failed: " .. tostring(v))
        return nil
    end
    if v == nil or v == "" then
        return nil
    end
    return tostring(v)
end

local function textfieldCurrentValue(item)
    local ok, text = pcall(function()
        return item._control:GetText()
    end)
    if ok and text ~= nil and text ~= "" then
        return tostring(text)
    end
    local fallback = tryValueFn(item)
    if fallback ~= nil then
        return fallback
    end
    return Text.key("TXT_KEY_CIVVACCESS_TEXTFIELD_BLANK")
end

-- Shared with BaseMenuEditMode for commit-value announcement (returns the
-- blank sentinel when no value is readable) and for capturing originalText
-- at edit-mode push (returns nil so the caller can default to "").
BaseMenuItems._textfieldCurrentValue = textfieldCurrentValue

local function textfieldCanonicalForRestore(item)
    local ok, text = pcall(function()
        return item._control:GetText()
    end)
    if ok and text ~= nil and text ~= "" then
        return tostring(text)
    end
    return tryValueFn(item)
end
BaseMenuItems._textfieldCanonicalForRestore = textfieldCanonicalForRestore

-- Shared with BaseMenuEditMode for commit-value announcement.
BaseMenuItems._textfieldCurrentValue = textfieldCurrentValue

function BaseMenuItems.Textfield(spec)
    assertLabel(spec, "Textfield")
    assertTooltip(spec, "Textfield")
    Log.check(
        spec.priorCallback == nil or type(spec.priorCallback) == "function",
        "Textfield '" .. tostring(spec.controlName) .. "' priorCallback must be a function"
    )
    Log.check(
        spec.valueFn == nil or type(spec.valueFn) == "function",
        "Textfield '" .. tostring(spec.controlName) .. "' valueFn must be a function"
    )
    Log.check(
        spec.unitsFn == nil or type(spec.unitsFn) == "function",
        "Textfield '" .. tostring(spec.controlName) .. "' unitsFn must be a function"
    )
    local item = {
        kind = "textfield",
        _control = resolveControl(spec, "Textfield"),
        priorCallback = spec.priorCallback,
        -- true when priorCallback only validates, so an Esc restore may run
        -- it with the restored text (see BaseMenuEditMode). Never set for a
        -- callback that can commit.
        restoreValidates = spec.restoreValidates == true,
        valueFn = spec.valueFn,
        -- Optional units/suffix read live and appended to the value, so a bare
        -- number reads with its unit ("2 hours" / "90 seconds"). Used by the
        -- MP turn-timer field, whose unit flips between hours and seconds.
        _unitsFn = spec.unitsFn,
    }
    copyCommonFields(spec, item)
    if spec.visibilityControlName ~= nil then
        item.visibilityControlName = spec.visibilityControlName
        item._visibilityControl = Controls[spec.visibilityControlName]
        if item._visibilityControl == nil then
            Log.warn(
                "BaseMenuItems Textfield '"
                    .. tostring(spec.controlName)
                    .. "': missing visibility control '"
                    .. spec.visibilityControlName
                    .. "'"
            )
        end
    end
    -- Edit mode hides the box for a tick or two after an edit ends, to drop
    -- the engine's keyboard focus (BaseMenuEditMode releaseFocus). That hide
    -- is not the field going away: while _focusReleases is pending the box
    -- counts as shown, so the menu re-exposed by the edit's end lands back
    -- on the field instead of stepping past it.
    function item:isNavigable()
        if self._control == nil then
            return false
        end
        if self._control:IsHidden() and (self._focusReleases or 0) == 0 then
            return false
        end
        if self._visibilityControl ~= nil and self._visibilityControl:IsHidden() then
            return false
        end
        return true
    end
    function item:isActivatable()
        return self:isNavigable() and not self._control:IsDisabled()
    end
    function item:announce(menu)
        local value = textfieldCurrentValue(self)
        if self._unitsFn ~= nil then
            local ok, units = pcall(self._unitsFn)
            if not ok then
                Log.error(
                    "BaseMenuItems Textfield '" .. tostring(self.controlName) .. "' unitsFn failed: " .. tostring(units)
                )
            elseif units ~= nil and units ~= "" then
                value = value .. " " .. tostring(units)
            end
        end
        return composeSpeech(self, {
            resolveLabel(self),
            Text.key("TXT_KEY_CIVVACCESS_TEXTFIELD_EDIT"),
            value,
        })
    end
    function item:activate(menu)
        BaseMenuEditMode.push(menu, self)
    end
    function item:adjust(menu, dir, big) end
    return item
end

-- Virtual slider / toggle ------------------------------------------------
--
-- Settings-menu items for preferences that have no Civ V XML widget behind
-- them (mod-side prefs like master volume or scanner auto-move). Unlike
-- Slider / Checkbox, these don't read or write a Controls.X userdata; they
-- delegate to a getValue / setValue pair the caller supplies, and the
-- caller's setValue is responsible for any persistence + side effects
-- (Prefs.setX, audio.set_master_volume, etc.).

-- VirtualSlider: kind "slider" so BaseMenu's onLeft / onRight call adjust.
-- Caller supplies getValue() -> number in [0,1], setValue(number), and a
-- labelFn(value) -> string used by announce so the speech reads the live
-- value without a Controls label control.
function BaseMenuItems.VirtualSlider(spec)
    assertLabel(spec, "VirtualSlider")
    assertTooltip(spec, "VirtualSlider")
    Log.check(type(spec.getValue) == "function", "VirtualSlider needs getValue fn")
    Log.check(type(spec.setValue) == "function", "VirtualSlider needs setValue fn")
    Log.check(type(spec.labelFn) == "function", "VirtualSlider needs labelFn(value) fn")
    local item = {
        kind = "slider",
        _getValue = spec.getValue,
        _setValue = spec.setValue,
        _labelFn = spec.labelFn,
        step = spec.step or STEP_SMALL,
        bigStep = spec.bigStep or STEP_BIG,
    }
    copyCommonFields(spec, item)
    function item:isNavigable()
        return true
    end
    function item:isActivatable()
        return true
    end
    function item:announce(menu)
        local ok, value = pcall(self._getValue)
        if not ok then
            Log.error("BaseMenuItems VirtualSlider getValue failed: " .. tostring(value))
            return resolveLabel(self)
        end
        local ok2, label = pcall(self._labelFn, value)
        if not ok2 then
            Log.error("BaseMenuItems VirtualSlider labelFn failed: " .. tostring(label))
            return resolveLabel(self)
        end
        return composeSpeech(self, { label })
    end
    function item:activate(menu)
        SpeechPipeline.speak(self:announce(menu))
    end
    function item:adjust(menu, dir, big)
        local ok, cur = pcall(self._getValue)
        if not ok then
            Log.error("BaseMenuItems VirtualSlider getValue failed: " .. tostring(cur))
            return
        end
        local delta = (big and self.bigStep or self.step) * dir
        local next = cur + delta
        if next < 0 then
            next = 0
        end
        if next > 1 then
            next = 1
        end
        if next == cur then
            SpeechPipeline.speak(self:announce(menu))
            return
        end
        local okSet, err = pcall(self._setValue, next)
        if not okSet then
            Log.error("BaseMenuItems VirtualSlider setValue failed: " .. tostring(err))
            return
        end
        SpeechPipeline.speak(self:announce(menu))
    end
    return item
end

-- VirtualToggle: kind "checkbox" semantics on a bool getValue / setValue
-- pair. activate flips the value via setValue and re-announces. Same
-- announcement shape as the XML-backed Checkbox: "Label, on" / "Label, off".
function BaseMenuItems.VirtualToggle(spec)
    assertLabel(spec, "VirtualToggle")
    assertTooltip(spec, "VirtualToggle")
    Log.check(type(spec.getValue) == "function", "VirtualToggle needs getValue fn")
    Log.check(type(spec.setValue) == "function", "VirtualToggle needs setValue fn")
    local item = {
        kind = "checkbox",
        _getValue = spec.getValue,
        _setValue = spec.setValue,
    }
    copyCommonFields(spec, item)
    function item:isNavigable()
        return true
    end
    function item:isActivatable()
        return true
    end
    function item:announce(menu)
        local ok, value = pcall(self._getValue)
        if not ok then
            Log.error("BaseMenuItems VirtualToggle getValue failed: " .. tostring(value))
            return resolveLabel(self)
        end
        local stateKey = value and "TXT_KEY_CIVVACCESS_CHECK_ON" or "TXT_KEY_CIVVACCESS_CHECK_OFF"
        local base = Text.format("TXT_KEY_CIVVACCESS_LABEL_STATE", resolveLabel(self), Text.key(stateKey))
        return composeSpeech(self, { base })
    end
    function item:activate(menu)
        local ok, cur = pcall(self._getValue)
        if not ok then
            Log.error("BaseMenuItems VirtualToggle getValue failed: " .. tostring(cur))
            return
        end
        local okSet, err = pcall(self._setValue, not cur)
        if not okSet then
            Log.error("BaseMenuItems VirtualToggle setValue failed: " .. tostring(err))
            return
        end
        BaseMenuItems.clickAck()
        SpeechPipeline.speak(self:announce(menu))
    end
    function item:adjust(menu, dir, big) end
    return item
end

return BaseMenuItems
