#!/usr/bin/env bash
# =============================================================================
# ai-rules updater: replaces the whole ai-rules/ folder with a released version.
#
# Run from the project root. Agents run it only when the owner asked for an update
# (AGENTS.md §0.3); a run without --yes only shows the plan and changes nothing.
#
#   bash ai-rules/tools/update.sh --check          # installed vs latest release
#   bash ai-rules/tools/update.sh                  # plan for the latest release
#   bash ai-rules/tools/update.sh --yes            # apply it (after the owner approved)
#   bash ai-rules/tools/update.sh --to v2.6.0      # plan / --yes for a given release
#   bash ai-rules/tools/update.sh --repair --yes   # restore the installed version
#   bash ai-rules/tools/update.sh --rollback --yes # put the previous folder back
#
# Options: --allow-major (cross a major version), --force (overwrite local edits
# or downgrade), --source DIR|FILE.tar.gz (offline or fork; default: GitHub
# release of $AI_RULES_REPO, frandika06/docs-ai).
# Writes only ai-rules/ and .artifacts/ai-rules-backup/. Never runs git.
# Exit: 0 done or nothing to do, 1 error, 2 usage, 3 plan shown (approval needed).
# Docs: ai-rules/tools/README.md
# =============================================================================
set -u
export LC_ALL=C
AI_RULES_REPO=${AI_RULES_REPO:-frandika06/docs-ai}
BACKUPS=.artifacts/ai-rules-backup

die() { printf 'ERROR %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }

MODE=update; NEW=""; TARGET=""; YES=0; ALLOW_MAJOR=0; FORCE=0; SOURCE="${AI_RULES_SOURCE:-}"
while [ $# -gt 0 ]; do
  case "$1" in
    --check) MODE=check ;;
    --repair) MODE=repair ;;
    --rollback) MODE=rollback ;;
    --to) shift; TARGET="${1:-}"; [ -n "$TARGET" ] || { echo "--to needs a version" >&2; exit 2; } ;;
    --to=*) TARGET="${1#--to=}" ;;
    --yes|-y) YES=1 ;;
    --allow-major) ALLOW_MAJOR=1 ;;
    --force) FORCE=1 ;;
    --source) shift; SOURCE="${1:-}" ;;
    --source=*) SOURCE="${1#--source=}" ;;
    -h|--help) sed -n '2,22p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $1 (see --help)" >&2; exit 2 ;;
  esac
  shift
done
TARGET=${TARGET#v}

[ -f ai-rules/AGENTS.md ] || { echo "Run this from the project root (the folder that contains ai-rules/)." >&2; exit 2; }

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | awk '{print $1}'
  else openssl dgst -sha256 -r "$1" | awk '{print $1}'
  fi
}
rules_version() { grep -m1 -E '^> \*\*Version:\*\*' "$1/AGENTS.md" 2>/dev/null | sed -E 's/.*Version:\*\*[[:space:]]*//; s/[[:space:]].*//'; }
version_lt() {
  awk -v a="${1#v}" -v b="${2#v}" 'BEGIN { na = split(a, x, "."); nb = split(b, y, "."); n = (na > nb ? na : nb)
    for (i = 1; i <= n; i++) { if ((x[i] + 0) < (y[i] + 0)) exit 0; if ((x[i] + 0) > (y[i] + 0)) exit 1 } exit 1 }'
}
major() { echo "${1%%.*}"; }

# verify a folder against its own MANIFEST.sha256; prints the paths that differ
manifest_diff() { # dir
  [ -f "$1/MANIFEST.sha256" ] || return 0
  while read -r sum path; do
    [ -z "$path" ] && continue
    if [ ! -f "$1/$path" ]; then echo "missing: $path"
    elif [ "$(sha256 "$1/$path")" != "$sum" ]; then echo "edited:  $path"
    fi
  done < "$1/MANIFEST.sha256"
  (cd "$1" && comm -13 <(sed -E 's/^[0-9a-f]+[[:space:]]+\*?//' MANIFEST.sha256 | sort) \
    <(find . -type f ! -name MANIFEST.sha256 ! -name .DS_Store ! -name Thumbs.db | sed 's#^\./##' | sort) | sed 's/^/added:   /')
}

TMP=$(mktemp -d 2>/dev/null || mktemp -d -t ai-rules)
trap 'rm -rf "$TMP"' EXIT

latest_release() {
  local t=""
  if command -v curl >/dev/null 2>&1; then
    t=$(curl -fsS --max-time 10 "https://api.github.com/repos/$AI_RULES_REPO/releases/latest" 2>/dev/null \
      | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name"[[:space:]]*:[[:space:]]*"v?([^"]+)".*/\1/')
  fi
  if [ -z "$t" ] && command -v git >/dev/null 2>&1; then
    t=$(GIT_TERMINAL_PROMPT=0 git ls-remote --tags --refs "https://github.com/$AI_RULES_REPO.git" 2>/dev/null \
      | sed -E 's#.*refs/tags/v?##' | grep -E '^[0-9]+(\.[0-9]+)*$' \
      | awk -F. '{ printf "%08d%08d%08d %s\n", $1, $2, $3, $0 }' | sort | tail -1 | cut -d' ' -f2)
  fi
  echo "$t"
}

# fetch a release into $TMP/<name>/ai-rules (+ README.md when available); prints the ai-rules path
fetch_release() { # version name
  local v=$1 dest="$TMP/$2" root
  mkdir -p "$dest"
  if [ -n "$SOURCE" ]; then
    if [ -d "$SOURCE" ]; then
      root="$SOURCE"; [ -d "$root/ai-rules" ] || die "--source $SOURCE has no ai-rules/ folder"
      cp -R "$root/ai-rules" "$dest/ai-rules"; [ -f "$root/README.md" ] && cp "$root/README.md" "$dest/"
    else
      tar -xzf "$SOURCE" -C "$dest" 2>/dev/null || die "cannot unpack $SOURCE"
    fi
  else
    if command -v curl >/dev/null 2>&1 && \
       curl -fsSL --max-time 120 "https://codeload.github.com/$AI_RULES_REPO/tar.gz/refs/tags/v$v" -o "$TMP/$2.tgz" 2>/dev/null; then
      tar -xzf "$TMP/$2.tgz" -C "$dest" || die "cannot unpack the v$v archive"
    elif command -v git >/dev/null 2>&1 && \
       GIT_TERMINAL_PROMPT=0 git clone -q --depth 1 --branch "v$v" "https://github.com/$AI_RULES_REPO.git" "$dest/repo" 2>/dev/null; then
      :
    else
      die "cannot download v$v from github.com/$AI_RULES_REPO (offline? use --source)"
    fi
  fi
  root=$(find "$dest" -maxdepth 3 -type f -path '*/ai-rules/AGENTS.md' | head -1)
  [ -n "$root" ] || die "the v$v download has no ai-rules/AGENTS.md"
  dirname "$root"
}

changelog() { # readme from to — the README changelog lines for versions in (from, to]
  [ -f "$1" ] || return 0
  sed -n '/^## Changelog/,/^## /p' "$1" | grep -E '^- \*\*v[0-9]' | while IFS= read -r line; do
    v=$(echo "$line" | sed -E 's/^- \*\*v([0-9.]+)\*\*.*/\1/')
    if version_lt "$2" "$v" && ! version_lt "$3" "$v"; then echo "$line"; fi
  done
}

CUR=$(rules_version ai-rules)
[ -n "$CUR" ] || die "cannot read the version line in ai-rules/AGENTS.md"

# --- check ---------------------------------------------------------------------
if [ "$MODE" = check ]; then
  L=$(latest_release)
  [ -n "$L" ] || die "cannot reach github.com/$AI_RULES_REPO"
  if version_lt "$CUR" "$L"; then say "UPDATE  ai-rules v$CUR installed, v$L available — bash ai-rules/tools/update.sh"
  else say "OK      ai-rules v$CUR is the latest release"; fi
  exit 0
fi

# --- rollback ------------------------------------------------------------------
if [ "$MODE" = rollback ]; then
  # newest backup by its timestamp suffix (YYYYMMDD-HHMMSS), not by version
  last=$(for d in "$BACKUPS"/ai-rules-v*; do [ -d "$d" ] && echo "${d: -15} $d"; done | sort | tail -1 | cut -d' ' -f2-)
  [ -n "$last" ] || die "no backup in $BACKUPS/"
  say "Rollback: ai-rules v$CUR -> $(rules_version "$last") (from $last)"
  if [ "$YES" -ne 1 ]; then say "Plan only. Re-run with --yes after the owner approves."; exit 3; fi
  mv ai-rules "$TMP/ai-rules.current" || die "cannot move ai-rules/"
  mv "$last" ai-rules || { mv "$TMP/ai-rules.current" ai-rules; die "rollback failed; nothing changed"; }
  say "Done: ai-rules is v$(rules_version ai-rules) again. The rolled-back v$CUR folder was discarded."
  exit 0
fi

# --- update / repair -----------------------------------------------------------
if [ "$MODE" = repair ]; then
  TARGET=$CUR
elif [ -z "$TARGET" ] && [ -n "$SOURCE" ]; then
  NEW=$(fetch_release source new) || exit 1
  TARGET=$(rules_version "$NEW")
elif [ -z "$TARGET" ]; then
  TARGET=$(latest_release)
  [ -n "$TARGET" ] || die "cannot find the latest release of github.com/$AI_RULES_REPO (offline? use --to and --source)"
fi

if [ "$MODE" = update ] && [ "$TARGET" = "$CUR" ] && [ "$FORCE" -ne 1 ]; then
  say "Nothing to do: ai-rules v$CUR is already installed (use --repair to restore edited files)."
  exit 0
fi
if version_lt "$TARGET" "$CUR" && [ "$FORCE" -ne 1 ]; then
  die "v$TARGET is older than the installed v$CUR; a downgrade needs --force (or use --rollback)"
fi
if [ "$(major "$TARGET")" != "$(major "$CUR")" ] && [ "$ALLOW_MAJOR" -ne 1 ]; then
  die "v$CUR -> v$TARGET crosses a major version. Read the README section \"Upgrading\" for v$(major "$TARGET").x first, then re-run with --allow-major."
fi

[ -n "${NEW:-}" ] || NEW=$(fetch_release "$TARGET" new) || exit 1
[ "$(rules_version "$NEW")" = "$TARGET" ] || die "the downloaded folder says v$(rules_version "$NEW"), expected v$TARGET"
[ -f "$NEW/tools/check.sh" ] || die "the downloaded folder has no tools/check.sh"
bad=$(manifest_diff "$NEW")
[ -z "$bad" ] || die "the v$TARGET download does not match its own MANIFEST.sha256 (corrupted?): $(echo "$bad" | head -3 | tr '\n' ' ')"

# local edits in the installed folder (the rule says there must be none)
edits=""
if [ -f ai-rules/MANIFEST.sha256 ]; then
  edits=$(manifest_diff ai-rules)
elif [ "$MODE" = update ]; then
  OLD=$(fetch_release "$CUR" old 2>/dev/null) && \
    edits=$(diff -rq "$OLD" ai-rules 2>/dev/null | grep -vE '\.DS_Store|Thumbs\.db' \
      | sed -E "s#^Only in ai-rules[^:]*: #added:   #; s#^Only in $OLD[^:]*: #missing: #; s#^Files $OLD/([^ ]+) and .*#edited:  \1#")
fi

say "ai-rules: v$CUR -> v$TARGET$([ "$MODE" = repair ] && echo ' (repair)')"
say "Source:   ${SOURCE:-github.com/$AI_RULES_REPO, release v$TARGET}"
counts=$(diff -rq ai-rules "$NEW" 2>/dev/null | grep -vE '\.DS_Store|Thumbs\.db' | awk '/^Only in ai-rules/ {r++} /^Only in / && !/^Only in ai-rules/ {a++} /^Files / {c++} END {printf "%d changed, %d added, %d removed", c, a, r}')
say "Files:    $counts"
if [ -n "$edits" ]; then
  say "Local edits in ai-rules/ (they will be replaced; the old folder is kept in the backup):"
  echo "$edits" | sed 's/^/  /'
  if [ "$FORCE" -ne 1 ] && [ "$MODE" = update ]; then
    say "Move project-specific rules to dev-docs/ai/STANDING_RULES.md first, or re-run with --force."
    exit 1
  fi
fi
if [ "$MODE" = update ]; then
  log=$(changelog "$(dirname "$NEW")/README.md" "$CUR" "$TARGET")
  if [ -n "$log" ]; then say "Changes:"; echo "$log" | sed 's/^/  /'; fi
fi
stamp=$(date +%Y%m%d-%H%M%S)
BK="$BACKUPS/ai-rules-v$CUR-$stamp"
say "Backup:   $BK"

if [ "$YES" -ne 1 ]; then
  say "Plan only, nothing changed. After the owner approves, re-run with --yes."
  exit 3
fi

grep -qxF "/.artifacts/" .gitignore 2>/dev/null || say "WARN  root .gitignore does not ignore /.artifacts/ — add it (check.sh guard)"
mkdir -p "$BACKUPS" || die "cannot create $BACKUPS"
cp -R "$NEW" "$TMP/ai-rules.next" || die "cannot stage the new folder"
mv ai-rules "$BK" || die "cannot move ai-rules/ to $BK; nothing changed"
if ! mv "$TMP/ai-rules.next" ai-rules; then
  mv "$BK" ai-rules
  die "could not install v$TARGET; the old folder was put back"
fi
say "Done: ai-rules is now v$(rules_version ai-rules). Previous folder: $BK"
say "Undo: bash ai-rules/tools/update.sh --rollback --yes"
say ""
bash ai-rules/tools/check.sh guard integrity
say ""
say "Next: record the update in dev-docs/ai/CURRENT_STATE.md and read the changes above;"
say "      apply what they ask for (root files, PROJECT_CONFIG keys). Code is not touched by this update."
exit 0
