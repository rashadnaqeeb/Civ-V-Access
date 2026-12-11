-- Markup stripping for Civ V text. Strips engine tokens ([NEWLINE], [COLOR_*],
-- [ICON_*], etc.), substitutes registered icons with spoken text, and
-- normalizes whitespace. Never invents or rewords content.

TextFilter = {}

local _iconMap = {}

-- `aliases` is an optional list of extra spoken forms that should collapse
-- the icon when adjacent to the substituted text. The icon is always
-- substituted with `spoken`, never an alias; aliases only participate in
-- the dedup check. This covers cases where the same glyph sits next to
-- grammatical variants of its label (happiness/happy) that plain suffix
-- rules won't bridge.
function TextFilter.registerIcon(name, spoken, aliases)
    _iconMap[name] = { spoken = spoken, aliases = aliases or {} }
end

-- Strip control chars except \n \r \t.
local function stripControl(s)
    return (s:gsub("[%z\1-\8\11\12\14-\31]", ""))
end

-- Escape Lua pattern metacharacters so a spoken form containing e.g. "."
-- or "-" matches literally in the adjacency check below.
local function escapePattern(s)
    return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
end

-- Duplicate-speech guards. Base-game text often pairs an icon with its
-- English label (e.g. "has higher [ICON_STRENGTH] Combat Strength") so
-- the glyph visually reinforces the word for sighted readers. When we
-- substitute the icon with its spoken form ("combat strength") the
-- screen reader hears the same phrase twice. These helpers detect the
-- overlap so substituteIcons can drop the token entirely in that case.
-- Match is case-insensitive and whitespace-tolerant, and the adjacent
-- phrase must sit on word boundaries (no false hit on "gold"/"golden").
-- The `s?` before the boundary lets a singular spoken form collapse
-- against an adjacent English plural.
--
-- _matchesAfter also peeks past up to two short alphabetic qualifier
-- words sitting between the icon and the labelled noun, covering engine
-- patterns like "[ICON_HAPPINESS_1] Local Happiness",
-- "[ICON_HAPPINESS_4] Very Unhappy", and "[ICON_HAPPINESS_1] Public
-- Opinion Happiness" without doubling the noun. Any non-alphabetic byte
-- (digit, punctuation, bracket) aborts the look-ahead so the matcher
-- never reaches past a clause boundary.
local function _matchesAfter(after, phrase)
    if phrase == "" then
        return false
    end
    local aligned = after:lower() .. "\0"
    local trailerPat = "^%s*" .. escapePattern(phrase:lower()) .. "s?[^%w]"
    if aligned:find(trailerPat) then
        return true
    end
    local remaining = aligned
    for _ = 1, 2 do
        remaining = remaining:match("^%s*(.*)$") or ""
        local rest = remaining:match("^%a+(.*)")
        if rest == nil then
            return false
        end
        remaining = rest
        if remaining:find(trailerPat) then
            return true
        end
    end
    return false
end

local function _matchesBefore(before, phrase)
    if phrase == "" then
        return false
    end
    local aligned = "\0" .. before:lower()
    return aligned:find("[^%w]" .. escapePattern(phrase:lower()) .. "s?%s*$") ~= nil
end

local function substituteIcons(s)
    local out = {}
    local cursor = 1
    while true do
        local startIdx, endIdx, name = s:find("%[(ICON_[A-Z0-9_]+)%]", cursor)
        if startIdx == nil then
            out[#out + 1] = s:sub(cursor)
            break
        end
        out[#out + 1] = s:sub(cursor, startIdx - 1)

        local record = _iconMap[name]
        local spoken
        if record == nil then
            spoken = ""
        else
            spoken = record.spoken
            if spoken ~= "" then
                local before = s:sub(1, startIdx - 1)
                local after = s:sub(endIdx + 1)
                local collapsed = _matchesAfter(after, spoken) or _matchesBefore(before, spoken)
                if not collapsed then
                    for _, alias in ipairs(record.aliases) do
                        if _matchesAfter(after, alias) or _matchesBefore(before, alias) then
                            collapsed = true
                            break
                        end
                    end
                end
                if collapsed then
                    spoken = ""
                end
            end
        end

        -- Game text sometimes glues an icon directly to an adjacent token
        -- with no separating space ("0[ICON_INFLUENCE]" for a city-state
        -- contender, "42[ICON_INFLUENCE] Washington"). Substituting the
        -- spoken word in place would fuse it ("0influence"). Insert a word
        -- boundary when the substituted form abuts an alphanumeric char on
        -- either side; the final whitespace collapse normalizes any double
        -- space. Punctuation neighbours are left alone so no " ." is created.
        if spoken ~= "" then
            if s:sub(startIdx - 1, startIdx - 1):match("%w") then
                spoken = " " .. spoken
            end
            if s:sub(endIdx + 1, endIdx + 1):match("%w") then
                spoken = spoken .. " "
            end
        end

        out[#out + 1] = spoken
        cursor = endIdx + 1
    end
    return table.concat(out)
end

function TextFilter.filter(text)
    if text == nil then
        return ""
    end
    local s = tostring(text)

    -- Civ uses an ASCII-dash separator ("----------------") between
    -- sections of composite tooltips (notably GetHelpTextForBuilding
    -- divides cost / contributions from the prose Help with one;
    -- GetYieldTooltip wraps base / modifier rows with one each). Without
    -- the strip the screen reader would say "dash" sixteen times mid-
    -- tooltip. Strip runs of 4+ dashes; shorter runs (e.g. "-3" or "--")
    -- are left for legitimate uses. Done before the fast-path check
    -- because pre-split chunks (CityStats splits on [NEWLINE] then filters
    -- each piece) can present a pure-dash chunk with no markup, which
    -- otherwise bypasses the slow path entirely.
    s = s:gsub("%-%-%-%-+", "")

    -- Fast path: no brackets, no emdash, no control chars. The
    -- punctuation-adjacency cleanup still has to run for plain inputs
    -- that carry "., " or ",." without going through any markup token.
    if not s:find("[%[\194-\244%z\1-\8\11\12\14-\31]") and not s:find("\226\128\148") then
        while s:find(",%s*,") do
            s = s:gsub(",%s*,", ",")
        end
        s = s:gsub("([%.!?:])%s*,%s*", "%1 ")
        s = s:gsub(",%s*(%.)%s*", "%1 ")
        return (s:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", ""))
    end

    s = stripControl(s)
    -- [NEWLINE] is the engine's line break in display text. It often
    -- separates list items (e.g. league vote tallies "20 for X from X
    -- [NEWLINE] 5 for Y from Y ...") or paragraph chunks. A bare space
    -- runs adjacent items together with no pause. A comma both gives the
    -- screen reader a pause and reads naturally as a list separator.
    -- Sentence-ender cleanup below collapses ". , " back to ". " when
    -- the preceding chunk already ends in punctuation.
    -- Collapse consecutive [NEWLINE] tokens (paragraph breaks) into one
    -- before substitution; Lua patterns can't quantify a capture group,
    -- so iterate until stable.
    while s:find("%[NEWLINE%]%s*%[NEWLINE%]") do
        s = s:gsub("%[NEWLINE%]%s*%[NEWLINE%]", "[NEWLINE]")
    end
    s = s:gsub("%[NEWLINE%]", ", ")
    -- Strip color / closing markup BEFORE icon substitution so the dedup
    -- adjacency check sees clean text. Civ's pedia wraps the label that
    -- sits next to an icon in [COLOR_*]...[ENDCOLOR] (e.g.
    -- "[ICON_GOLD] [COLOR_POSITIVE_TEXT]Gold[ENDCOLOR]"); if the color
    -- tokens are still present when the icon runs, the dedup fails and
    -- the screen reader hears the label twice.
    s = s:gsub("%[COLOR_[A-Z0-9_]+%]", "")
    s = s:gsub("%[ENDCOLOR%]", "")
    -- Closing tags: [/COLOR] and [/RED] appear in tutorial and advisor copy.
    -- The catch-all below excludes the slash, so these would leak through.
    s = s:gsub("%[/[A-Z_0-9]+%]", "")
    -- Civilopedia link markup: [LINK=IMPROVEMENT_FARM]Farm[\LINK] wraps a
    -- label with a clickable jump-target. The opener carries an `=` payload
    -- and the closer uses a backslash, so neither matches the catch-all or
    -- the forward-slash closer rule above. Strip both tags while keeping
    -- the label text between them.
    s = s:gsub("%[LINK=[^%]]+%]", "")
    s = s:gsub("%[\\LINK%]", "")
    s = substituteIcons(s)
    -- Catch-all for remaining uppercase bracket tokens ([STYLE_*], [TAB],
    -- [BULLET], unregistered ICON_*, ...). Unregistered icons fall here
    -- and vanish silently; any icon worth speaking has to be in the
    -- registry.
    s = s:gsub("%[([A-Z_0-9]+)%]", "")
    -- Emdash (U+2014, UTF-8 E2 80 94) -> space; screen readers say "dash".
    s = s:gsub("\226\128\148", " ")
    -- Artifacts left by tag removal.
    s = s:gsub(":%.", ".")
    -- An empty field between two commas reads as "comma comma": a line that
    -- was only markup (an icon or colour run with nothing registered to
    -- speak), or a caller's ", " join meeting a [NEWLINE]-led chunk
    -- ("Settler, 10 turns, " .. "[NEWLINE]Moves: 2"). Drop the empty field
    -- first, so the punctuation rules below see one comma, not the second
    -- half of a pair ("Citizens., , Moves" must not leave "Citizens. ,").
    while s:find(",%s*,") do
        s = s:gsub(",%s*,", ",")
    end
    -- A preceding sentence-ender or list-introducing colon already gives
    -- the reader a pause; the [NEWLINE]-derived comma would read as
    -- "period comma" or "colon comma". Drop the comma.
    s = s:gsub("([%.!?:])%s*,%s*", "%1 ")
    -- Same call but with the comma leading: a comma immediately followed
    -- by a period reads as "comma period". Drop the comma; the period
    -- carries the pause.
    s = s:gsub(",%s*(%.)%s*", "%1 ")
    -- Whitespace collapse + trim. Leading / trailing comma strip handles
    -- the case where text begins or ends with a [NEWLINE].
    s = s:gsub("%s+", " "):gsub("^[%s,]+", ""):gsub("[%s,]+$", "")
    return s
end

-- Split [NEWLINE]-delimited engine display text into clean per-line
-- speech rows: each chunk goes through TextFilter.filter (markup strip,
-- whitespace collapse) and empty chunks (leading newlines, paragraph
-- gaps) are dropped so a screen reader never lands on a silent item.
-- This is the row source for drillables built from the engine's prebuilt
-- breakdown strings (CityView stats, the VP Economic Overview per-city
-- happiness drills).
function TextFilter.splitLines(text)
    if text == nil or text == "" then
        return {}
    end
    local rows = {}
    local cursor = 1
    while true do
        local s, e = string.find(text, "%[NEWLINE%]", cursor, false)
        local chunk
        if s == nil then
            chunk = string.sub(text, cursor)
        else
            chunk = string.sub(text, cursor, s - 1)
        end
        local filtered = TextFilter.filter(chunk)
        if filtered ~= nil and filtered ~= "" then
            rows[#rows + 1] = filtered
        end
        if s == nil then
            break
        end
        cursor = e + 1
    end
    return rows
end
