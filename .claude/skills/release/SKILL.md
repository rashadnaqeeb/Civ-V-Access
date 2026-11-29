---
name: release
description: Cut a new GitHub Release of Civ V Access. Use when the user says "/release X.Y.Z" or asks to ship/publish a new version. Bumps versions.json (mod plus per-component), updates CHANGELOG.md, rebuilds any changed components, packages the release zips and the Loadstone release manifest (loadstone-release.json), smoke-tests the local install, commits, tags, pushes, creates the GitHub Release with all assets attached, and verifies the published assets by name and hash.
---

# Cut a Civ V Access release

## Goal

Take the maintainer's chosen mod version `X.Y.Z` and produce a published GitHub Release at tag `vX.Y.Z` with the fourteen assets Loadstone and installers from before Loadstone expect: twelve component zips, `SHA256SUMS`, and `loadstone-release.json`. The twelve zips are the five vanilla components (`core-blind`, `core-sighted`, `engine`, `runtime`, `cinematics`) plus the seven mod-state components (`vp-overlay`, `cp-overlay`, `lekmod-overlay`, `vp-modpack`, `cp-modpack`, `vp-runtime`, `lekmod-dlc`). Dropping any mod-state zip strands every VP / CP / LekMod player - no installer can fetch a component the release doesn't carry. `docs/llm-docs/installer-states.md` is the authoritative component catalog.

`loadstone-release.json` is what makes the release installable at all: Loadstone fetches `releases/latest/download/loadstone-release.json`, so a release without it leaves every Loadstone player unable to install or update. Check the release by asset names, never by count alone: v2.4.0 was published with fourteen assets and no `loadstone-release.json` (the old installer's `CivVAccessInstaller.exe` filled the fourteenth slot), and a count check passed it. `./verify-release.sh vX.Y.Z` does the name, hash and validation checks; the release is not done until it passes.

This skill is the executable form of `RELEASING.md`. It does the per-step work end-to-end. The diff vs. the prev tag is enough to decide bump levels and draft the changelog body, so the only human gate is the final push (a remote action). Everything else runs.

## Inputs

`$ARGUMENTS` is the new mod version, e.g. `1.0.1` or `1.1.0`. If absent or not semver-shaped, ask the user for it and stop. Do not invent a version.

## Read first

- `RELEASING.md` at repo root - the canonical step list. This skill mirrors it; if it disagrees with this file, RELEASING.md wins, update this skill afterwards.
- `CLAUDE.md` (auto-loaded). Note especially: PowerShell is allowed (just run it); deploy is part of the task; commits in this repo do NOT carry the Claude Co-Authored-By trailer.
- The most recent tag's release notes via `gh release view <tag>` for tone.

## Workflow

### Step 1: pre-flight

Run these in parallel:

- `git status --porcelain` - working tree should be clean. If dirty, print the status and ask the user whether to abort or continue (the skill commits its own version bump + rebuilds; pre-existing uncommitted work would land in the same commit, which is usually wrong).
- `git tag --list "v*" --sort=-v:refname | head -1` - the previous tag. If empty, this is the first release; treat the prev-tag as empty (initial commit).
- `Get-Content versions.json | ConvertFrom-Json` - the current mod + component versions.

Validate the input version:
- Must match `^\d+\.\d+\.\d+$`.
- Must be strictly greater than the current `mod` field (semver compare, not lexical).

If either check fails, print why and stop.

### Step 2: per-component diffs

For each of the four vanilla components, run `git diff --name-only <prev-tag> -- <paths>` and capture whether the diff is empty:

- `core`: `src/dlc sounds`
- `engine`: `src/engine dist/engine`
- `runtime`: `src/proxy dist/proxy third_party/tolk`
- `cinematics`: `"audio described intros"`

Then the seven mod-state component versions (`vp_overlay`, `cp_overlay`, `lekmod_overlay`, `vp_modpack`, `cp_modpack`, `vp_runtime`, `lekmod_dlc`) plus the two embedded-fork versions (`engine_vp`, `engine_lekmod`). These don't map one-to-one to a source tree; decide them by these rules, not a raw diff:

- A plain release (no upstream re-pin) leaves `vp_modpack`, `cp_modpack`, `vp_runtime`, and `lekmod_dlc` alone. They move only when `resync-vp.ps1` / `resync-lekmod.ps1` bumped them, which would already be reflected in `versions.json` (the re-sync scripts bump the fork, overlay, runtime, DLC, and modpack fields themselves through `tools/component-versions.ps1`). Do NOT hand-bump them - re-baking the modpacks needs manual merged-DB sessions, and a needless bump forces every mod player to redownload a ~600 MB package. Still verify the coupling below against `git diff <prev-tag> -- dist/engine-vp dist/engine-lekmod versions.json`: a re-pin whose modpack phase was never run leaves `vp_modpack` / `cp_modpack` unbumped behind a moved fork. One exception to hands-off: `lekmod_dlc` also carries the map-generation progress hook that `tools/dlc-assembly.ps1` splices into Lekmap Pangaea v6.3 (`Add-CivVAccessLekmapProgressHook`), so if that function changed since the prev tag and `lekmod_dlc` has not otherwise moved, bump it, or the release re-uploads the prior zip with the old hook.
- If `core` bumped, also bump `vp_overlay`, `cp_overlay`, and `lekmod_overlay`. Each overlay is the delta against `core`, so a core change shifts the overlay's bytes; leaving the overlay version flat would make the packager re-fetch a stale prior zip that no longer matches the new core.
- Fork coupling: if `engine_vp` changed since the prev tag, bump `vp_modpack` and `cp_modpack` (both embed that fork). If `engine_lekmod` changed, bump `lekmod_dlc`. The packager warns on this exact coupling, but set it here rather than relying on the warning.
- First-release exception: any mod-state component the prev tag's `versions.json` didn't have (the prev release predates VP/LekMod support) has no prior asset to fetch, so it builds from source this release regardless of its version field. That makes step 3's build prerequisites mandatory for this release.

Components with empty diffs (and mod-state components left unbumped per the rules above) do NOT bump - they ship under their existing version (the per-asset digest skip in Loadstone's download cache and installers from before Loadstone handles dedup).

For components with non-empty diffs, decide the bump level from the diff itself. The bump rules (from RELEASING.md):

- **Patch**: fixes that don't change the install-manifest schema, asset naming, or any cross-component contract.
- **Minor**: new features, new engine bindings, new strings or sounds. Anything user-visible that isn't a fix.
- **Major**: install-manifest schema break or asset-naming break. Reserve for "tell players on installers from before Loadstone to switch to Loadstone" events. Never auto-pick major - if the diff genuinely looks like a schema break, stop and ask.

Read the file list and skim `git diff --stat <prev-tag> -- <paths>`. New files under `src/dlc/UI/`, new `TXT_KEY_CIVVACCESS_*` keys, new `CIVVACCESS:` engine bindings, new `.wav` files, or new modules under `src/dlc/UI/Shared/` are minor signals. Pure edits to existing files - typo fixes, string rewording, behavior tweaks, refactors - are patch. Decide and proceed; report the decisions in the final summary so the user can interject if they disagree.

### Step 3: rebuild any changed component artifacts

For each vanilla component whose source tree changed since the prev tag, the corresponding `dist/` artifact must be rebuilt before packaging:

- `src/proxy/` changed → `./build-proxy.ps1` (writes `dist/proxy/lua51_Win32.dll`).
- `src/engine/` changed → `./build-engine.ps1` (writes `dist/engine/CvGameCore_Expansion2.dll`, ~1-2 minutes).

Run these now if needed. Run them sequentially - they each write under `dist/` and the package step in step 6 reads from there. The cinematics and core components don't have a build step; they ship straight from source.

Any mod-state component that will build from source this release (step 2 bumped it, or it's new this release) needs its non-committed build inputs staged first, or `package-release.ps1` throws partway naming the missing one:

- Overlays (`vp-overlay` / `cp-overlay` / `lekmod-overlay`): `build/vendor/{vp,cp,lekmod}`. Generate them exactly as `resync-*.ps1` does, with the source flags — `--mods` defaults to the player's `Documents` MODS folder, which a modpack-deployed install does NOT populate with the VP/CP mod, so a bare `generate --engine vp` reads empty source and ~11 recipes fail with a "NOT generated" list and exit 1. Point `--mods`/`--clone`/`--lekmod` at the sibling clones the re-sync mirrors into:
  - `py tools/vendoring/vendor.py generate --engine vp --mods ../Community-Patch-DLL --clone ../Community-Patch-DLL`
  - `py tools/vendoring/vendor.py generate --engine cp --mods ../Community-Patch-DLL --out build/vendor/cp`
  - `py tools/vendoring/vendor.py generate --engine lekmod --lekmod ../Lekmod --out build/vendor/lekmod`

  Each must exit 0. A nonzero exit means a recipe no longer matches the pinned source — that is a re-sync concern, not a plain release; stop and surface it rather than shipping a tree with missing override files. On a plain release these trees already exist from the last re-sync, so regenerate only if you suspect they were clobbered (e.g. a prior bare-command attempt this session). Do not chain the three with `&&` — a failure short-circuits the rest and leaves you unsure which trees are stale.
- `vp-modpack`: `build/modpack-out` from `./build-modpack.ps1`. `cp-modpack`: `build/modpack-cp-out` from `./build-modpack-cp.ps1`. Both bakes require a prior manual merged-DB session (see `docs/llm-docs/cp-vp-support.md`) - they are NOT one-button. If step 2 left these versions unbumped, the packager re-fetches the prior zips and you skip the bake; only stage them when the version actually moved.
- `lekmod-dlc`: the sibling LekMod clone plus `dist/engine-lekmod/CvGameCore_Expansion2.dll` from `./build-engine-lekmod.ps1`.
- `vp-runtime`: `build/vp-runtime`, which the packager stages on demand from the sibling Community-Patch-DLL clone (pass `-ClonePath` to `package-release.ps1` if it isn't beside the repo).

For the first release introducing the mod-state components, all seven build from source, so every input above must be present. This is a heavy, partly-manual setup; if the bakes/clones aren't ready, stop and tell the user what's missing rather than half-running the packager. On later plain releases where the mod-state versions stay put, none of these inputs are needed - the packager re-fetches prior bytes.

If the diff shows the corresponding `dist/` file is already updated in the working tree (which the pre-flight should have caught - working tree must be clean), trust it and skip the build.

If a build script fails, stop and surface the error. Do not patch around it.

### Step 4: edit versions.json

Update the mod field to the new version. Update each component field per step 2 decisions. Leave unchanged components alone. Preserve formatting (the file uses spaces around colons in the inner block - mirror what's there).

This is the only place the mod's "internal" version is set. `deploy.ps1` and `package-release.ps1` both read `versions.json` and generate `UI/InGame/CivVAccess_Version.lua` into the deployed / staged DLC payload from it; the in-game boot announcement (`TXT_KEY_CIVVACCESS_BOOT_INGAME`) reads `civvaccess_shared.version` set by that file. So bumping `versions.json` here is what makes the boot speech say the new version - no separate manual edit needed in `src/dlc/`. The smoke test below (step 7) confirms the deployed Version.lua reflects the new mod version.

### Step 5: update CHANGELOG.md

If `## [Unreleased]` already has body content, the user wrote it - keep it verbatim. Otherwise, draft a body from `git log --oneline <prev-tag>..HEAD` plus the per-component diff summary. Mirror RELEASING.md's tone: terse, user-visible only, no internal refactors / test changes / build-script tweaks. The body is what Loadstone and installers from before Loadstone show the player on update, so it reads to a non-developer.

Then rewrite the file: replace the line `## [Unreleased]` with `## [X.Y.Z] - YYYY-MM-DD` (today's date) followed by the body, and prepend a fresh empty `## [Unreleased]` section above it.

The exact `## [X.Y.Z] - YYYY-MM-DD` header format is byte-stable - installers from before Loadstone parse for it. ASCII hyphens, today's date in `YYYY-MM-DD`. Get today's date from the session context (`Today's date is ...` in the system prompt) or `Get-Date -Format yyyy-MM-dd`.

### Step 6: package

Run `./package-release.ps1`. It reads `versions.json`, stages each of the twelve components, zips them under `dist/release/`, and writes `SHA256SUMS`. It fails up front if any expected build artifact or mod-state build input is missing - which means step 3 was incomplete and you need to run the missing builder / stage the missing tree.

Watch the output for the fork-staleness warning (`engine_vp changed (...) but vp-modpack stayed ...` or the `engine_lekmod` / `lekmod-dlc` form). If it fires, you under-bumped in step 2: the component's zip would reuse the prior release's bytes with a stale fork embedded (silent MP desync). Stop, fix the bump in `versions.json`, and re-run.

After it succeeds, verify all twelve expected zips exist with the expected names plus `SHA256SUMS`:

- `dist/release/core-blind-<core-version>.zip`
- `dist/release/core-sighted-<core-version>.zip`
- `dist/release/engine-<engine-version>.zip`
- `dist/release/runtime-<runtime-version>.zip`
- `dist/release/cinematics-<cinematics-version>.zip`
- `dist/release/vp-overlay-<vp_overlay-version>.zip`
- `dist/release/cp-overlay-<cp_overlay-version>.zip`
- `dist/release/lekmod-overlay-<lekmod_overlay-version>.zip`
- `dist/release/vp-modpack-<vp_modpack-version>.zip`
- `dist/release/cp-modpack-<cp_modpack-version>.zip`
- `dist/release/vp-runtime-<vp_runtime-version>.zip`
- `dist/release/lekmod-dlc-<lekmod_dlc-version>.zip`
- `dist/release/SHA256SUMS`

### Step 6b: write the Loadstone release manifest

Run `./package-loadstone.sh` on the Mac. `package-release.ps1` is Windows-only, but this script runs on the Mac: the repo folder is shared between the Mac and the Windows VM, so it sees the zips the Windows run wrote. When this session runs on Windows, ask the user to run it on the Mac and wait for its output. It needs the Loadstone checkout at `../../loadstone` (github.com/rashadnaqeeb/loadstone) or wherever `LOADSTONE_DIR` points, and builds the Loadstone CLI there with cargo.

It writes `dist/release/loadstone-release.json` through `loadstone package`:

- `loadstone-packages/civ-v-access.json` frozen for this version (manifestVersion 2, because its text is translated).
- Each of the twelve zips by exact file name, with its sha256 and the install options it serves.
- This version's `CHANGELOG.md` section as the release notes, so step 5 must be done first. If the repo has translated changelogs (`CHANGELOG.<lang>.md`, for example `CHANGELOG.fr.md`), the script adds each one's section for this version as a translation (`--notes-file <lang>=<file>`), and fails if any of them lacks that section: translate it or remove the file. Today there are none.

Then it runs `loadstone validate --scope loadstone-packages` on the result and checks it against the zips on disk (version, the twelve file names, every hash). If any step fails it deletes the output, so a stale or half-written manifest can never be uploaded. Expect it to end with `Checked .../loadstone-release.json (vX.Y.Z, 12 artifacts, ...)`. With no translated changelogs, validate prints one warning, `releaseNotes: not translated`; that is expected. Any error is not: stop and fix it.

The manifest names each zip by its exact file name and hash, so it must come after the final `package-release.ps1` run. A `-Only` run of the packager deletes `loadstone-release.json` for this reason (a full run wipes `dist/release/`); re-run `./package-loadstone.sh` after any rebuild.

Do not go on to step 7 until `dist/release/` holds exactly fourteen files: the twelve zips above, `SHA256SUMS` and `loadstone-release.json`.

### Step 7: smoke test

Wipe the local install, then redeploy from the just-built `dist/` and `src/`:

```
./deploy.ps1 -Uninstall
./deploy.ps1
```

The deploy script auto-detects the game dir via Steam registry / library folders and prints it as `Game dir: <path>` in stdout. Capture that line; don't hardcode the path. Then read the install manifest at `<Game>\Assets\DLC\DLC_CivVAccess\CivVAccess.install.json` and the generated boot-version file at `<Game>\Assets\DLC\DLC_CivVAccess\UI\InGame\CivVAccess_Version.lua`. Verify:

- `mod_version` in the manifest matches the new mod version.
- `components.core.version` matches the core version in versions.json (same for engine, runtime, cinematics).
- `profile` is `blind`.
- `civvaccess_shared.version` in `CivVAccess_Version.lua` matches the new mod version. This is what the in-game boot announcement speaks; if it disagrees with `versions.json`, the player will hear a stale version even though the manifest says otherwise.

If any field doesn't match, stop and investigate - the deploy script reads from versions.json, so a mismatch means the file edit didn't land or the deploy didn't run.

This is the same `dist/` and `src/` content the package script just zipped, so a clean local deploy gives high confidence in what Loadstone will deliver. Don't try to launch the game; the manifest verification is enough.

This smoke test covers only the vanilla-blind path. The seven mod-state zips ship unverified by this skill - the modpack states can't be auto-deployed (they need the manual merged-DB bakes). That's expected; the maintainer's Loadstone round-trip (step 12) is where at least one mod state gets exercised. Don't try to deploy a mod state here as a substitute.

### Step 8: commit

Stage and commit. With no rebuilds in step 3 (the common case for a core-only release), the commit is just `versions.json` + `CHANGELOG.md`. With rebuilds, also stage whichever `dist/` artifacts step 3 produced — `git status` lists them under modified, add only the ones that actually changed:

- `versions.json` (always)
- `CHANGELOG.md` (always)
- `dist/proxy/lua51_Win32.dll` (only if `build-proxy.ps1` ran)
- `dist/engine/CvGameCore_Expansion2.dll` (only if `build-engine.ps1` ran)

`dist/release/*.zip`, `SHA256SUMS` and `loadstone-release.json` are NOT committed - they're release artifacts, not source. They live in `dist/release/` only long enough for `gh release create` to upload them.

Commit message: `Release vX.Y.Z`. Follow CLAUDE.md's commit-message format.

```
git add versions.json CHANGELOG.md <any dist artifacts>
git commit -m "Release vX.Y.Z"
```

### Step 9: tag

```
git tag vX.Y.Z
```

Tag matches the `mod` field exactly, with a leading `v`. No annotation needed (RELEASING.md uses lightweight tags).

### Step 10: push (user confirms)

Pushing is a remote action. Show the user `git log --oneline -1` (the new release commit) and ask them to confirm the push. On confirmation:

```
git push origin main
git push origin vX.Y.Z
```

If push fails (rejected because main moved, etc.), stop and surface the error. Do NOT force-push.

### Step 11: create the GitHub Release

The Bash tool runs `/usr/bin/bash`, so this must be a single-line bash invocation (or use `\` line continuations). **Do not use PowerShell-style backticks for line continuation** - bash interprets backticks as command substitution and the call silently fails to attach assets, leaving an empty release published. If this happens, recover with `gh release edit vX.Y.Z --title "vX.Y.Z" --notes "..."` plus `gh release upload vX.Y.Z <files...>`.

Run it as one line. All twelve component zips must be attached, not just the vanilla five - omitting a mod-state zip publishes a release that strands every player on that state:

```
gh release create vX.Y.Z dist/release/core-blind-*.zip dist/release/core-sighted-*.zip dist/release/engine-*.zip dist/release/runtime-*.zip dist/release/cinematics-*.zip dist/release/vp-overlay-*.zip dist/release/cp-overlay-*.zip dist/release/lekmod-overlay-*.zip dist/release/vp-modpack-*.zip dist/release/cp-modpack-*.zip dist/release/vp-runtime-*.zip dist/release/lekmod-dlc-*.zip dist/release/SHA256SUMS dist/release/loadstone-release.json --title "vX.Y.Z" --notes "See [CHANGELOG.md](https://github.com/rashadnaqeeb/Civ-V-Access/blob/main/CHANGELOG.md) for details."
```

The body intentionally points at the changelog rather than duplicating it. Loadstone shows the version's CHANGELOG section from `loadstone-release.json`, and installers from before Loadstone parse `CHANGELOG.md` for the slice between the player's old and new versions; the GitHub Release body is just a courtesy for humans browsing the Releases page.

If `dist/release/loadstone-release.json` is missing when you get here, step 6b did not run or a later rebuild removed it: run it now, before creating the release.

After it returns, run `./verify-release.sh vX.Y.Z` (on the Mac; it needs `gh`, `python3` and the Loadstone checkout). It checks the published release, not the local folder:

- the twelve zips named from the tag's `versions.json`, `SHA256SUMS` and `loadstone-release.json` are all attached, and nothing else is;
- the attached `loadstone-release.json` is for vX.Y.Z, names exactly those twelve zips, and each sha256 in it equals GitHub's digest for the uploaded asset;
- `loadstone validate` accepts the attached copy.

It must end with `OK: every expected asset is attached and loadstone-release.json matches the uploaded zips` and exit 0. If it reports `missing asset: loadstone-release.json`, upload it with `gh release upload vX.Y.Z dist/release/loadstone-release.json` and run it again. If it reports a missing zip, upload that zip the same way. If a hash does not match, a zip changed after step 6b: re-run `./package-loadstone.sh`, then `gh release upload vX.Y.Z dist/release/loadstone-release.json --clobber`, and verify again. Never report the release as done while it fails.

### Step 12: report and hand off the round-trip check

Tell the user:

- The new mod version, plus per-component versions (which bumped, which stayed).
- The CHANGELOG entry that was committed.
- That the smoke test passed (manifest read back the new versions), noting it covered only the vanilla-blind path.
- That the release is published and `./verify-release.sh vX.Y.Z` passed: quote its OK line, which confirms the fourteen assets by name, including `loadstone-release.json`, and that the manifest's hashes match the uploaded zips.
- **Action item for the user**: install Civ V Access from Loadstone on a clean machine (or after `./deploy.ps1 -Uninstall` locally). Confirm it detects the game install, asks the profile and game-version questions, downloads the chosen components, verifies their hashes, and lands a working install. Exercise at least one mod state (Vox Populi, Community Patch, or LekMod) - that's the only check the mod-state zips were uploaded and resolve, since the skill's smoke test is vanilla-only. For an upgrade test, press Update on an existing Loadstone install; confirm the digest skip excludes unchanged components and the changelog slice shows what changed.

The Loadstone round-trip can't be automated from this skill - it is interactive. The user does it manually and reports back if anything's off.

Don't open a PR. The release commit goes straight on main; tags + GitHub Release are the deliverable.

## Constraints

- Component versions only bump when their source diff vs. the prev tag is non-empty. Bumping a component whose digest is identical to last release just makes the changelog noisier without saving anything.
- The release carries twelve component zips, not five. Always attach all twelve in `gh release create`; the seven mod-state zips (`vp-overlay`, `cp-overlay`, `lekmod-overlay`, `vp-modpack`, `cp-modpack`, `vp-runtime`, `lekmod-dlc`) are as load-bearing as the vanilla five. Fourteen assets total.
- Every release carries `loadstone-release.json`, generated by `./package-loadstone.sh` after the final packager run and confirmed attached by `./verify-release.sh`. Without it Loadstone cannot install the release. An asset count is not a substitute for that check.
- Mod-state component versions follow the step 2 rules, not a raw source diff: a plain release leaves the modpack / runtime / DLC versions alone, bumps the overlays when `core` bumps, and bumps the embedding component when its fork (`engine_vp` / `engine_lekmod`) moved. Never hand-bump `vp_modpack` / `cp_modpack` for a plain release - re-baking needs manual merged-DB sessions and a needless bump forces a ~600 MB redownload.
- Heed the packager's fork-staleness warning. A fork rebuilt without bumping the component that embeds it ships a stale fork inside the reused prior zip - a silent MP desync.
- Mod version always bumps - it's the release tag and the changelog key.
- Never rotate the engine DLL GUID. It's the multiplayer compatibility key. The engine version in versions.json is independent of the GUID.
- Never rename existing release assets. Don't delete a published release. Players who installed an older version may re-resolve their digests against historical releases as part of a re-verify path.
- Never ship a release whose `versions.json` doesn't match what's actually built. The deploy script and packager both stamp those numbers into install manifests and asset filenames; lying about them strands installers from before Loadstone.
- Major mod bumps are reserved for install-manifest schema breaks. Installers from before Loadstone cannot self-update, so a major mod bump is a "tell those players to switch to Loadstone" event. Don't auto-pick major; if the diff looks like a schema break, stop and ask.
- Commits in this repo do NOT carry a Claude Co-Authored-By trailer.
- Pushing and `gh release create` are remote actions. Confirm before pushing. After push, the release create is the natural follow-on, no second confirm needed.

## What NOT to do

- Don't skip step 3 (rebuilds) if a component's source changed. The packager will fail anyway, but the failure mode is downstream and confusing; running the right builder up front is the cheap path. The same goes for the mod-state build inputs (vendor trees, modpack bakes, LekMod clone) when a mod-state component builds from source - stage them first or stop and tell the user what's missing.
- Don't upload only the vanilla zips. The packager builds all twelve; an upload missing the mod-state ones publishes a release that strands VP / CP / LekMod players. Run `./verify-release.sh vX.Y.Z` after publishing.
- Don't create the release without `dist/release/loadstone-release.json`, and don't upload one left over from an earlier run: `./package-loadstone.sh` rewrites it from scratch, so run it after the final packager run. Don't skip `./verify-release.sh` or treat an asset count as passing.
- Don't skip the smoke test (step 7). It's the last barrier between a typo in versions.json and a broken install.
- Don't include `dist/release/` zips, `SHA256SUMS` or `loadstone-release.json` in the commit. Those are release artifacts, not source; only the `gh release create` upload needs them.
- Don't run `./test.ps1`. It's a Lua harness; it can't see the version bump or the build artifacts. The deploy + manifest read in step 7 is the relevant smoke test.
- Don't force-push. Don't push tags before main. Don't skip the user's push confirmation.
- Don't try to verify the Loadstone round-trip yourself. It's interactive; the user does it.
- Don't draft a long GitHub Release body. The body points at CHANGELOG.md and that's it - by design, so the changelog stays the single source of truth.

## Backfilling `loadstone-release.json` on a published release

If `./verify-release.sh` shows an older release without `loadstone-release.json` (v2.4.0 is one), it can be added without touching the release's zips. This is a remote action: confirm with the user before the upload.

1. Get that release's zips: `dist/release/` if it still holds exactly that release's set, otherwise `gh release download vX.Y.Z --pattern '*.zip' --dir <empty folder>`.
2. `./package-loadstone.sh --ref vX.Y.Z --release-dir <that folder> --out <scratch>/loadstone-release.json`. `--ref` reads `versions.json` and the changelogs from the tag, so unreleased edits in the working tree don't leak in. The project manifest comes from the working tree, since older tags predate it, so first check that `loadstone-packages/civ-v-access.json` has no uncommitted edits and that its install steps fit that release's zips (the zip layouts come from `package-release.ps1`; `git diff vX.Y.Z -- package-release.ps1` should show nothing that changes them).
3. `./verify-release.sh vX.Y.Z --json <scratch>/loadstone-release.json --allow-extra` must pass: it compares the file's hashes against GitHub's digests for the uploaded zips. `--allow-extra` tolerates the old `CivVAccessInstaller.exe` on releases from before Loadstone.
4. With the user's go-ahead: `gh release upload vX.Y.Z <scratch>/loadstone-release.json`, then `./verify-release.sh vX.Y.Z --allow-extra`.
