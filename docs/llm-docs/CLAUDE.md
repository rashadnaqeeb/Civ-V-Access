# llm-docs

Reference material extracted from the local Civ V install (game Lua, XML, SDK) and from community sources, intended to be loaded on demand by future sessions. Most of it is derived (extracted, regenerate rather than edit when the underlying game files change); a few files are hand-authored canonical reference (the fork-bindings list, the Vox Populi support reference) and are maintained by hand against the code they describe.

## What's here

### Lua API surface — `lua-api/`
Per-class markdown of every method called on each engine class, extracted by scanning the entire shipped game Lua and binning calls by receiver name (`pPlayer:` to Player, `pUnit:` to Unit, etc.). At last extraction: 23 classes, ~1,900 distinct methods, ~54k classified call sites (per-class totals in `lua-api/README.md`). Signatures are real argument expressions from real call sites — argument names reflect what the game's own authors wrote.

Start at `lua-api/README.md` for the class index. Open the specific class file when you need a method (e.g. `lua-api/Player.md`). Each entry shows the method, its argument shape(s) (up to 5 distinct shapes shown), call site count, and one example `file:line` you can read for usage context.

Two classes are populated by method-name fingerprinting rather than receiver-name binning, since their call sites use too many different receiver names to enumerate:
- `Controls` — Control userdata methods (`SetHide`, `SetText`, `RegisterCallback`, etc.). The method set was learned from every `Controls.<X>:<Method>` call; calls on other receivers (`button`, `iconControl`, `instance.SubFoo`) using the same method names were folded into Controls.
- `InstanceManager` — the small fixed set (`new`, `GetInstance`, `ResetInstances`, `ReleaseInstance`) defined in `Assets/UI/InstanceManager.lua`. That file is short (~150 lines); read it directly for the constructor's contract.

`lua-api/_unbinned.md` is the top-100 leftover `:Method(` calls — mostly mod-side map generators (`MultilayeredFractal`, `AssignStartingPlots`, `start_plot_database`) and a long tail of typed handles whose receiver names weren't in the binning map. Useful for spotting genuine misses; the map-generator stuff is not engine API.

`lua-api/_extract.py` is the extractor itself. Re-run it (`py _extract.py` from `llm-docs/lua-api/`) when the shipped game Lua changes or when you extend the receiver map.

`lua-api/_civvaccess_fork.md` lists the Lua bindings and `GameEvents.CivVAccess*` hooks our engine fork adds (Unit, Plot, Game bindings plus the CivVAccess* GameEvents). The extractor scans shipped game Lua and our fork's bindings have no game-side callers, so they never show up in the per-class files. Hand-authored; canonical source is the `CIVVACCESS:` markers in `src/engine/`. Grep that marker if you suspect the doc has drifted from the engine.

### Events catalogs — `events-catalog.md` and `luaevents-catalog.md`
- `events-catalog.md` — 227 `Events.X` (engine-originated) at last extraction. Each entry tagged with **direction** (observable / fire-only / mixed) so you can triage at a glance: 147 observable, 54 fire-only, 26 mixed. Includes the 69-way `SerialEventGameMessagePopup` `ButtonPopupTypes` enumeration up front. Also lists inferred argument shape, example registration site, example fire site, and counts.
- `luaevents-catalog.md` — 25 `LuaEvents.X` (pure Lua pub/sub between scripts). Verified complete by independent grep — Civ V's UI relies on `Events.X` and direct globals far more than on Lua-to-Lua pub/sub, so the small count is real.

These are the primary discovery surface for "what can I observe without modifying game files." Filter to **observable** in events-catalog when looking for things to subscribe to.

### Screen inventory — `screen-inventory.md`
Map of every UI screen in `Assets/UI/` (base + G&K + BNW DLC dirs). 168 unique XML stems across all editions; the inventory has 162 screen entries plus 11 support/include entries (the gap is alt-layout XMLs like `*_small` and `CityStateGreetingPopupOpenCenter` that share Lua with their parent screen and are noted inline). Grouped by area: FrontEnd, InGame HUD, City screen, Diplomacy, Tech tree, Civilopedia, Popups, Options, Debug. For each screen: file path, one-line purpose, override status across editions, top-level interactive controls.

Use this when you need to find "where does X live" — it points you at the right `.lua`/`.xml` pair to read. Screen identity for `ContextPtr` lookup is the filename stem; XML root `ID=` attributes are unreliable and were stripped from the inventory.

### UI text key index — `txt-keys/ui-text-keys.md`
Extracted index of UI-label `TXT_KEY_*` entries from every shipped `en_US` text XML (base + Expansion + Expansion2 + DLC). ~5,000 keys filtered to UI chrome (buttons, menus, popups, tooltips, panel labels, advisor copy) — content-data labels (unit/building/civ/ability names) are intentionally excluded; read those from `GameInfo` directly. Each entry shows the key, the English text, and the source XML(s).

Use this before adding any mod-authored string. The project rule is "search the game's text XML before authoring," and this index is the searchable form of that — Ctrl-F a likely label ("Close", "Cancel", "End Turn") and grab the existing key. The text-key namespace is global, so any key here can be looked up via `Locale.ConvertTextKey` from any mod context.

`txt-keys/_extract.py` is the extractor. Re-run (`py _extract.py` from `llm-docs/txt-keys/`) when DLC changes or the include/exclude heuristics need tuning.

### Community Patch / Vox Populi support — `cp-vp-support.md`
Hand-authored, canonical reference for the whole Community-Patch-DLL support layer (Community-Patch-only and Vox Populi): the support model and the four mutually exclusive install states, the EngineData seam and capability probes (including the CP-present-vs-balance-on conflation pattern), the CP/VP engine facts that constrain work (the approval/happiness model, times-100 reads, path-node differences, nullable DB columns), the patterns to carry forward, the vendoring tool (per-engine trees plus the `alias` mechanism) and modpack bake, and the re-sync runbook. Read it before touching CP/VP code, the seam, the vendoring tool, or the deploy/modpack scripts. It holds only durable facts; the current version pin lives in `versions.json` as `supported_vp`, not in the doc.

### LekMod support — `lekmod-support.md`
Hand-authored, canonical reference for the LekMod support layer. LekMod reuses the VP architecture (read `cp-vp-support.md` first) but differs in two durable ways: an NQMod-lineage DLL fork that builds on the VC9 / SDK 7.0 toolchain (not the CP/VP clang build) and carries none of the balance machinery, and a single install state with no modpack bake (LekMod ships a prebaked DLC the engine loads directly). Covers the detection probe (`Game.GetProposalStatus` signature, no `Game.IsCustomModOption`), the LekMod engine facts (unchanged surplus happiness, additive bindings, CvAStar pathfinder re-conflicts), the additive surfaces (voting system, combat modifiers, golden-age points, the GameplayAlertMessage channel, MP options), the LekMod-specific patterns (the checkbox `RegisterCallback` capture, the `onInGameBoot` file-local idempotency rule, the clean text audit, the MP-options table re-derivation, the Tab-chat diagnostic), and the `resync-lekmod.ps1` runbook. The pin is `supported_lekmod` in `versions.json`, not in the doc.

### LekMod accessibility gaps — `lekmod-todo.md`
Hand-authored working list of LekMod surfaces that carry no accessibility coverage, so net-new content a re-pin surfaces isn't lost. Entries name the surface, where its code lives, what a player gets today, and what coverage would mean; a closed gap gets its entry deleted, not annotated. Read it when picking up LekMod feature work, and add to it when a re-pin turns up content the layer doesn't read.

### Multiplayer freeze / thread deadlock — `mp-deadlock.md`
Hand-authored. The game-core-thread vs UI-thread lock-order inversion behind the intermittent multiplayer hangs, diagnosed from paired process dumps: what the two locks are, why a Lua callout made from inside `doTurn` deadlocks against UI Lua sitting in an engine binding, the dump evidence that closes the cycle, and which of the mod's surfaces widened a rare base-game race into a common one. Read it before adding a hook that calls Lua from inside the engine, or per-frame Lua that reads engine state. Also records which hooks are deliberately left synchronous and why, the residual risk, and how to reproduce the dump analysis (recovering x86 contexts from a WOW64 dump).

### MCP bridge agent guide — `mcp-agent-guide.md`
Hand-authored guide for the AI agent consuming the MCP bridge (`tools/mcp/`): tool catalog and call order, the anchor convention, the fog-honesty rules the narration must preserve, and phrasing rules for the blind listener. The condensed copy is served through the MCP `initialize` handshake (`INSTRUCTIONS` in `tools/mcp/civ5_access_mcp.py`); keep the two in sync.

### Dev server — `dev-server.md`
Hand-authored reference for the debug-only HTTP dev server in the proxy (`127.0.0.1:8774`, off unless a marker file or env var enables it): why it is a separate listener beside the MCP mailbox, the threading and job handoff, speech capture at the Tolk boundary, key injection through the game window, the automatic mute, every route and its reply format, eval contexts across load-from-game, the multiplayer caution, the `tools/devserver/` scripts, what it cannot do, and what is still unverified in the live game. Read it before driving the game from an agent or changing the dev server.

### External resources — `external-resources.md`
URLs for community references that supplement the local files: Civfanatics modiki, Whoward's BNW Lua reference (parsed from DLL C++, more authoritative than the SDK HTML stub), Vox Populi / EUI / IGE source repos.

## What's NOT here, and why

- **Game mechanics reference** (combat formulas, yield math, tech tree, policy effects). Not built — Claude's training data covers Civ V mechanics adequately, and the accessibility mod doesn't compute strategy. When mechanics matter, read the relevant `Assets/Gameplay/XML/` data file directly.
- **Hotkey reference.** Lives at `docs/hotkey-reference.md` — already comprehensive.
- **Game source.** Don't copy or summarize. Read it in place under the install's `Assets\` folder when you need it; `py tools/civ5_paths.py` prints where the install is on this machine.
- **SDK Lua API HTML.** It's an unfinished stub (method names only, no signatures). The grep-based `lua-api/` here supersedes it.

## When to regenerate

The grep-based extraction depends on the shipped game files. Regenerate when:
- A Civ V patch changes shipped Lua (rare — game has been stable for years).
- We add or remove DLC and want extraction scoped to the active set.
- The unbinned report reveals receiver classes worth promoting (edit the receiver map in `lua-api/_extract.py` and rerun).

The events / screen / external docs are not auto-regenerated; edit by hand if specific entries drift.
