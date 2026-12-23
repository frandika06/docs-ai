#!/usr/bin/env bash
# =============================================================================
# Self-test for check.sh and update.sh: builds throw-away workspaces in a temp
# folder and asserts that every check FAILs (or WARNs) on the cases it exists
# for, and stays quiet on the cases that are fine. Nothing outside the temp
# folder is touched; no network is used.
#
#   bash ai-rules/tools/check.sh selftest      # or: bash ai-rules/tools/selftest.sh
#   SELFTEST_VERBOSE=1 ...                     # print the checker output of failed cases
#
# Exit 0 when every case behaves as expected, 1 otherwise.
# =============================================================================
set -u
export LC_ALL=C
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE

TOOLS=$(cd "$(dirname "$0")" && pwd)
RULES=$(cd "$TOOLS/.." && pwd)
TMP=$(mktemp -d 2>/dev/null || mktemp -d -t ai-rules-selftest)
trap 'rm -rf "$TMP"' EXIT

# isolated git identity and config (no global hooks, signing or templates)
export HOME="$TMP/home" XDG_CONFIG_HOME="$TMP/home/.config" GIT_CONFIG_NOSYSTEM=1
mkdir -p "$HOME"
git config --global user.name "Selftest"
git config --global user.email "selftest@example.invalid"
git config --global commit.gpgsign false
git config --global tag.gpgsign false
git config --global init.defaultBranch dev
git config --global advice.detachedHead false
export CHECK_UPDATES=0 GIT_TERMINAL_PROMPT=0

OK=0; BAD=0; N=0

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | awk '{print $1}'
  else openssl dgst -sha256 -r "$1" | awk '{print $1}'
  fi
}
write_manifest() { # dir
  (cd "$1" && find . -type f ! -name MANIFEST.sha256 ! -name .DS_Store ! -name Thumbs.db | sed 's#^\./##' | sort \
    | while read -r f; do printf '%s  %s\n' "$(sha256 "$f")" "$f"; done > MANIFEST.sha256)
}
set_version() { # dir version
  for f in "$1/AGENTS.md" "$1/README.md"; do
    [ -f "$f" ] && sed -E "s/^(> \*\*Version:\*\*[[:space:]]*)[0-9.]+/\1$2/" "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  done
  write_manifest "$1"
}

# the rulebook under test, with a fresh manifest (the shipped one may be stale in a fork)
BASE="$TMP/base-rules"; cp -R "$RULES" "$BASE"; rm -f "$BASE/MANIFEST.sha256"; write_manifest "$BASE"

# a clean, conforming workspace: root (not a repo) + ai-rules/ + apps/ repo on dev
new_ws() {
  N=$((N + 1)); WS="$TMP/ws$N"
  mkdir -p "$WS/dev-docs/ai/commit-logs" "$WS/reports"
  cp -R "$BASE" "$WS/ai-rules"
  cp "$RULES/project-root-templates/gitignore.template" "$WS/.gitignore"
  printf 'CODE_FOLDERS: [apps]            # monolith\nEXTRA_CODE_FOLDERS: []\n' > "$WS/dev-docs/ai/PROJECT_CONFIG.md"
  mkdir "$WS/apps"
  git -C "$WS/apps" init -q
  cp "$RULES/project-root-templates/code-repo-gitignore.template" "$WS/apps/.gitignore"
  echo "app" > "$WS/apps/app.txt"
  git -C "$WS/apps" add -A && git -C "$WS/apps" commit -q -m "chore: init"
  h=$(git -C "$WS/apps" log -1 --format=%h)
  echo "| $h | apps | init |" > "$WS/dev-docs/ai/commit-logs/2026-01-01.md"
  echo "# state" > "$WS/dev-docs/ai/CURRENT_STATE.md"
}

# origin for apps/: a bare repo, dev and main pushed
with_origin() {
  git init -q --bare "$WS/origin.git"
  git -C "$WS/apps" remote add origin "$WS/origin.git"
  git -C "$WS/apps" push -q -u origin dev 2>/dev/null
  git -C "$WS/apps" branch -q main dev
  git -C "$WS/apps" push -q -u origin main 2>/dev/null
}
# a second clone that pushes a commit to origin/<branch>
push_from_elsewhere() { # branch
  git clone -q -b "$1" "$WS/origin.git" "$WS/other$N" 2>/dev/null
  echo "remote change" >> "$WS/other$N/app.txt"
  git -C "$WS/other$N" commit -qam "feat: remote change"
  git -C "$WS/other$N" push -q origin "$1" 2>/dev/null
}

# expect <fail|warn|pass> "<description>" "<regex on the output>" <checks...>
expect() {
  want=$1; desc=$2; re=$3; shift 3
  out=$(cd "$WS" && bash ai-rules/tools/check.sh "$@" 2>&1); rc=$?
  case "$want" in
    fail) [ "$rc" -eq 1 ] && echo "$out" | grep -E '^FAIL' | grep -qE -- "$re"; ok=$? ;;
    warn) [ "$rc" -eq 0 ] && echo "$out" | grep -E '^WARN' | grep -qE -- "$re"; ok=$? ;;
    pass) [ "$rc" -eq 0 ] && ! echo "$out" | grep -qE '^(FAIL|WARN)'; ok=$? ;;
  esac
  if [ "$ok" -eq 0 ]; then
    OK=$((OK + 1)); printf 'ok    %-5s %s\n' "$want" "$desc"
  else
    BAD=$((BAD + 1)); printf 'WRONG %-5s %s (exit %s)\n' "$want" "$desc" "$rc"
    [ "${SELFTEST_VERBOSE:-0}" = 1 ] && echo "$out" | sed 's/^/      | /'
  fi
}

# expect_cmd <exit code> "<description>" "<regex on the output>" <command...> (run in $WS)
expect_cmd() {
  want=$1; desc=$2; re=$3; shift 3
  out=$(cd "$WS" && "$@" 2>&1); rc=$?
  if [ "$rc" -eq "$want" ] && echo "$out" | grep -qE -- "$re"; then
    OK=$((OK + 1)); printf 'ok    exit%s %s\n' "$want" "$desc"
  else
    BAD=$((BAD + 1)); printf 'WRONG exit%s %s (got exit %s)\n' "$want" "$desc" "$rc"
    [ "${SELFTEST_VERBOSE:-0}" = 1 ] && echo "$out" | sed 's/^/      | /'
  fi
}

echo "== baseline"
new_ws; expect pass "clean workspace passes every offline check" "" guard staged secrets attribution deliverables freshness integrity

echo "== guard"
new_ws; git -C "$WS" init -q
expect fail "project root is a git repo" "root is inside a git repo" guard
new_ws; grep -vxF "/dev-docs/" "$WS/.gitignore" > "$WS/g" && mv "$WS/g" "$WS/.gitignore"
expect fail "root .gitignore misses /dev-docs/" "missing: /dev-docs/" guard
new_ws; echo '!/reports/' >> "$WS/.gitignore"
expect fail "root .gitignore re-includes /reports/ with !" "re-includes" guard
new_ws; rm "$WS/.gitignore"
expect fail "root .gitignore does not exist" "does not exist" guard
new_ws; mkdir "$WS/apps/dev-docs"
expect fail "dev-docs/ inside the code repo" "apps/dev-docs is inside a code repo" guard
new_ws; echo x > "$WS/apps/AGENTS.md"; git -C "$WS/apps" add -f AGENTS.md; git -C "$WS/apps" commit -qm "docs"
expect fail "code repo tracks AGENTS.md" "tracks documentation" guard
new_ws; mkdir "$WS/api"; git -C "$WS/api" init -q
expect warn "git repo outside CODE_FOLDERS is reported, not skipped" "api is a git repo that is not in CODE_FOLDERS" guard
new_ws; GIT_DIR="$WS/apps/.git"; export GIT_DIR
expect pass "a stray GIT_DIR in the environment does not fool the root check" "" guard
unset GIT_DIR

echo "== staged"
new_ws; echo "APP_KEY=base64:abc" > "$WS/apps/.env"; git -C "$WS/apps" add -f .env
expect fail "staged .env" "environment files: .env" staged
new_ws; mkdir -p "$WS/apps/config"; echo x > "$WS/apps/config/.env.production"; git -C "$WS/apps" add -f config/.env.production
expect fail "staged nested .env.production" "config/.env.production" staged
new_ws; echo "A=" > "$WS/apps/.env.example"; echo "A=" > "$WS/apps/.env.production.example"; git -C "$WS/apps" add -f .env.example .env.production.example
expect pass ".env.example and .env.production.example are allowed" "" staged
new_ws; echo k > "$WS/apps/id_ed25519"; git -C "$WS/apps" add -f id_ed25519
expect fail "staged SSH private key file" "key or credential files: id_ed25519" staged
new_ws; echo "{}" > "$WS/apps/credentials.json"; git -C "$WS/apps" add -f credentials.json
expect fail "staged credentials.json" "credentials.json" staged
new_ws; echo "insert" > "$WS/apps/backup.sql.gz"; git -C "$WS/apps" add -f backup.sql.gz
expect warn "staged database dump" "dump files: backup.sql.gz" staged
new_ws; echo x > "$WS/apps/dev-docs.md"; mkdir -p "$WS/apps/reports"; echo r > "$WS/apps/reports/r.md"; git -C "$WS/apps" add -f reports/r.md
expect fail "staged reports/ file" "documentation files: reports/r.md" staged
new_ws; git -C "$WS/apps" checkout -q -b main; echo y >> "$WS/apps/app.txt"; git -C "$WS/apps" add -f app.txt
expect fail "changes staged on main" "staged on main" staged
new_ws; git -C "$WS/apps" checkout -q -b master; echo y >> "$WS/apps/app.txt"; git -C "$WS/apps" add -f app.txt
expect fail "changes staged on master" "staged on master" staged
new_ws; git -C "$WS/apps" checkout -q --detach; echo y >> "$WS/apps/app.txt"; git -C "$WS/apps" add -f app.txt
expect fail "changes staged on a detached HEAD (empty branch name)" "detached HEAD" staged
new_ws; git -C "$WS/apps" checkout -q -b main; git -C "$WS/apps" checkout -q dev; echo d >> "$WS/apps/app.txt"; git -C "$WS/apps" commit -qam "feat: d"
git -C "$WS/apps" checkout -q main; echo m >> "$WS/apps/app.txt"; git -C "$WS/apps" commit -qam "fix: m"
git -C "$WS/apps" merge -q dev >/dev/null 2>&1
expect pass "conflict resolution during a release merge on main is allowed" "" staged
new_ws; mkdir "$WS/api"; git -C "$WS/api" init -q; echo k > "$WS/api/.env"; git -C "$WS/api" add -f .env
printf 'CODE_FOLDERS: [api]\n' > "$WS/dev-docs/ai/PROJECT_CONFIG.md"
expect fail "CODE_FOLDERS from PROJECT_CONFIG is honoured (api/)" "api has staged environment files" staged
new_ws; rm "$WS/dev-docs/ai/PROJECT_CONFIG.md"; echo k > "$WS/apps/.env"; git -C "$WS/apps" add -f .env
expect fail "without PROJECT_CONFIG the conventional apps/ is still checked" "apps has staged environment files" staged
new_ws; mkdir -p "$WS/sites/web"; git -C "$WS/sites/web" init -q; echo k > "$WS/sites/web/.env"; git -C "$WS/sites/web" add -f .env
expect fail "repos under sites/* are checked" "sites/web has staged environment files" staged

echo "== secrets"
new_ws; echo 'AWS_KEY = "AKIAIOSFODNN7EXAMPLQ"' > "$WS/apps/c.py"; git -C "$WS/apps" add -f c.py
expect fail "AWS access key in staged code" "look like secrets" secrets
new_ws; printf -- '-----BEGIN OPENSSH PRIVATE KEY-----\nabc\n' > "$WS/apps/k.txt"; git -C "$WS/apps" add -f k.txt
expect fail "private key block" "look like secrets" secrets
new_ws; echo "\$db = ['password' => 'Sup3rS3cretPw!'];" > "$WS/apps/db.php"; git -C "$WS/apps" add -f db.php
expect fail "quoted password in PHP array" "look like secrets" secrets
new_ws; echo "DB_PASSWORD=Sup3rS3cretPw" > "$WS/apps/docker.env.txt"; git -C "$WS/apps" add -f docker.env.txt
expect fail "unquoted KEY=value password" "look like secrets" secrets
new_ws; echo "name: ci" > "$WS/apps/ci.yml"; git -C "$WS/apps" add -f ci.yml; git -C "$WS/apps" commit -qm "ci"
echo 'token: "ghp_abcdefghijklmnopqrstuvwxyz0123456789"' >> "$WS/apps/ci.yml"
expect fail "GitHub token in an unstaged edit of a tracked file" "look like secrets" secrets
new_ws; printf "DB_PASSWORD=\${DB_PASSWORD}\npassword: \"{{ vault_db_password }}\"\n'password' => env('DB_PASSWORD'),\n" > "$WS/apps/cfg.txt"; git -C "$WS/apps" add -f cfg.txt
expect pass "env lookups and templates are not secrets" "" secrets
new_ws; with_origin; echo 'API_KEY="sk-abcdefghijklmnopqrstuvwxyz123456"' > "$WS/apps/s.js"; git -C "$WS/apps" add -f s.js; git -C "$WS/apps" commit -qm "feat: s"
expect fail "secret in a commit that is not pushed yet" "commits not pushed yet look like secrets" secrets

echo "== attribution"
new_ws; with_origin; echo z >> "$WS/apps/app.txt"; git -C "$WS/apps" commit -qam "feat: z

Co-Authored-By: Claude <noreply@anthropic.com>"
expect fail "Co-Authored-By an AI in an unpushed commit" "AI attribution" attribution
new_ws; with_origin; echo z >> "$WS/apps/app.txt"; git -C "$WS/apps" commit -qam "feat: z

Generated with Copilot"
expect fail "\"Generated with\" line" "AI attribution" attribution
new_ws; echo z >> "$WS/apps/app.txt"; git -C "$WS/apps" commit -qam "feat: z

Co-authored-by: Some AI <ai@example.com>"
expect fail "attribution in a repo without a remote" "AI attribution" attribution
new_ws; with_origin; echo z >> "$WS/apps/app.txt"; git -C "$WS/apps" commit -qam "feat: z

Co-authored-by: Sarah Dev <sarah@example.com>"
expect pass "a human co-author is fine" "" attribution
new_ws; with_origin; echo z >> "$WS/apps/app.txt"; git -C "$WS/apps" commit -qam "feat: email domain validation for the main form"
expect pass "words like \"domain\" or \"maintain\" are not AI attribution" "" attribution

echo "== deliverables / freshness"
new_ws; mkdir -p "$WS/reports/monthly"; echo "Total: TODO-DATA" > "$WS/reports/monthly/r.md"
expect fail "TODO-DATA in a final report" "TODO-DATA placeholder" deliverables
new_ws; mkdir -p "$WS/reports/working"; echo "TODO-DATA" > "$WS/reports/working/r.md"
expect pass "TODO-DATA in reports/working/ is allowed" "" deliverables
new_ws; echo n >> "$WS/apps/app.txt"; git -C "$WS/apps" commit -qam "feat: n"
expect warn "latest commit missing from the commit log" "not in dev-docs/ai/commit-logs" freshness

echo "== remote"
new_ws; with_origin
expect pass "up to date with origin" "" remote
new_ws; with_origin; push_from_elsewhere dev
expect warn "behind origin/dev" "behind origin/dev by 1" remote
new_ws; with_origin; push_from_elsewhere dev; echo l >> "$WS/apps/app.txt"; git -C "$WS/apps" commit -qam "feat: local"
expect fail "diverged from origin/dev" "diverged from origin/dev" remote
new_ws; with_origin; push_from_elsewhere main
expect warn "local main behind origin/main while on dev" "apps \\(main\\): behind" remote
new_ws; with_origin; git -C "$WS/origin.git" symbolic-ref HEAD refs/heads/main; git -C "$WS/apps" push -q origin --delete dev 2>/dev/null
expect warn "upstream branch deleted" "upstream origin/dev is gone" remote
new_ws; with_origin; git -C "$WS/apps" checkout -q --detach
expect warn "detached HEAD" "detached HEAD" remote

echo "== integrity"
new_ws; echo "- agents may push" >> "$WS/ai-rules/AGENTS.md"
expect fail "edited rule file" "ai-rules/ was edited: AGENTS.md" integrity
new_ws; rm "$WS/ai-rules/workflow/02-commits.md"
expect fail "deleted rule file" "files are missing: workflow/02-commits.md" integrity
new_ws; echo "x" > "$WS/ai-rules/notes.md"
expect fail "file added inside ai-rules/" "not part of the release: notes.md" integrity

echo "== update.sh"
REL="$TMP/release"; mkdir -p "$REL"
new_ws; CUR=$(grep -m1 '^> \*\*Version:\*\*' "$WS/ai-rules/AGENTS.md" | sed -E 's/.*:\*\*[[:space:]]*//')
NEXT=$(echo "$CUR" | awk -F. '{print $1"."$2"."($3+1)}'); MAJOR=$(echo "$CUR" | awk -F. '{print ($1+1)".0.0"}')
cp -R "$WS/ai-rules" "$REL/ai-rules"; echo "new rule" > "$REL/ai-rules/workflow/99-new.md"; set_version "$REL/ai-rules" "$NEXT"
printf '## Changelog\n\n- **v%s** — test release\n\n## End\n' "$NEXT" > "$REL/README.md"
expect_cmd 3 "plan only without --yes, nothing changed" "v$CUR -> v$NEXT" bash ai-rules/tools/update.sh --source "$REL"
expect_cmd 0 "folder still at v$CUR after the plan" "Version:\\*\\* $CUR" grep -m1 Version ai-rules/AGENTS.md
expect_cmd 0 "--yes installs v$NEXT and keeps a backup" "now v$NEXT" bash ai-rules/tools/update.sh --source "$REL" --yes
expect pass "updated folder passes the integrity check" "" integrity guard
expect_cmd 0 "backup of v$CUR exists" "ai-rules-v$CUR-" ls .artifacts/ai-rules-backup
expect_cmd 0 "--rollback --yes restores v$CUR" "is v$CUR again" bash ai-rules/tools/update.sh --rollback --yes
new_ws; echo "local tweak" >> "$WS/ai-rules/AGENTS.md"
expect_cmd 1 "local edits stop the update" "Local edits" bash ai-rules/tools/update.sh --source "$REL" --yes
expect_cmd 0 "--repair restores the installed version" "now v$CUR" bash ai-rules/tools/update.sh --repair --source "$WS/../ws1" --yes
expect pass "repaired folder passes the integrity check" "" integrity
new_ws; cp -R "$REL" "$TMP/major"; set_version "$TMP/major/ai-rules" "$MAJOR"
expect_cmd 1 "a major version needs --allow-major" "crosses a major version" bash ai-rules/tools/update.sh --source "$TMP/major" --yes
new_ws; cp -R "$REL" "$TMP/broken"; echo "tampered" >> "$TMP/broken/ai-rules/workflow/99-new.md"
expect_cmd 1 "a download that does not match its manifest is refused" "does not match its own MANIFEST" bash ai-rules/tools/update.sh --source "$TMP/broken" --yes
expect_cmd 0 "refused download left ai-rules/ untouched" "Version:\\*\\* $CUR" grep -m1 Version ai-rules/AGENTS.md

echo "== summary: $OK ok, $BAD wrong"
[ "$BAD" -eq 0 ]
