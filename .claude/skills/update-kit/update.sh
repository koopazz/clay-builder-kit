#!/usr/bin/env bash
# Clay Builder Kit updater.
#
# Copies the kit's own files from a NEW copy of the kit (the folder this script
# sits in) into the person's working folder, and nothing else.
#
#   bash <new-copy>/.claude/skills/update-kit/update.sh            # shows the plan, changes nothing
#   bash <new-copy>/.claude/skills/update-kit/update.sh --apply    # does it
#   ... --target <folder>   the person's kit folder (default: the current folder)
#
# Safety, in order:
#   1. Only paths listed in kit-files.txt are looked at. Everything else is untouched.
#   2. The person's own folders (context/, logs/, specs/) and local settings can never
#      be replaced, whatever kit-files.txt says. A missing file there may be created.
#   3. Every file that is replaced is copied to .kit-backups/<time>/replaced/ first.
#   4. Nothing is ever deleted.
set -eu

APPLY=0
TARGET="$(pwd)"
while [ $# -gt 0 ]; do
  case "$1" in
    --apply) APPLY=1 ;;
    --target) shift; TARGET="$1" ;;
    -h|--help) sed -n '2,18p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

HERE="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$(cd "$HERE/../../.." && pwd)"
TARGET="$(cd "$TARGET" && pwd)"
MANIFEST="$HERE/kit-files.txt"

is_kit() { [ -f "$1/CLAUDE.md" ] && head -1 "$1/CLAUDE.md" | grep -q "Clay Builder Kit"; }
version_of() { grep -m1 -o "Kit version: [0-9][0-9.]*" "$1/CLAUDE.md" 2>/dev/null | sed 's/Kit version: //' || true; }

is_kit "$SOURCE" || { echo "STOP: $SOURCE is not a copy of the Clay Builder Kit." >&2; exit 1; }
is_kit "$TARGET" || { echo "STOP: $TARGET is not a Clay Builder Kit folder. Run this from inside the person's kit folder, or pass --target." >&2; exit 1; }
[ "$SOURCE" != "$TARGET" ] || { echo "STOP: the new copy and the folder to update are the same folder. Put the new copy somewhere else first." >&2; exit 1; }
case "$SOURCE/" in "$TARGET"/*) echo "STOP: the new copy is inside the folder to update. Put it outside (a temp folder)." >&2; exit 1 ;; esac
[ -f "$MANIFEST" ] || { echo "STOP: $MANIFEST is missing." >&2; exit 1; }

# The person's own things. Never replaced or merged, whatever the manifest says.
protected() {
  case "$1" in
    specs/_template.md) return 1 ;;
    context/*|logs/*|specs/*) return 0 ;;
    CLAUDE.local.md|.env|.env.*|*/.env|.mcp.json) return 0 ;;
    .claude/settings.json|.claude/settings.local.json) return 0 ;;
    .git/*|.kit-backups/*) return 0 ;;
  esac
  return 1
}

STAMP="$(date -u +%Y-%m-%d-%H%M%S)"
BACKUP="$TARGET/.kit-backups/$STAMP"
n_new=0; n_replaced=0; n_same=0; n_merge=0; n_seeded=0; n_kept=0; n_refused=0

put() { # put <src> <dst>
  mkdir -p "$(dirname "$2")"
  cp -p "$1" "$2"
}

handle() { # handle <how> <relative file path>
  how="$1"; rel="$2"
  src="$SOURCE/$rel"; dst="$TARGET/$rel"
  case "$(basename "$rel")" in .DS_Store) return 0 ;; esac

  if protected "$rel" && [ "$how" != "seed" ]; then
    echo "  REFUSED    $rel  (the person's own file; never replaced)"
    n_refused=$((n_refused+1)); return 0
  fi

  if [ ! -e "$dst" ]; then
    if [ "$how" = "seed" ]; then echo "  create     $rel  (new empty template)"; n_seeded=$((n_seeded+1))
    else echo "  add        $rel"; n_new=$((n_new+1)); fi
    [ $APPLY -eq 1 ] && put "$src" "$dst"
    return 0
  fi

  if cmp -s "$src" "$dst"; then n_same=$((n_same+1)); return 0; fi

  case "$how" in
    replace)
      echo "  replace    $rel"
      n_replaced=$((n_replaced+1))
      if [ $APPLY -eq 1 ]; then put "$dst" "$BACKUP/replaced/$rel"; put "$src" "$dst"; fi ;;
    merge)
      echo "  MERGE      $rel  (not replaced; new copy saved for a merge by hand)"
      n_merge=$((n_merge+1))
      [ $APPLY -eq 1 ] && put "$src" "$BACKUP/incoming/$rel" ;;
    seed)
      echo "  keep       $rel  (theirs; untouched)"
      n_kept=$((n_kept+1))
      [ $APPLY -eq 1 ] && put "$src" "$BACKUP/incoming/$rel" ;;
  esac
  return 0
}

echo "Clay Builder Kit update"
echo "  folder to update: $TARGET  (version $(version_of "$TARGET"))"
echo "  new copy:         $SOURCE  (version $(version_of "$SOURCE"))"
[ $APPLY -eq 1 ] && echo "  mode: APPLY" || echo "  mode: plan only, nothing is changed (add --apply to do it)"
echo

while read -r how path || [ -n "${how:-}" ]; do
  case "${how:-}" in ''|\#*) continue ;; esac
  case "$how" in replace|merge|seed) ;; *) echo "  skipped a line I do not understand: $how $path"; continue ;; esac
  case "$path" in /*|*..*|'') echo "  REFUSED    '$path'  (not a safe path)"; n_refused=$((n_refused+1)); continue ;; esac
  if [ -d "$SOURCE/$path" ]; then
    base="${path%/}"
    find "$SOURCE/$base" -type f | LC_ALL=C sort | while read -r f; do echo "${f#$SOURCE/}"; done > "${TMPDIR:-/tmp}/kit-update-list.$$"
    while read -r rel; do handle "$how" "$rel"; done < "${TMPDIR:-/tmp}/kit-update-list.$$"
    rm -f "${TMPDIR:-/tmp}/kit-update-list.$$"
  elif [ -f "$SOURCE/$path" ]; then
    handle "$how" "$path"
  fi
done < "$MANIFEST"

echo
echo "Summary: $n_replaced to replace, $n_new to add, $n_same already up to date,"
echo "         $n_merge to merge by hand, $n_seeded templates to create, $n_kept of the person's files left untouched, $n_refused refused."
if [ $APPLY -eq 1 ]; then
  if [ -d "$BACKUP" ]; then
    echo "Done. Old copies of replaced files: .kit-backups/$STAMP/replaced/"
    [ -d "$BACKUP/incoming" ] && echo "New copies to compare or merge by hand: .kit-backups/$STAMP/incoming/"
  else
    echo "Done. Nothing needed replacing."
  fi
else
  echo "Nothing was changed."
fi
