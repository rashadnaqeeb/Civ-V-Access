#!/bin/sh
# Checks a published GitHub release the way Loadstone and the old installer will see it:
# - exactly the fourteen expected assets are attached: the twelve component zips named from the
#   tag's versions.json, SHA256SUMS and loadstone-release.json (an asset count alone is not
#   enough: v2.4.0 had fourteen assets, with the old installer exe in place of the manifest);
# - the attached loadstone-release.json is for this tag's version, names exactly those twelve
#   zips, and every sha256 in it equals GitHub's digest for the uploaded asset;
# - `loadstone validate` accepts it.
# Exits nonzero, listing every problem, if any check fails.
#
# Usage: ./verify-release.sh <tag> [--json <file>] [--allow-extra]
#   --json         Check this local loadstone-release.json against the release's assets instead
#                  of the attached one. Use it before attaching a manifest to a release that is
#                  already published; a release without one is then reported, not failed.
#   --allow-extra  Report assets beyond the fourteen instead of failing on them (older releases
#                  carry CivVAccessInstaller.exe).
# Needs gh (authenticated), python3 and the Loadstone checkout (../../loadstone or LOADSTONE_DIR).
set -eu

repo="$(cd "$(dirname "$0")" && pwd)"
cd "$repo"  # gh finds the GitHub repo from the checkout
tag=""
json=""
allow_extra=0
while [ $# -gt 0 ]; do
    case "$1" in
        --json) json="${2:?--json needs a value}"; shift 2 ;;
        --allow-extra) allow_extra=1; shift ;;
        -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
        -*) echo "Unknown argument: $1 (see --help)" >&2; exit 2 ;;
        *) [ -z "$tag" ] || { echo "Only one tag, please" >&2; exit 2; }; tag="$1"; shift ;;
    esac
done
[ -n "$tag" ] || { echo "Usage: ./verify-release.sh <tag> [--json <file>] [--allow-extra]" >&2; exit 2; }

loadstone="${LOADSTONE_DIR:-$(cd "$repo/../.." && pwd)/loadstone}"
cli="$loadstone/target/release/loadstone"
[ -f "$loadstone/Cargo.toml" ] || { echo "Loadstone checkout not found: $loadstone (set LOADSTONE_DIR)" >&2; exit 1; }

work="$(mktemp -d "${TMPDIR:-/tmp}/civ-verify-XXXXXX")"
trap 'rm -rf "$work"' EXIT

git -C "$repo" show "$tag:versions.json" > "$work/versions.json" ||
    { echo "Tag $tag not found locally (git fetch --tags)" >&2; exit 1; }
gh release view "$tag" --json assets --jq '.assets[] | [.name, (.digest // "")] | @tsv' \
    > "$work/assets.tsv"

if [ -n "$json" ]; then
    cp "$json" "$work/loadstone-release.json"
    mode=local
elif grep -q '^loadstone-release\.json	' "$work/assets.tsv"; then
    gh release download "$tag" --pattern loadstone-release.json --dir "$work/download"
    cp "$work/download/loadstone-release.json" "$work/loadstone-release.json"
    mode=attached
else
    mode=missing
fi

status=0
python3 -I - "$tag" "$work" "$mode" "$allow_extra" <<'PY' || status=1
import json, os, sys
tag, work, mode, allow_extra = sys.argv[1:]
c = json.load(open(os.path.join(work, "versions.json"), encoding="utf-8"))["components"]
zips = [f"{prefix}-{c[field]}.zip" for prefix, field in [
    ("core-blind", "core"), ("core-sighted", "core"), ("engine", "engine"),
    ("runtime", "runtime"), ("cinematics", "cinematics"), ("vp-overlay", "vp_overlay"),
    ("cp-overlay", "cp_overlay"), ("lekmod-overlay", "lekmod_overlay"),
    ("vp-modpack", "vp_modpack"), ("cp-modpack", "cp_modpack"),
    ("vp-runtime", "vp_runtime"), ("lekmod-dlc", "lekmod_dlc")]]
expected = zips + ["SHA256SUMS", "loadstone-release.json"]
digests = {}
for line in open(os.path.join(work, "assets.tsv"), encoding="utf-8"):
    name, _, digest = line.rstrip("\n").partition("\t")
    digests[name] = digest.removeprefix("sha256:")

problems, notes = [], []
for name in expected:
    if name not in digests:
        if name == "loadstone-release.json" and mode == "local":
            notes.append("loadstone-release.json is not attached yet (checking the local file)")
        else:
            problems.append(f"missing asset: {name}")
extra = sorted(set(digests) - set(expected))
if extra:
    (notes if allow_extra == "1" else problems).append(f"unexpected asset(s): {', '.join(extra)}")

if mode != "missing":
    release = json.load(open(os.path.join(work, "loadstone-release.json"), encoding="utf-8"))
    if release.get("id") != "civ-v-access":
        problems.append(f"loadstone-release.json id is {release.get('id')!r}")
    if str(release.get("version", "")).lstrip("v") != tag.lstrip("v"):
        problems.append(f"loadstone-release.json is for version {release.get('version')!r}, not {tag}")
    named = {a.get("file"): a.get("sha256") for a in release.get("artifacts", [])}
    if sorted(named) != sorted(zips):
        problems.append(f"loadstone-release.json names {sorted(named)}, expected {sorted(zips)}")
    for name, sha in named.items():
        if name in digests and digests[name] != sha:
            problems.append(f"{name}: loadstone-release.json has sha256 {sha}, GitHub has {digests[name] or 'no digest'}")

print(f"{tag}: {len(digests)} asset(s) attached; expected {len(expected)}")
for n in notes:
    print(f"  note: {n}")
if problems:
    print("FAILED:")
    for p in problems:
        print(f"  {p}")
    sys.exit(1)
if mode == "local":
    print("OK: the local loadstone-release.json matches the uploaded zips; attach it, then re-run without --json")
else:
    print("OK: every expected asset is attached and loadstone-release.json matches the uploaded zips")
PY

if [ "$mode" != missing ]; then
    [ -x "$cli" ] || (cd "$loadstone" && cargo build -q --release -p loadstone-cli)
    "$cli" validate --scope "$repo/loadstone-packages" "$work/loadstone-release.json" || status=1
fi
exit "$status"
