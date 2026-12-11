# Dev server

Hand-authored. A debug-only HTTP endpoint inside the proxy that lets an agent
drive and inspect the running game: evaluate Lua in a Context's live env, send
keys through the real input path, read back what was spoken and what the mod
logged, wait for a condition, quit. It follows the dev servers of the sibling
mods (wotr-access, VisionNotIncluded, stormwatcher, gdaccess): loopback only,
plain-text replies, numbered speech and log rings read with a cursor, and an
automatic mute while an agent drives.

Code: the dev server section of `src/proxy/proxy.c` (listener, rings, mute,
key posting, the `devserver` Lua table) and
`src/dlc/UI/Shared/CivVAccess_DevServer.lua` (the routes that need the game).
Scripts: `tools/devserver/`. Offline tests: `tests/dev_server_test.lua`.

## Design

**HTTP in the proxy, alongside the MCP mailbox, not instead of it.** The MCP
bridge's file mailbox (`rpc` in `proxy.c`, `CivVAccess_Rpc.lua`) is the
player-facing channel: always on, whitelisted, read-only by design, one slot
with a 250 ms pickup, on a Documents path that may be cloud-synced. A dev loop
needs arbitrary Lua, key injection and fast round trips from curl or a
script, and none of that may ever be reachable in a player's game. So the dev
server is a separate listener that exists only when enabled. The two share
only the threading pattern: a worker thread owns all blocking I/O, the game
thread pops a slot under a lock. The mailbox and the MCP bridge are unchanged.

**Threads.** A listener thread on `127.0.0.1` hands each connection to its own
thread (at most 16 at once). Routes that need nothing from Lua (health,
speech, log, lualog, mute, forced quit) are answered there, so they work even
while a Lua job is outstanding or Lua is stuck or not pumping. Every other
route becomes the single pending job; a second Lua route while one is in
flight gets 409 at once. A TickPump subscriber pops the job with
`devserver.poll()` on the game thread, runs it (possibly over several frames),
and returns plain text through `devserver.respond()`. A job nobody picks up in
5 s is withdrawn (503 `[no lua]`). A job Lua took but stopped advancing because
Lua stopped polling for 5 s (a load began, a screen without a TickPump took
over) is abandoned (503 `[stalled]`); one that overruns its route's timeout is
abandoned (504). Lua checks `devserver.isPending` before stepping a job and
drops an abandoned one when it resumes, so a stale `/input` never posts keys
into whatever screen came next. AI turn processing after an end-turn key also
stops Lua polling for more than 5 s, so an `/input` carrying Ctrl+Space or
Ctrl+Shift+Space usually returns `[stalled]` even though the key worked: read
the result with a separate `/speech` call.

**Speech capture at the Tolk boundary.** `tolk.output` / `tolk.speak` in the
proxy record every line into the speech ring before speaking it. The log is
exactly what reached the screen reader, after TextFilter, the speech rule and
dedupe, with the rule's interrupt-or-queue decision, whichever module spoke.
Lines the hotseat hard mute (Ctrl+Shift+F12) drops never reach Tolk, so they
are not logged.

**Keys through the real input path.** `/input` posts `WM_KEYDOWN` /
`WM_KEYUP` (`WM_SYSKEY*` for Alt chords and F10) to the game window, marked
with lParam bit 28 so the proxy knows them from physical keys. The engine
reads them from its message queue like a real press, so they reach WorldView's
and InGame's input handlers, `InputRouter.dispatch`, the speech rule's
`keyPressed`, and the engine's own bindings when the mod passes a key through.
`GetAsyncKeyState` never sees a posted key, so while a chord is held the proxy
ORs its modifiers into `civvaccess_keys.isShiftDown` / `isCtrlDown` /
`isAltDown`, which is where `InputRouter.currentModifierMask` reads them. Edges
are spaced at least 40 ms and two TickPump frames apart: modifier downs and
key down, key up, modifier ups, release of the modifier mask. As each edge is
posted the proxy also sets the game thread's key state (`SetKeyboardState`),
as a physical press would, so `GetKeyState` reads and the `WM_CHAR` that
`TranslateMessage` builds (Shift for capitals) match a real press.

The extended-key bit (lParam bit 24) matters for anything that posts keys,
including a raw `PostMessage` from outside the dev server: the arrows, Home,
End, PageUp, PageDown, Insert and Delete must carry it, or `InputRouter`
reads them as their numpad twins (NumLock-off numpad keys arrive with the same
virtual keys but without the bit) and menus act on the wrong key. `/input`
sets it for those keys.

## Enabling

The server is off unless one of these is present at launch:

- `CivVAccess_DevServer.enable` in the game install, next to
  `lua51_Win32.dll`. Optional lines: `port=NNNN`, `mute=1`. This is the usual
  switch: a game started through Steam does not inherit environment variables.
- `CIVVACCESS_DEVSERVER=1` (or a port number) in the game's environment.
  `CIVVACCESS_DEV_MUTE=1` starts it muted.

Without either: no thread, no socket, and no `devserver` table in any Lua env
(`CivVAccess_DevServer.lua` returns at its first line, the Log wrapper skips
its ring call). The marker never ships in a package and `deploy.ps1` neither
writes nor removes it. The proxy and the DLC's UI Lua are not part of the
multiplayer hash, and a sighted partner's install has neither, so enabling it
changes nothing another player can see. What an agent then does with `/eval`
is another matter: Lua that changes game state in a networked game will
desync it.

Default port 8774 (the sibling mods use 8770 to 8773 and 8791). Loopback only,
no authentication. `run-game.ps1` writes the marker for one launch and removes
it once the game is up, as the sibling mods' launchers do, so the owner's own
next launch never starts a dev server. Do not leave a marker written by hand
with `enable.ps1` in place.

## Mute

Any request other than `/health`, `/speech`, `/log`, `/lualog` and `/mute`
mutes the mod's speech, braille and audio cues. The rings still record
everything. The player's next physical key press or mouse click on the game
window lifts the mute before the engine handles that press, so its own speech
is heard. Injected keys never lift it. `/mute?on=0` lifts it explicitly;
`mute=1` in the marker (or `run-game.ps1` without `-Speak`) starts the game
muted. `/health` and `/state` report it.

## Routes

All replies are `text/plain; charset=utf-8`. Errors start with a bracketed
tag (`[compile]`, `[error]`, `[busy]`, `[no lua]`, `[stalled]`, `[dead env]`, `[timeout]`,
`[unknown key]`) and use real status codes: 400 bad request, 404 unknown
route, 409 another Lua route still running, 500 Lua error, 503 no Lua pickup
or Lua stalled mid-request, 504 overran. Query values are percent-decoded; `+` stays a
literal plus (key chords use it), so encode spaces as `%20`. Bodies go in a
POST.

Ring routes print `cursor: N` and then `i: text` lines. Pass the cursor back as
`since` to read only newer lines.

- `GET /health`: `ok` and `pid`, `port`, `proxy` (the DLL path, so you know
  which install answered), uptime, Lua poll count and how long ago Lua last
  polled, whether the game window was found and is focused, keep-focus mode,
  `speech muted`, `speech cursor`, `log cursor`.
- `GET /speech?since=N&wait=MS&grep=TEXT&detail=1`: spoken lines. `wait`
  blocks up to MS for a line newer than `since`. `detail` prints
  `i +ms interrupt|queue: text` (ms since the server started).
- `GET /log?since=N&wait=MS&grep=TEXT`: the mod's log (every `Log.*` call,
  formatted `[LEVEL] message`). Independent of `LoggingEnabled`.
- `GET /lualog?lines=100&grep=TEXT`: the tail of the engine's `Lua.log`, which
  also has the runtime errors the engine catches around Context callbacks.
  Needs `LoggingEnabled = 1` in `config.ini`.
- `POST /eval?context=NAME&depth=2&settle=100`: body is Lua. Tried first as
  `return <body>` so an expression needs no `return`. Replies
  `context: NAME`, then one `=> value` line per return value (tables printed
  `depth` levels deep, keys sorted, cycles marked) or `[error] msg`, then a
  `spoken:` block with every line spoken since the request, gathered once
  speech has been quiet for `settle` ms (capped at 5 s). Also `?code=`.
- `POST /wait?timeout=10000&interval=100&context=NAME&speech=TEXT`: body is a
  Lua expression; re-evaluated every `interval` ms until truthy or `timeout`.
  With `speech=TEXT` (alone or with an expression) it also waits for a spoken
  line, after the request arrived, containing TEXT. Replies `satisfied: yes|no`,
  `checks`, `elapsed ms`, `context`, `value`, and the `spoken:` block. Always
  200; the client exits 1 on `satisfied: no`.
- `GET /state`: `context: front end|in game`, `serving` (the Context running
  requests: WorldView whenever it is live, otherwise the newest live menu),
  `contexts` (live registered Contexts; one with an empty ID shows as
  `unnamed`), turn and active player in
  a game, the HandlerStack top first (`> ` marks the top; `[captures input]`,
  `[dead env]`), the current menu item's announcement with its level and
  index when the top handler is a BaseMenu, `speech muted`, `speech cursor`.
- `GET /keys`: every key binding on the stack, top first, as
  `Chord: help description`, stopping at the first input barrier.
- `POST /input?via=window|router&settle=250`: body is chords separated by
  spaces, such as `Ctrl+Shift+S Down*3 Enter`. Replies one line per chord and
  the `spoken:` block. Each chord line says where its key-down went:
  `window received it` / `did not receive it` (the proxy counts injected
  key-downs reaching the window procedure; `unknown` before the window is
  subclassed) and `mod input saw it` / `no mod input handler saw it` (every
  mod input hook marks a key-down with `SpeechPipeline.keyPressed`). A key the
  window received but no mod handler saw was taken first by the engine: a
  focused edit box, an engine binding, or a Context with no mod hook. `via=router` skips the window and calls
  `InputRouter.dispatch` directly: the mod's own binding walk only, reported as
  consumed or not, never reaching the engine. Use it when window posting is
  not working or to test a binding in isolation.
- `POST /type`: body is text, posted as `WM_CHAR`s for the engine's edit boxes
  (save names, chat, city rename). No key-downs, so the mod's bindings and
  type-ahead search never see it; drive those with `/input` letters instead.
- `POST /quit`: replies `quitting`, then calls `UI.ExitGame()` on the next
  frame. `?force=1` terminates the process from the server thread, for a hung
  game.

### Key names

Names are virtual keys, not characters: on an AZERTY keyboard `A` is the key
Windows reports as VK_A, and the mod's KeyLayout remap applies to it as to a
physical press. Case-insensitive. Letters, digits, `F1` to `F24`,
`Numpad0` to `Numpad9`, `Enter`, `Escape` (`Esc`), `Space`, `Tab`,
`Backspace`, `Up` / `Down` / `Left` / `Right`, `Home`, `End`, `PageUp`
(`PgUp`), `PageDown` (`PgDn`), `Insert`, `Delete`, `Multiply`, `Add`,
`Subtract`, `Decimal`, `Divide`, and the punctuation keys by character
(`;` `=` `,` `-` `.` `/` `` ` `` `[` `\` `]` `'`) or name (`Semicolon`,
`Plus`, `Comma`, `Minus`, `Period`, `Slash`, `Grave`, `LeftBracket`,
`Backslash`, `RightBracket`, `Quote`). Also any `VK_` name from that set and
`0x` hex codes. Modifiers: `Shift`, `Ctrl`, `Alt`. `*N` repeats a chord.
Ctrl+Alt chords collapse to Alt in InputRouter (the AltGr rule), as they do
for a physical press.

## Contexts and envs

`/eval` and `/wait` run in one Context's env:

- empty: WorldView in a game (the boot seat, with every in-game module), else
  the env of the handler on top of the stack.
- `top`: the env of the top handler's own functions, through
  `devserver.envOf`. This reaches any popup or screen Context with a mod
  handler, registered or not.
- a Context ID from `/state`'s `contexts`: every front-end menu that includes
  `CivVAccess_FrontendCommon` registers, plus WorldView and InGame in a game.

Load-from-game wipes every in-game env (CLAUDE.md, Architecture Gotchas).
Registered Contexts carry an env probe; a wiped one is dropped and the Context
that replaces it registers under the same name, so `context=WorldView` always
means the live one. A request that was mid-flight in a wiped env (exit to the
main menu, a load) answers 503 `[dead env]` and is dropped. The probe checks
a mod global and the stdlib, not just `ContextPtr`, which has been seen to
survive an unloading env that had already lost `table`.
Globals you set with `/eval` live in that env and die with it.

The proxy compiles eval chunks itself (`devserver.load`, through the original
`luaL_loadbuffer`) and binds them to the env, so nothing depends on the
sandbox exposing `loadstring`, `setfenv` or `getfenv`.

## Multiplayer caution

`/wait` re-evaluates its expression every `interval` ms. An expression that
reads engine state is the UI-side half of the lock-order deadlock in
`mp-deadlock.md`, which is why checks are throttled rather than per frame.
In a networked game keep waits short and prefer `speech=` waits, which touch no
engine binding.

## Scripts

- `tools/devserver/enable.ps1 [-Disable] [-Mute] [-Port N]`: writes or removes
  the marker in the game install (found through Steam; `-GameDir` or
  `CIV5_DIR` override). Applies at the next launch.
- `tools/devserver/run-game.ps1 [-Wait menu|ingame] [-Speak]
  [-TimeoutSeconds 240]`: writes the marker (muted unless `-Speak`),
  launches the game through Steam (`steam://rungameid/8930`) unless one is
  already running, waits until a mod menu answers in the front end, then
  removes the marker (also on failure or interruption; the running game keeps
  its server), and with `-Wait ingame` waits on until a game has loaded. Steam's DRM relaunches a
  directly started exe as whichever executable the Steam launch choice names,
  so DX9 / DX11 / Tablet is chosen in Steam, not here. It does not build or
  deploy. Starting the game
  starts Steam, which on the owner's VM signs Steam out elsewhere: launch only
  when the owner asks.
- `tools/devserver/civdev.py`: stdlib client, `py tools/devserver/civdev.py
  <command>`. `health`, `state`, `keys`, `eval CODE | -f FILE [--context]`,
  `input CHORD... [--via router]`, `type TEXT`, `wait [EXPR] [--speech TEXT]
  [--timeout MS]`, `speech [--since N] [--wait MS] [--detail]`,
  `log [--since N] [--grep]`, `lualog`, `mute [on|off]`,
  `gamewait health|menu|ingame [--timeout S]`, `quit [--force]`. `gamewait`
  treats `ingame` as reached once Baseline is on the stack (LoadScreenClose
  ran) and counts the game as gone only after a Civ process has appeared and
  then been missing for 30 s, so a slow Steam start is not a crash. `quit`
  asks politely, waits, then forces. Output is UTF-8. Exit codes: 0 ok, 1 error
  status or wait not satisfied, 2 server unreachable or game gone. Port:
  `--port`, `CIVVACCESS_DEV_PORT`, default 8774.

A typical loop: `./deploy.ps1`, `tools/devserver/run-game.ps1 -Wait menu`,
`civdev.py input Enter`, `civdev.py state`, `civdev.py speech --since N`,
`civdev.py quit`.

## What it cannot do

- **No hot reload.** The engine loads UI Lua when a Context is created, from
  the VFS it indexed at boot. Changed Lua needs `./deploy.ps1` and a relaunch.
  `/eval` can redefine a function in a live env for a quick experiment.
- **No screenshots.** The proxy has no D3D hook, and GDI capture of the
  game's swap chain is unreliable (often black). The mod's interface is
  speech, which `/speech` covers. If a picture is ever needed, a client-side
  `PrintWindow` capture as gdaccess does is the route.
- **No mouse input.** Nothing in the mod is mouse-driven; any physical click
  is treated as the player taking over.
- **No game-loading route.** Drive the menus with `/input`, or call the game's
  own Lua (`UI.LoadGame`-style functions) through `/eval` at your own risk.
- **Nothing during map generation or while no TickPump runs.** Lua routes
  answer only while some Context pumps TickPump (a mod menu, the map, the
  load screen). The C-side routes still answer; `/health` shows when Lua last
  polled.

## Status: what has been verified

Verified offline: the proxy builds; the whole server ran against the bundled
`lua5.1.exe` with the proxy loaded as its Lua DLL and the real
`CivVAccess_DevServer.lua`, `Log`, `HandlerStack` and `TickPump` modules
(health, speech and log rings with cursors and waits, Lua.log tail, mute, eval
with values / errors / compile errors / contexts / the spoken block, wait on
an expression, on speech and to timeout, state, keys, input via router, the
503 when no Lua polls, graceful and forced quit, and `civdev.py` against all
of it). `tests/dev_server_test.lua` covers chord parsing, query decoding,
value printing, every route's reply shape, the modifier hold and edge pacing
of window input, wait throttling, dead-Context pruning and quit ordering.

Not yet checked in the real game:

- that posted key messages reach the Context input handlers and engine
  bindings like physical ones, in windowed and fullscreen, focused and in the
  background (with keep-focus mode on and off);
- that the injected modifier mask is still set when the engine handles a
  posted chord at real frame rates (the 40 ms / two-frame spacing);
- that a physical key press or click lifts the mute, and injected keys do
  not;
- that the window subclass sees `WM_CHAR` and `/type` lands in an edit box;
- that front-end menus and the load screen pump TickPump often enough to
  serve, and which screens leave Lua unpolled;
- `UI.ExitGame()` from the front end and from a game;
- eval context resolution across a real load-from-game;
- `run-game.ps1` launching through Steam's DRM wrapper, and the marker being
  found in a real install;
- audio cue mute and restore through the focus gate.
