-- Dev server, Lua side. The proxy runs a debug-only HTTP listener on
-- 127.0.0.1 (see the dev server section of src/proxy/proxy.c and
-- docs/llm-docs/dev-server.md) and hands every route that needs the game to
-- this file through the `devserver` table: poll() pops the one pending
-- request, respond() returns its plain-text reply.
--
-- Inert unless enabled. The proxy registers `devserver` only when a marker
-- file or env var turned the server on, so in a player's game this file
-- returns at its first line.
--
-- Contexts. Every Context that includes this file registers itself on
-- civvaccess_shared.devContexts under its ContextPtr ID with an env probe,
-- which is how /eval and /wait reach a chosen Context's live env (the proxy's
-- devserver.envOf turns any closure into its env table). A Context whose env
-- was wiped (load-from-game, the front-end / in-game skin switch) fails its
-- probe and is dropped; the Context that replaces it re-registers under the
-- same name on its own include. Contexts that carry the mod's input stack
-- (FrontendCommon's menus, WorldView) also offer to serve requests.
--
-- Serving. One TickPump subscriber per serving include, all under the same
-- name, so the latest include's closure is the one installed. It routes to
-- the newest live serving Context, and it touches only upvalues, so it keeps
-- working when its own env is the one that was wiped. A request may span
-- frames (input pacing, /wait, the speech settle): its state lives on
-- civvaccess_shared.devJob and is stepped once per tick until it answers.

if devserver == nil then
    return
end

DevServer = {}

-- Captured as upvalues: the router below runs after its env may have been
-- wiped, when every global it would read is nil.
local ds = devserver
local shared = civvaccess_shared
local pcall, pairs, type, tostring, select = pcall, pairs, type, tostring, select

shared.devContexts = shared.devContexts or {}

local WM_KEYDOWN = 256
local WM_SYSKEYDOWN = 260
local MOD_SHIFT, MOD_CTRL, MOD_ALT = 1, 2, 4
local VK_SHIFT, VK_CONTROL, VK_MENU = 16, 17, 18
-- Minimum spacing between key edges: long enough that the engine's message
-- pump runs between them (TickPump frames are also counted), so a modifier
-- is still held when its key is handled.
local STEP_MS = 40
local SETTLE_CAP_MS = 5000

local _contextName = "unregistered"
-- This env's liveness probe, stamped on every job it starts.
local _ownProbe = nil

-- === Helpers ===

local function pack(...)
    return { n = select("#", ...), ... }
end

local function finish(job, status, text)
    if shared.devJob == job then
        shared.devJob = nil
    end
    if not ds.respond(job.id, status, text) then
        -- The server gave up waiting (timeout); nothing is listening.
        if Log ~= nil then
            Log.warn("DevServer: reply to /" .. tostring(job.route) .. " arrived after the server gave up")
        end
    end
end

function DevServer.parseQuery(query)
    local params = {}
    for pair in (query or ""):gmatch("[^&]+") do
        local k, v = pair:match("^([^=]*)=?(.*)$")
        v = v:gsub("%%(%x%x)", function(h)
            return string.char(tonumber(h, 16))
        end)
        params[k] = v
    end
    return params
end

local function spokenBlock(cursor)
    local lines = ds.speechSince(cursor)
    if lines == "" then
        return "spoken: nothing\n"
    end
    return "spoken:\n" .. lines
end

-- Answer after speech has gone quiet: no new line for `settle` ms (and at
-- least that long since the action), capped at SETTLE_CAP_MS. The reply ends
-- with every line spoken since the request arrived.
local function settleStep(job)
    local now = ds.now()
    local _, quietFor = ds.speechState()
    local waited = now - job.settleStart
    local quiet = quietFor == nil or quietFor >= job.settle
    if (waited >= job.settle and quiet) or waited >= SETTLE_CAP_MS then
        finish(job, job.finalStatus, job.finalText .. spokenBlock(job.cursor))
    end
end

local function finishAfterSettle(job, status, text)
    job.finalStatus = status
    job.finalText = text
    job.settle = tonumber(job.params.settle) or job.defaultSettle or 250
    job.settleStart = ds.now()
    job.step = settleStep
    shared.devJob = job
    settleStep(job)
end

-- === Value printing ===

local function quoteString(s)
    return '"' .. s:gsub('[\\"]', "\\%0"):gsub("\n", "\\n"):gsub("\r", "\\r") .. '"'
end

local MAX_TABLE_ENTRIES = 100

local function keyLess(a, b)
    local ta, tb = type(a), type(b)
    if ta ~= tb then
        return ta < tb
    end
    if ta == "number" or ta == "string" then
        return a < b
    end
    return tostring(a) < tostring(b)
end

local function formatValue(v, depth, indent, seen)
    local t = type(v)
    if t == "string" then
        return quoteString(v)
    elseif t ~= "table" then
        return tostring(v)
    end
    if seen[v] then
        return "<cycle " .. tostring(v) .. ">"
    end
    if depth <= 0 then
        return tostring(v)
    end
    local keys = {}
    for k in pairs(v) do
        keys[#keys + 1] = k
    end
    if #keys == 0 then
        return "{}"
    end
    table.sort(keys, keyLess)
    seen[v] = true
    local inner = indent .. "  "
    local out = { "{" }
    for i, k in ipairs(keys) do
        if i > MAX_TABLE_ENTRIES then
            out[#out + 1] = inner .. "... (" .. (#keys - MAX_TABLE_ENTRIES) .. " more)"
            break
        end
        local label
        if type(k) == "string" and k:match("^[%a_][%w_]*$") then
            label = k
        else
            label = "[" .. formatValue(k, 0, inner, seen) .. "]"
        end
        out[#out + 1] = inner .. label .. " = " .. formatValue(v[k], depth - 1, inner, seen) .. ","
    end
    seen[v] = nil
    out[#out + 1] = indent .. "}"
    return table.concat(out, "\n")
end

-- Tables print `depth` levels deep (default 2), keys sorted, cycles marked.
function DevServer.format(v, depth)
    return formatValue(v, depth or 2, "", {})
end

-- === Key names ===
-- Names are virtual-key codes, not characters: on an AZERTY keyboard "A"
-- is the key Windows reports as VK_A, wherever it sits. Case-insensitive;
-- a VK_ prefix and 0x-hex codes are accepted too.

local VK = {}
local VK_NAME = {}

local function def(code, canonical, ...)
    VK[canonical:upper()] = code
    VK_NAME[code] = canonical
    for i = 1, select("#", ...) do
        VK[(select(i, ...)):upper()] = code
    end
end

def(8, "Backspace", "BACK")
def(9, "Tab")
def(12, "Clear")
def(13, "Enter", "RETURN")
def(16, "Shift")
def(17, "Ctrl", "CONTROL")
def(18, "Alt", "MENU")
def(19, "Pause")
def(20, "CapsLock", "CAPITAL")
def(27, "Escape", "ESC")
def(32, "Space")
def(33, "PageUp", "PGUP", "PRIOR")
def(34, "PageDown", "PGDN", "NEXT")
def(35, "End")
def(36, "Home")
def(37, "Left")
def(38, "Up")
def(39, "Right")
def(40, "Down")
def(45, "Insert", "INS")
def(46, "Delete", "DEL")
for i = 0, 9 do
    def(48 + i, tostring(i))
    def(96 + i, "Numpad" .. i)
end
for i = 0, 25 do
    def(65 + i, string.char(65 + i))
end
def(106, "Multiply")
def(107, "Add")
def(108, "Separator")
def(109, "Subtract")
def(110, "Decimal")
def(111, "Divide")
for i = 1, 24 do
    def(111 + i, "F" .. i)
end
def(144, "NumLock")
def(145, "ScrollLock", "SCROLL")
def(186, ";", "OEM_1", "Semicolon")
def(187, "=", "OEM_PLUS", "Plus", "Equals")
def(188, ",", "OEM_COMMA", "Comma")
def(189, "-", "OEM_MINUS", "Minus")
def(190, ".", "OEM_PERIOD", "Period")
def(191, "/", "OEM_2", "Slash", "Question")
def(192, "`", "OEM_3", "Grave", "Backtick")
def(219, "[", "OEM_4", "LeftBracket")
def(220, "\\", "OEM_5", "Backslash")
def(221, "]", "OEM_6", "RightBracket")
def(222, "'", "OEM_7", "Quote", "Apostrophe")

local MOD_WORDS = { SHIFT = MOD_SHIFT, CTRL = MOD_CTRL, CONTROL = MOD_CTRL, ALT = MOD_ALT }

function DevServer.keyCode(name)
    local upper = name:upper():gsub("^VK_", "")
    local code = VK[upper]
    if code == nil and upper:match("^0X%x+$") then
        code = tonumber(upper:sub(3), 16)
    end
    return code
end

function DevServer.chordName(vk, mods)
    local parts = {}
    mods = mods or 0
    if mods % 4 >= MOD_CTRL then
        parts[#parts + 1] = "Ctrl"
    end
    if mods % 8 >= MOD_ALT then
        parts[#parts + 1] = "Alt"
    end
    if mods % 2 >= MOD_SHIFT then
        parts[#parts + 1] = "Shift"
    end
    parts[#parts + 1] = VK_NAME[vk] or string.format("0x%02X", vk)
    return table.concat(parts, "+")
end

-- "Ctrl+Shift+S Down*3 Enter" -> { {vk, mods, label}, ... }, or nil and the
-- offending token. Chords are separated by whitespace; `*N` repeats one.
function DevServer.parseChords(spec)
    local out = {}
    for token in (spec or ""):gmatch("%S+") do
        local body, count = token:match("^(.-)%*(%d+)$")
        if body == nil or body == "" then
            body, count = token, "1"
        end
        local parts = {}
        for p in (body .. "+"):gmatch("(.-)%+") do
            parts[#parts + 1] = p
        end
        local keyName = parts[#parts]
        local vk = keyName ~= nil and keyName ~= "" and DevServer.keyCode(keyName) or nil
        if vk == nil then
            return nil, token
        end
        local mods = 0
        for i = 1, #parts - 1 do
            local bit = MOD_WORDS[parts[i]:upper()]
            if bit == nil then
                return nil, token
            end
            if mods % (bit * 2) < bit then
                mods = mods + bit
            end
        end
        for _ = 1, tonumber(count) do
            out[#out + 1] = { vk = vk, mods = mods, label = DevServer.chordName(vk, mods) }
        end
    end
    return out
end

-- === Contexts ===

local function alive(entry)
    local ok, live = pcall(entry.probe)
    return ok and live
end

local function liveContexts()
    local names = {}
    for name, entry in pairs(shared.devContexts) do
        if alive(entry) then
            names[#names + 1] = name
        else
            shared.devContexts[name] = nil
        end
    end
    table.sort(names)
    return names
end

-- Any function owned by the handler: its env is the handler's Context env.
local function handlerFunction(h)
    if type(h._envProbe) == "function" then
        return h._envProbe
    end
    for _, k in ipairs({ "onActivate", "tick", "onDeactivate" }) do
        if type(h[k]) == "function" then
            return h[k]
        end
    end
    for _, b in ipairs(h.bindings or {}) do
        if type(b.fn) == "function" then
            return b.fn
        end
    end
    for _, v in pairs(h) do
        if type(v) == "function" then
            return v
        end
    end
    return nil
end

-- name: a registered Context ID, "top" (the env of the handler on top of the
-- stack), or empty for the default: WorldView in a game, otherwise top.
function DevServer.resolveEnv(name)
    if name == nil or name == "" then
        local wv = shared.devContexts.WorldView
        if wv ~= nil and alive(wv) then
            name = "WorldView"
        elseif HandlerStack.active() ~= nil then
            name = "top"
        else
            name = _contextName
        end
    end
    if name == "top" then
        local h = HandlerStack.active()
        if h == nil then
            return nil, "the handler stack is empty"
        end
        local fn = handlerFunction(h)
        if fn == nil then
            return nil, "top handler '" .. tostring(h.name) .. "' owns no function to find its env from"
        end
        return ds.envOf(fn), "top (" .. tostring(h.name) .. ")"
    end
    local entry = shared.devContexts[name]
    if entry == nil or not alive(entry) then
        return nil, "no live Context named '" .. name .. "'; live: " .. table.concat(liveContexts(), ", ")
    end
    return ds.envOf(entry.probe), name
end

-- === Routes ===

local routes = {}
DevServer._routes = routes

local function compile(src, chunk, env)
    local fn = ds.load("return " .. src, chunk, env)
    if fn ~= nil then
        return fn
    end
    return ds.load(src, chunk, env)
end

function routes.eval(job)
    local src = job.body ~= "" and job.body or job.params.code
    if src == nil or src == "" then
        finish(job, 400, "[empty] POST Lua source as the body (or ?code=)\n")
        return
    end
    local env, envName = DevServer.resolveEnv(job.params.context)
    if env == nil then
        finish(job, 400, "[context] " .. envName .. "\n")
        return
    end
    local fn, err = compile(src, "=eval", env)
    if fn == nil then
        finish(job, 400, "context: " .. envName .. "\n[compile] " .. tostring(err) .. "\n")
        return
    end
    local r = pack(pcall(fn))
    local depth = tonumber(job.params.depth) or 2
    local out = { "context: " .. envName }
    local status = 200
    if not r[1] then
        status = 500
        out[#out + 1] = "[error] " .. tostring(r[2])
    elseif r.n == 1 then
        out[#out + 1] = "=> (no value)"
    else
        for i = 2, r.n do
            out[#out + 1] = "=> " .. DevServer.format(r[i], depth)
        end
    end
    job.defaultSettle = 100
    finishAfterSettle(job, status, table.concat(out, "\n") .. "\n")
end

function routes.wait(job)
    local src = job.body ~= "" and job.body or job.params.expr
    local speech = job.params.speech
    local fn
    local envName = "none"
    if src ~= nil and src ~= "" then
        local env
        env, envName = DevServer.resolveEnv(job.params.context)
        if env == nil then
            finish(job, 400, "[context] " .. envName .. "\n")
            return
        end
        local err
        fn, err = ds.load("return " .. src, "=wait", env)
        if fn == nil then
            finish(job, 400, "[compile] " .. tostring(err) .. "\n")
            return
        end
    elseif speech == nil or speech == "" then
        finish(job, 400, "[empty] POST a Lua expression as the body (or ?expr=), or pass ?speech=TEXT\n")
        return
    end
    job.timeout = tonumber(job.params.timeout) or 10000
    -- Checked every `interval` ms, not every frame: an expression that reads
    -- engine state each frame is the UI-side half of the multiplayer
    -- lock-order deadlock (docs/llm-docs/mp-deadlock.md).
    job.interval = tonumber(job.params.interval) or 100
    job.nextCheck = 0
    job.checks = 0
    local function report(j, satisfied, extra)
        return "satisfied: "
            .. satisfied
            .. "\nchecks: "
            .. j.checks
            .. "\nelapsed ms: "
            .. (ds.now() - j.started)
            .. "\ncontext: "
            .. envName
            .. "\n"
            .. (extra or "")
    end
    job.step = function(j)
        local now = ds.now()
        if now < j.nextCheck then
            return
        end
        j.nextCheck = now + j.interval
        j.checks = j.checks + 1
        local value = true
        if fn ~= nil then
            local r = pack(pcall(fn))
            if not r[1] then
                finish(j, 500, report(j, "no", "[error] " .. tostring(r[2]) .. "\n"))
                return
            end
            value = r[2]
        end
        if value and speech ~= nil and speech ~= "" then
            value = ds.speechSince(j.cursor):find(speech, 1, true) ~= nil
        end
        if value then
            local extra = fn ~= nil and ("value: " .. DevServer.format(value, 1) .. "\n") or ""
            finish(j, 200, report(j, "yes", extra) .. spokenBlock(j.cursor))
        elseif ds.now() - j.started >= j.timeout then
            finish(j, 200, report(j, "no") .. spokenBlock(j.cursor))
        end
    end
    shared.devJob = job
    job.step(job)
end

-- Hook seam: whether the game (not the front end) is up.
function DevServer._inGame()
    return ContextPtr ~= nil and ContextPtr:LookUpControl("/InGame") ~= nil
end

local function currentItemText(h)
    if type(h._indices) ~= "table" then
        return nil
    end
    local items = h._items
    if h.tabs ~= nil and h._tabIndex ~= nil and h.tabs[h._tabIndex] ~= nil then
        items = h.tabs[h._tabIndex]._items
    end
    local level = h._level or 1
    for l = 1, level - 1 do
        local parent = items and items[h._indices[l]]
        if parent == nil or type(parent.children) ~= "function" then
            return nil
        end
        items = parent:children()
    end
    local idx = h._indices[level] or 1
    local item = items and items[idx]
    if item == nil or type(item.announce) ~= "function" then
        return nil
    end
    local text = item:announce(h)
    if TextFilter ~= nil and type(text) == "string" then
        text = TextFilter.filter(text)
    end
    return tostring(text) .. " (level " .. level .. ", index " .. idx .. ")"
end

local function handlerLabel(h)
    local s = tostring(h.name)
    if h.capturesAllInput then
        s = s .. " [captures input]"
    end
    if type(h._envProbe) == "function" then
        local ok, live = pcall(h._envProbe)
        if not (ok and live) then
            s = s .. " [dead env]"
        end
    end
    return s
end

function routes.state(job)
    local out = {}
    local inGame = DevServer._inGame()
    out[#out + 1] = "context: " .. (inGame and "in game" or "front end")
    out[#out + 1] = "serving: " .. tostring(shared.devServing)
    out[#out + 1] = "contexts: " .. table.concat(liveContexts(), ", ")
    if inGame then
        local ok, line = pcall(function()
            return "turn: " .. Game.GetGameTurn() .. ", active player: " .. Game.GetActivePlayer()
        end)
        out[#out + 1] = ok and line or ("turn: unavailable (" .. tostring(line) .. ")")
    end
    local count = HandlerStack.count()
    out[#out + 1] = "stack, top first:"
    for i = count, 1, -1 do
        out[#out + 1] = (i == count and "> " or "  ") .. handlerLabel(HandlerStack.at(i))
    end
    local top = HandlerStack.active()
    if top ~= nil then
        local ok, item = pcall(currentItemText, top)
        if not ok then
            out[#out + 1] = "item: [error] " .. tostring(item)
        elseif item ~= nil then
            out[#out + 1] = "item: " .. item
        end
    end
    out[#out + 1] = "speech muted: " .. (ds.isMuted() and "yes" or "no")
    out[#out + 1] = "speech cursor: " .. (ds.speechState())
    finish(job, 200, table.concat(out, "\n") .. "\n")
end

local function helpText(help)
    if type(help) ~= "table" then
        return ""
    end
    -- A help line is { keyLabel = TXT_KEY, description = TXT_KEY or fn }
    -- (HandlerStack header); a function names the key for the live mode.
    local desc = help.description
    if type(desc) == "function" then
        local ok, v = pcall(desc)
        if not ok then
            return ": [description error] " .. tostring(v)
        end
        desc = v
    end
    if type(desc) == "string" and Text ~= nil then
        desc = Text.key(desc)
    end
    if desc == nil then
        return ""
    end
    return ": " .. tostring(desc)
end

function routes.keys(job)
    local out = { "bindings, top first:" }
    for i = HandlerStack.count(), 1, -1 do
        local h = HandlerStack.at(i)
        out[#out + 1] = handlerLabel(h)
        for _, b in ipairs(h.bindings or {}) do
            if b.key ~= nil then
                out[#out + 1] = "  " .. DevServer.chordName(b.key, b.mods) .. helpText(b.help)
            end
        end
        if h.capturesAllInput then
            out[#out + 1] = "(input barrier: handlers below get only this handler's passthrough keys)"
            break
        end
    end
    finish(job, 200, table.concat(out, "\n") .. "\n")
end

local MOD_KEYS = { { MOD_SHIFT, VK_SHIFT }, { MOD_CTRL, VK_CONTROL }, { MOD_ALT, VK_MENU } }

local function hasMod(mods, bit)
    return mods % (bit * 2) >= bit
end

local function stepReady(job)
    return ds.now() >= job.nextAt and (shared.tickFrame or 0) >= job.nextFrame
end

local function stepDone(job)
    job.nextAt = ds.now() + STEP_MS
    job.nextFrame = (shared.tickFrame or 0) + 2
end

-- One chord through the real window: modifier downs then the key down, key
-- up, modifier ups, each a step apart. The proxy reports the held modifiers
-- to civvaccess_keys for the whole chord, since GetAsyncKeyState never sees
-- a posted key.
-- Where the key-down went, checked one step after posting it: whether the
-- game's message loop handed it to the window procedure (the proxy counts
-- injected key-downs there), and whether any of the mod's input handlers
-- saw it (every one marks a key-down with SpeechPipeline.keyPressed, which
-- bumps the shared key sequence and records the raw key). A key the window
-- got but no mod handler saw was taken by the engine first: a focused edit
-- box, an engine binding, or a Context with no mod hook.
local function deliveryNote(job, c, downs)
    local window
    local seen = ds.injectSeen()
    if seen == nil or job.seenBefore == nil then
        window = "window delivery unknown"
    elseif seen - job.seenBefore >= downs then
        window = "window received it"
    else
        window = "window did not receive it"
    end
    local k = shared.speechKey
    local mod = "no mod input handler saw it"
    if k ~= nil and k.seq > job.keySeqBefore and k.wp == c.vk then
        mod = "mod input saw it"
    end
    return window .. ", " .. mod
end

local function windowStep(job)
    if not stepReady(job) then
        return
    end
    local c = job.queue[job.index]
    if c == nil then
        finishAfterSettle(job, 200, table.concat(job.lines, "\n") .. "\n")
        return
    end
    local ok = true
    if job.phase == 0 then
        job.seenBefore = ds.injectSeen()
        job.keySeqBefore = shared.speechKey ~= nil and shared.speechKey.seq or 0
        job.downs = 1
        ds.setMods(c.mods)
        local held = 0
        for _, m in ipairs(MOD_KEYS) do
            if hasMod(c.mods, m[1]) then
                held = held + m[1]
                job.downs = job.downs + 1
                ok = ds.postKey(m[2], true, held) and ok
            end
        end
        ok = ds.postKey(c.vk, true, c.mods) and ok
    elseif job.phase == 1 then
        job.delivery = deliveryNote(job, c, job.downs)
        ok = ds.postKey(c.vk, false, c.mods)
    elseif job.phase == 2 then
        for i = #MOD_KEYS, 1, -1 do
            local m = MOD_KEYS[i]
            if hasMod(c.mods, m[1]) then
                ok = ds.postKey(m[2], false, c.mods) and ok
            end
        end
    else
        ds.setMods(0)
        job.lines[#job.lines + 1] = c.label .. ": posted (" .. job.delivery .. ")"
        job.index = job.index + 1
        job.phase = -1
    end
    if not ok then
        ds.setMods(0)
        finish(job, 500, "[no window] the game window was not found, so keys cannot be posted; try via=router\n")
        return
    end
    job.phase = job.phase + 1
    stepDone(job)
end

-- One chord straight into InputRouter.dispatch, the mod's own binding walk.
-- The engine never sees it, so a key the mod passes through goes nowhere.
local function routerStep(job)
    if not stepReady(job) then
        return
    end
    local c = job.queue[job.index]
    if c == nil then
        finishAfterSettle(job, 200, table.concat(job.lines, "\n") .. "\n")
        return
    end
    local msg = hasMod(c.mods, MOD_ALT) and WM_SYSKEYDOWN or WM_KEYDOWN
    ds.setMods(c.mods)
    local ok, consumed = pcall(InputRouter.dispatch, c.vk, c.mods, msg, nil)
    ds.setMods(0)
    if not ok then
        job.lines[#job.lines + 1] = c.label .. ": [error] " .. tostring(consumed)
    elseif consumed then
        job.lines[#job.lines + 1] = c.label .. ": consumed by the mod"
    else
        job.lines[#job.lines + 1] = c.label .. ": not consumed (the engine would get it; via=router drops it)"
    end
    job.index = job.index + 1
    stepDone(job)
end

function routes.input(job)
    local spec = job.body ~= "" and job.body or job.params.keys
    if spec == nil or spec:match("^%s*$") then
        finish(
            job,
            400,
            "[empty] POST chords as the body (or ?keys=), e.g. Ctrl+Shift+S Down*3 Enter; "
                .. "add ?via=router to call InputRouter.dispatch directly\n"
        )
        return
    end
    local queue, bad = DevServer.parseChords(spec)
    if queue == nil then
        finish(job, 400, "[unknown key] " .. tostring(bad) .. "\n")
        return
    end
    local via = job.params.via or "window"
    if via ~= "window" and via ~= "router" then
        finish(job, 400, "[via] expected window or router, got " .. via .. "\n")
        return
    end
    job.queue = queue
    job.index = 1
    job.phase = 0
    job.lines = {}
    job.nextAt = 0
    job.nextFrame = 0
    job.step = via == "router" and routerStep or windowStep
    shared.devJob = job
    job.step(job)
end

function routes.type(job)
    local text = job.body ~= "" and job.body or job.params.text
    if text == nil or text == "" then
        finish(job, 400, "[empty] POST the text as the body (or ?text=)\n")
        return
    end
    if not ds.postText(text) then
        finish(job, 500, "[no window] the game window was not found\n")
        return
    end
    finishAfterSettle(job, 200, "typed: " .. #text .. " bytes\n")
end

-- Answers first, then exits on the next tick so the reply leaves the socket.
function routes.quit(job)
    finish(job, 200, "quitting\n")
    shared.devJob = {
        id = job.id,
        route = "quit",
        answered = true,
        step = function()
            shared.devJob = nil
            UI.ExitGame()
        end,
    }
end

-- === Serving ===

local function serve()
    local job = shared.devJob
    if job ~= nil then
        -- The server gives up on a job that overran or stalled (Lua stopped
        -- polling across a load). Drop it rather than finish it late: a
        -- stale /input would otherwise post keys into whatever came next.
        if not job.answered and not ds.isPending(job.id) then
            shared.devJob = nil
            ds.setMods(0)
            if Log ~= nil then
                Log.warn("DevServer: dropped /" .. tostring(job.route) .. ", which the server abandoned")
            end
            return
        end
        -- A job's step closures live in the env that started it. If that
        -- env was unloaded (exit to the main menu, load-from-game), its
        -- globals are gone; answer that plainly and drop the job, whether
        -- the wipe is seen before the step or surfaces as the step's error.
        local ok, err = true, nil
        if job.envAlive == nil or alive({ probe = job.envAlive }) then
            ok, err = pcall(job.step, job)
        end
        if job.envAlive ~= nil and not alive({ probe = job.envAlive }) then
            ds.setMods(0)
            finish(
                job,
                503,
                "[dead env] the "
                    .. tostring(job.envName)
                    .. " Context running /"
                    .. tostring(job.route)
                    .. " was unloaded mid-request (exit to menu or a load); the request was dropped.\n"
            )
            return
        end
        if not ok then
            finish(job, 500, "[lua error] " .. tostring(err) .. "\n")
        end
        return
    end
    local id, route, query, body = ds.poll()
    if id == nil then
        return
    end
    local speechCursor = ds.speechState()
    job = {
        id = id,
        route = route,
        params = DevServer.parseQuery(query),
        body = body or "",
        started = ds.now(),
        cursor = speechCursor,
        envAlive = _ownProbe,
        envName = _contextName,
    }
    local handler = routes[route]
    if handler == nil then
        finish(job, 404, "[404] /" .. tostring(route) .. "\n")
        return
    end
    local ok, err = pcall(handler, job)
    if not ok then
        finish(job, 500, "[lua error] " .. tostring(err) .. "\n")
    end
end
DevServer._serve = serve

-- TickPump subscriber. Upvalues only (see the header).
-- WorldView wins whenever it is live: front-end menu Contexts stay alive
-- through a game and can re-register later, but the in-game boot seat is the
-- env with every in-game module. Otherwise the newest live server.
local function router()
    local best
    for name, entry in pairs(shared.devContexts) do
        if alive(entry) then
            if
                entry.serve ~= nil
                and (best == nil or name == "WorldView" or (best.name ~= "WorldView" and entry.seq > best.seq))
            then
                best = entry
            end
        else
            shared.devContexts[name] = nil
        end
    end
    if best ~= nil then
        shared.devServing = best.name
        best.serve()
    end
end
DevServer._router = router

-- Register this env under name. probe must be a closure created in this env
-- that returns true while the env is alive. canServe: the env has the mod's
-- input stack and TickPump, so it can run requests.
function DevServer.register(name, probe, canServe)
    _contextName = name
    _ownProbe = probe
    shared.devSeq = (shared.devSeq or 0) + 1
    shared.devContexts[name] = {
        name = name,
        probe = probe,
        seq = shared.devSeq,
        serve = canServe and serve or nil,
    }
    if canServe then
        TickPump.subscribe("DevServer", router)
    end
end

if ContextPtr ~= nil then
    -- Some Contexts (a front-end root) have an empty ID.
    local id = ContextPtr:GetID()
    if id == nil or id == "" then
        id = "unnamed"
    end
    -- Mod globals and the stdlib, not ContextPtr alone: an env being
    -- unloaded has been seen to lose `table` while ContextPtr still resolved.
    DevServer.register(id, function()
        return DevServer ~= nil and table ~= nil and ContextPtr ~= nil
    end, TickPump ~= nil and HandlerStack ~= nil and InputRouter ~= nil)
end
