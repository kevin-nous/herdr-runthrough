#!/bin/sh
# Installs the run-through mod into the Herdr app's home (~/.config/herdr-app, or $HERDR_APP_HOME).
#
#   ./install.sh               copy the mod and add its keys (only keys that are free)
#   ./install.sh --link        symlink the mod folder instead of copying it (for working on it)
#   ./install.sh --uninstall   remove the mod (its keys stay; see the README)
#
# It never overwrites a folder or key that isn't its own: a mod of the same name that this script did not put there is
# skipped, and so is a key already bound. keys.json is backed up first.
set -eu

HERE=$(cd "$(dirname "$0")" && pwd)
APP=${HERDR_APP_HOME:-$HOME/.config/herdr-app}
MARKER=.herdr-runthrough
LINK=0
UNINSTALL=0
for a in "$@"; do
  case "$a" in
    --link) LINK=1 ;;
    --uninstall) UNINSTALL=1 ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "unknown argument: $a" >&2; exit 2 ;;
  esac
done

say() { printf '%s\n' "$*"; }
command -v python3 >/dev/null 2>&1 || { say "python3 is needed (macOS: xcode-select --install)." >&2; exit 1; }
if [ ! -d "$APP" ]; then
  say "No Herdr app home at $APP: start Herdr once, or set HERDR_APP_HOME." >&2
  exit 1
fi
src=$HERE/mods/runthrough
dst=$APP/mods/runthrough

if [ "$UNINSTALL" = 1 ]; then
  if [ -L "$dst" ]; then case "$(readlink "$dst")" in "$HERE"/*) rm "$dst"; say "removed mods/runthrough" ;; esac
  elif [ -f "$dst/$MARKER" ]; then rm -rf "$dst"; say "removed mods/runthrough"; fi
  say "Done. Keys this script added are still in keys.json (a backup from before is beside it)."
  exit 0
fi

mkdir -p "$APP/mods"
if [ -L "$dst" ]; then
  case "$(readlink "$dst")" in "$HERE"/*) rm "$dst" ;; *) say "SKIP mods/runthrough: a link to somewhere else is there" >&2; exit 3 ;; esac
elif [ -e "$dst" ]; then
  if [ -f "$dst/$MARKER" ]; then rm -rf "$dst"; else say "SKIP mods/runthrough: a folder of that name is already there" >&2; exit 3; fi
fi
if [ "$LINK" = 1 ]; then ln -s "$src" "$dst"; else cp -R "$src" "$dst"; : > "$dst/$MARKER"; fi
say "mods/runthrough"
if command -v herdr-app >/dev/null 2>&1 && [ -S "$APP/herdr-app.sock" ]; then
  HERDR_APP_HOME=$APP herdr-app check "$dst" >/dev/null 2>&1 || say "  herdr-app check found a problem: run herdr-app check $dst" >&2
fi

python3 - "$APP/keys.json" "$HERE/keys.json" <<'PY'
import json, os, shutil, sys, time
mine, theirs = sys.argv[1], sys.argv[2]
add = json.load(open(theirs))
try:
    keys = json.load(open(mine)) if os.path.exists(mine) else {}
except ValueError:
    sys.exit(f"{mine} is not valid JSON: the mod is in, but add its keys yourself (see keys.json)")
if not isinstance(keys, dict) or not all(isinstance(v, dict) for v in keys.values()):
    sys.exit(f"{mine} is not a keys file Herdr reads: the mod is in, but add its keys yourself (see keys.json)")
added, taken = [], []
for section, binds in add.items():
    have = keys.setdefault(section, {})
    for key, action in binds.items():
        if have.get(key) == action:
            continue
        if key in have:
            taken.append(f"{section} {key} (now {have[key]!r}, wanted {action!r})")
            continue
        have[key] = action
        added.append(f"{section} {key} -> {action}")
if added:
    if os.path.exists(mine):
        shutil.copy(mine, f"{mine}.bak-herdr-runthrough-{time.strftime('%Y%m%d%H%M%S')}")
    tmp = mine + ".tmp"
    with open(tmp, "w") as f:
        json.dump(keys, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.replace(tmp, mine)
for a in added:
    print(f"key {a}")
for t in taken:
    print(f"key left alone: {t}", file=sys.stderr)
PY
exit 0
