#!/usr/bin/env bash
# Maintainers (and forks): regenerate ai-rules/MANIFEST.sha256 after editing the rulebook.
#   bash scripts/manifest.sh           # write the manifest
#   bash scripts/manifest.sh --verify  # exit 1 if the manifest is out of date (run before every release)
# check.sh `integrity` and update.sh compare installed files against this manifest.
set -eu
export LC_ALL=C
cd "$(dirname "$0")/../ai-rules"
sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  else shasum -a 256 "$1" | awk '{print $1}'; fi
}
new=$(find . -type f ! -name MANIFEST.sha256 ! -name .DS_Store ! -name Thumbs.db | sed 's#^\./##' | sort \
  | while read -r f; do printf '%s  %s\n' "$(sha256 "$f")" "$f"; done)
if [ "${1:-}" = "--verify" ]; then
  if [ "$new" = "$(cat MANIFEST.sha256 2>/dev/null)" ]; then echo "manifest up to date"; else
    echo "ai-rules/MANIFEST.sha256 is out of date: run bash scripts/manifest.sh" >&2; exit 1; fi
else
  printf '%s\n' "$new" > MANIFEST.sha256
  echo "wrote ai-rules/MANIFEST.sha256 ($(printf '%s\n' "$new" | wc -l | tr -d ' ') files)"
fi
