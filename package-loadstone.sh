#!/bin/sh
# Writes dist/release/loadstone-release.json, the release manifest the Loadstone mod manager reads.
# Without it attached to a GitHub release, Loadstone cannot install or update to that release.
#
# Loadstone's `package` command freezes loadstone-packages/civ-v-access.json for this version and
# hashes the twelve component zips, each tagged with the install options (profile, state) it
# belongs to, so a player downloads only their setup's components. The release notes are the
# version's CHANGELOG.md section, plus the same section of every translated changelog
# (CHANGELOG.<lang>.md, for example CHANGELOG.fr.md) the repo has. The result is validated, then
# checked against the zips on disk before the script reports success.
#
# Run on a Mac after package-release.ps1 has filled dist/release/ and CHANGELOG.md has the
# version's section (the folder is shared with the Windows VM). Loadstone is a checkout beside
# this repo's parent folder (../../loadstone, from github.com/rashadnaqeeb/loadstone), or wherever
# LOADSTONE_DIR points.
#
# Usage: ./package-loadstone.sh [--ref <git-ref>] [--release-dir <dir>] [--out <file>]
#   --ref          Read versions.json and the changelogs from this commit or tag instead of the
#                  working tree. Use it to write the manifest for a release that is already
#                  published, for example --ref v2.4.0. The project manifest always comes from
#                  the working tree.
#   --release-dir  Folder holding the twelve zips (default dist/release).
#   --out          Where to write the manifest (default <release-dir>/loadstone-release.json).
set -eu

repo="$(cd "$(dirname "$0")" && pwd)"
ref=""
release="$repo/dist/release"
out=""
while [ $# -gt 0 ]; do
    case "$1" in
        --ref) ref="${2:?--ref needs a value}"; shift 2 ;;
        --release-dir) release="${2:?--release-dir needs a value}"; shift 2 ;;
        --out) out="${2:?--out needs a value}"; shift 2 ;;
        -h|--help) sed -n '2,23p' "$0"; exit 0 ;;
        *) echo "Unknown argument: $1 (see --help)" >&2; exit 2 ;;
    esac
done
[ -d "$release" ] || { echo "Release folder not found: $release" >&2; exit 1; }
release="$(cd "$release" && pwd)"
[ -n "$out" ] || out="$release/loadstone-release.json"

loadstone="${LOADSTONE_DIR:-$(cd "$repo/../.." && pwd)/loadstone}"
[ -f "$loadstone/Cargo.toml" ] || {
    echo "Loadstone checkout not found: $loadstone (set LOADSTONE_DIR)" >&2
    exit 1
}

# Never leave an earlier run's manifest in place, and remove this run's unless every check below
# passes: if anything fails, there is no file to upload by mistake.
rm -f "$out"
finished=0
work="$(mktemp -d "${TMPDIR:-/tmp}/civ-loadstone-XXXXXX")"
trap 'rm -rf "$work"; [ "$finished" = 1 ] || rm -f "$out"' EXIT

# The manifest plus a packaging block naming this release's zips (each component carries its
# own version, from versions.json) and the options each one serves; one notes file per language.
python3 -I - "$repo" "$release" "$work" "$ref" <<'PY'
import json, os, re, subprocess, sys
repo, release, work, ref = sys.argv[1:]

def read(name):
    if ref:
        return subprocess.run(["git", "-C", repo, "show", f"{ref}:{name}"], check=True,
                              capture_output=True).stdout.decode("utf-8")
    with open(os.path.join(repo, name), encoding="utf-8") as f:
        return f.read()

def tracked_names():
    if ref:
        listing = subprocess.run(["git", "-C", repo, "ls-tree", "--name-only", ref], check=True,
                                 capture_output=True).stdout.decode("utf-8")
        return listing.splitlines()
    return os.listdir(repo)

versions = json.loads(read("versions.json"))
version = versions["mod"]
if ref.startswith("v") and ref != f"v{version}":
    sys.exit(f"--ref {ref} has versions.json mod {version}; expected v{version}")
c = versions["components"]
def when(**option):
    return {"option": dict(option)}
components = [
    # The first match is the primary artifact: one core always matches.
    ("core-blind", c["core"], when(profile="blind")),
    ("core-sighted", c["core"], when(profile="sighted")),
    ("runtime", c["runtime"], when(profile="blind")),
    ("cinematics", c["cinematics"], when(profile="blind")),
    ("engine", c["engine"], when(state="vanilla")),
    ("vp-overlay", c["vp_overlay"], when(profile="blind", state="vp")),
    ("cp-overlay", c["cp_overlay"], when(profile="blind", state="cp")),
    ("lekmod-overlay", c["lekmod_overlay"], when(profile="blind", state="lekmod")),
    ("vp-modpack", c["vp_modpack"], when(state="vp")),
    ("cp-modpack", c["cp_modpack"], when(state="cp")),
    ("vp-runtime", c["vp_runtime"], when(state="vp")),
    ("lekmod-dlc", c["lekmod_dlc"], when(state="lekmod")),
]
artifacts = []
for artifact_id, ver, cond in components:
    path = os.path.join(release, f"{artifact_id}-{ver}.zip")
    if not os.path.isfile(path):
        sys.exit(f"Release artifact not found: {path} (run package-release.ps1 first)")
    artifacts.append({"file": path, "id": artifact_id, "when": cond})
with open(os.path.join(repo, "loadstone-packages", "civ-v-access.json"), encoding="utf-8") as f:
    manifest = json.load(f)
manifest["packaging"] = {"artifacts": artifacts}
with open(os.path.join(work, "civ-v-access.json"), "w", encoding="utf-8") as f:
    json.dump(manifest, f, indent=2)

def section(text, name):
    """The "## [<version>]" section of a changelog, up to the next "## " heading."""
    lines, found = [], False
    for line in text.splitlines(keepends=True):
        if line.startswith("## "):
            if found:
                break
            found = line.startswith(f"## [{version}]")
            continue
        if found:
            lines.append(line)
    notes = "".join(lines).strip()
    if not notes:
        sys.exit(f"{name} has no non-empty '## [{version}]' section")
    return notes + "\n"

# notes.list: one line per notes file, "path" for English, "lang=path" for a translation.
entries = []
path = os.path.join(work, "notes.md")
open(path, "w", encoding="utf-8").write(section(read("CHANGELOG.md"), "CHANGELOG.md"))
entries.append(path)
for name in sorted(tracked_names()):
    m = re.fullmatch(r"CHANGELOG\.([A-Za-z]{2,3}(?:-[A-Za-z0-9]+)*)\.md", name)
    if not m:
        continue
    lang = m.group(1)
    path = os.path.join(work, f"notes.{lang}.md")
    open(path, "w", encoding="utf-8").write(section(read(name), name))
    entries.append(f"{lang}={path}")
open(os.path.join(work, "notes.list"), "w", encoding="utf-8").write("\n".join(entries) + "\n")
open(os.path.join(work, "version"), "w", encoding="utf-8").write(version)
PY
version="$(cat "$work/version")"

(cd "$loadstone" && cargo build -q --release -p loadstone-cli)
cli="$loadstone/target/release/loadstone"

set -- --manifest "$work/civ-v-access.json" --scope "$repo/loadstone-packages" \
    --version "v$version" --out "$out"
while IFS= read -r notes; do
    set -- "$@" --notes-file "$notes"
done < "$work/notes.list"
"$cli" package "$@"
"$cli" validate --scope "$repo/loadstone-packages" "$out"

# The CLI computed the hashes, but confirm the result is what this release uploads: the right
# version, exactly the twelve zips by file name, and hashes that match the files on disk.
python3 -I - "$out" "$work/civ-v-access.json" "$version" <<'PY'
import hashlib, json, os, sys
release_json, packaging_json, version = sys.argv[1:]
release = json.load(open(release_json, encoding="utf-8"))
expected = json.load(open(packaging_json, encoding="utf-8"))["packaging"]["artifacts"]
problems = []
if release.get("id") != "civ-v-access":
    problems.append(f"id is {release.get('id')!r}, expected 'civ-v-access'")
if str(release.get("version", "")).lstrip("v") != version:
    problems.append(f"version is {release.get('version')!r}, expected {version}")
if not release.get("releaseNotes"):
    problems.append("releaseNotes is empty")
got = {a["file"]: a for a in release.get("artifacts", [])}
want = [os.path.basename(a["file"]) for a in expected]
if sorted(got) != sorted(want):
    problems.append(f"artifacts are {sorted(got)}, expected {sorted(want)}")
for a in expected:
    name = os.path.basename(a["file"])
    h = hashlib.sha256()
    with open(a["file"], "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    if name in got and got[name].get("sha256") != h.hexdigest():
        problems.append(f"{name}: sha256 {got[name].get('sha256')} does not match the file ({h.hexdigest()})")
if problems:
    sys.exit("loadstone-release.json failed its self-check:\n  " + "\n  ".join(problems))
PY

finished=1
echo "Checked $out (v$version, 12 artifacts, $(wc -l < "$work/notes.list" | tr -d ' ') notes language(s))"
