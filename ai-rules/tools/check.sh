#!/usr/bin/env bash
# =============================================================================
# ai-rules workspace checker (read-only: it never changes files, local branches
# or the working tree; `remote` only fetches, which updates origin/* refs)
#
# Usage (from the project root):
#   bash ai-rules/tools/check.sh            # all checks
#   bash ai-rules/tools/check.sh guard      # one or more of: guard | staged | secrets
#                                           #   | attribution | deliverables | freshness
#                                           #   | holds | remote | integrity | version
#   bash ai-rules/tools/check.sh selftest   # prove the checker fails where it must
#   REMOTE_FETCH=0 bash ai-rules/tools/check.sh remote   # offline: last fetch
#   CHECK_UPDATES=0 bash ai-rules/tools/check.sh         # no network for `version`
#
# Output lines start with PASS, WARN, FAIL or INFO. Exit code 1 if any FAIL,
# 2 for a usage error. Paste the summary into the closing report (testing/qa-gate.md).
# Docs: ai-rules/tools/README.md
# =============================================================================
set -u
# A GIT_DIR or GIT_WORK_TREE left in the environment would make every git call
# below look at the wrong repository and report PASS for the wrong reasons.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR
export LC_ALL=C

AI_RULES_REPO=${AI_RULES_REPO:-frandika06/docs-ai}
ALL_CHECKS="guard staged secrets attribution deliverables freshness holds remote integrity version"

FAILS=0
WARNS=0
pass() { printf 'PASS  %s\n' "$*"; }
warn() { printf 'WARN  %s\n' "$*"; WARNS=$((WARNS + 1)); }
fail() { printf 'FAIL  %s\n' "$*"; FAILS=$((FAILS + 1)); }
info() { printf 'INFO  %s\n' "$*"; }

if [ "${1:-}" = "selftest" ]; then
  exec bash "$(dirname "$0")/selftest.sh"
fi

if [ ! -d ai-rules ]; then
  echo "Run this from the project root (the folder that contains ai-rules/)." >&2
  exit 2
fi

DOC_DIRS="ai-rules planning dev-docs prod-docs reports revamp referensi-data old_apps backup .artifacts .private"
DOC_RE='^(ai-rules|planning|dev-docs|prod-docs|reports|revamp|referensi-data|old_apps|backup|\.artifacts|\.private)/|^(AGENTS|CLAUDE|GEMINI)\.md$'
CONFIG=dev-docs/ai/PROJECT_CONFIG.md

# Folders listed in PROJECT_CONFIG (CODE_FOLDERS, EXTRA_CODE_FOLDERS), e.g. "CODE_FOLDERS: [api, web]"
config_folders() {
  [ -f "$CONFIG" ] || return 0
  grep -E '^[[:space:]]*(EXTRA_)?CODE_FOLDERS:' "$CONFIG" 2>/dev/null \
    | sed -e 's/#.*//' -e 's/^[^:]*://' -e 's/[][",'"'"']/ /g' \
    | tr ' ' '\n' | sed -e 's#/*$##' | grep -vE '^$|^\{' || true
}

# Code repos: the configured folders plus the conventional ones, if they contain .git
code_repos() {
  {
    config_folders
    echo apps; echo backend; echo frontend; echo mobile
    if [ -d sites ]; then for r in sites/*; do echo "$r"; done; fi
  } | awk '!seen[$0]++' | while read -r r; do
    [ -n "$r" ] && [ -e "$r/.git" ] && echo "$r"
  done
  return 0
}

mtime() { stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null || echo 0; }

sha256() { # prints the hex digest of a file
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | awk '{print $1}'
  else openssl dgst -sha256 -r "$1" | awk '{print $1}'
  fi
}

rules_version() { # version of an ai-rules folder (default: ./ai-rules)
  grep -m1 -E '^> \*\*Version:\*\*' "${1:-ai-rules}/AGENTS.md" 2>/dev/null | sed -E 's/.*Version:\*\*[[:space:]]*//; s/[[:space:]].*//'
}

# 0 if $1 < $2 (dotted numeric versions, an optional leading "v" ignored)
version_lt() {
  awk -v a="${1#v}" -v b="${2#v}" 'BEGIN {
    na = split(a, x, "."); nb = split(b, y, "."); n = (na > nb ? na : nb)
    for (i = 1; i <= n; i++) { if ((x[i] + 0) < (y[i] + 0)) exit 0; if ((x[i] + 0) > (y[i] + 0)) exit 1 }
    exit 1 }'
}

# Commits that exist locally but on no remote; with no remote at all: the last 20.
unpushed_range() { # repo -> prints rev-list arguments
  if [ -n "$(git -C "$1" remote 2>/dev/null)" ]; then
    echo "--branches --not --remotes"
  else
    echo "--branches --max-count=20"
  fi
}

# --- guard: workspace placement (workflow/08-workspace-guard.md) -------------
check_guard() {
  echo "== guard"
  if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    fail "project root is inside a git repo: $(git rev-parse --show-toplevel) — stop and tell the owner"
  else
    pass "project root is not a git repo"
  fi

  if [ -f .gitignore ]; then
    missing=""
    for p in /ai-rules/ /planning/ /dev-docs/ /prod-docs/ /reports/ /revamp/ /referensi-data/ /old_apps/ /backup/ /.artifacts/ /.private/; do
      grep -qxF "$p" .gitignore || missing="$missing $p"
    done
    # A later "!" line re-includes what an earlier line ignored.
    reinc=$(grep -nE '^[[:space:]]*!/?(ai-rules|planning|dev-docs|prod-docs|reports|revamp|referensi-data|old_apps|backup|\.artifacts|\.private)(/|$)' .gitignore || true)
    if [ -n "$missing" ]; then
      fail "root .gitignore is missing:$missing (add them from project-root-templates/gitignore.template)"
    elif [ -n "$reinc" ]; then
      fail "root .gitignore re-includes an output folder: $(echo "$reinc" | tr '\n' ' ')"
    else
      pass "root .gitignore covers ai-rules/ and all output folders"
    fi
  else
    fail "root .gitignore does not exist (create it from project-root-templates/gitignore.template)"
  fi

  repos=$(code_repos)
  [ -z "$repos" ] && info "no code repos found (server-ops or docs-only project, or repos not cloned yet)"
  for want in $(config_folders); do
    [ -d "$want" ] && [ ! -e "$want/.git" ] && warn "$want is listed in CODE_FOLDERS but is not a git repo"
  done
  # git repos the checker would otherwise skip silently
  for g in $(find . -mindepth 2 -maxdepth 3 -name .git \( -type d -o -type f \) 2>/dev/null \
      | grep -vE '^\./(ai-rules|\.artifacts|old_apps|referensi-data|backup|revamp)/|/node_modules/|/vendor/' | sed -e 's#^\./##' -e 's#/\.git$##'); do
    echo "$repos" | grep -qxF "$g" || warn "$g is a git repo that is not in CODE_FOLDERS/EXTRA_CODE_FOLDERS — add it to $CONFIG so every check covers it"
  done
  for repo in $repos; do
    for d in $DOC_DIRS; do
      [ -e "$repo/$d" ] && fail "$repo/$d is inside a code repo — move it to the project root (ask the owner first)"
    done
    tracked=$(git -C "$repo" ls-files 2>/dev/null | grep -E "$DOC_RE" | head -3)
    if [ -n "$tracked" ]; then
      fail "$repo tracks documentation files, e.g.: $(echo "$tracked" | tr '\n' ' ')"
    fi
    if [ -f "$repo/.gitignore" ] && grep -qxF "/ai-rules/" "$repo/.gitignore"; then
      pass "$repo/.gitignore has the ai-rules safety block"
    else
      warn "$repo/.gitignore lacks the block from project-root-templates/code-repo-gitignore.template"
    fi
  done
}

# --- staged: what is about to be committed, and where (workflow/02 §4, workflow/01 §2) --
ENV_RE='(^|/)\.env($|\.)'
ENV_OK_RE='\.(example|sample|template|dist)$'
KEYFILE_RE='(^|/)(id_rsa|id_dsa|id_ecdsa|id_ed25519)$|\.(p12|pfx|jks|keystore|key)$|(^|/)(credentials|service-account[^/]*)\.json$|(^|/)\.(npmrc|pypirc|netrc|pgpass)$|(^|/)\.htpasswd$'
DUMP_RE='\.(pem|sql|sqlite|sqlite3|db|dump|bak)(\.gz|\.zip|\.zst)?$'
check_staged() {
  echo "== staged"
  for repo in $(code_repos); do
    names=$(git -C "$repo" diff --cached --name-only --diff-filter=ACMR 2>/dev/null || true)
    bad=$(echo "$names" | grep -E "$DOC_RE" || true)
    envs=$(echo "$names" | grep -E "$ENV_RE" | grep -vE "$ENV_OK_RE" || true)
    keys=$(echo "$names" | grep -E "$KEYFILE_RE" || true)
    dumps=$(echo "$names" | grep -E "$DUMP_RE" || true)
    clean=1
    [ -n "$bad" ] && { fail "$repo has staged documentation files: $(echo "$bad" | tr '\n' ' ')"; clean=0; }
    [ -n "$envs" ] && { fail "$repo has staged environment files: $(echo "$envs" | tr '\n' ' ')(only .env.example and similar templates belong in git)"; clean=0; }
    [ -n "$keys" ] && { fail "$repo has staged key or credential files: $(echo "$keys" | tr '\n' ' ')"; clean=0; }
    [ -n "$dumps" ] && { warn "$repo has staged certificate, database or dump files: $(echo "$dumps" | tr '\n' ' ')— confirm they hold no real data or private keys"; clean=0; }

    # where the commit would land (workflow/01-git-branching.md §2)
    if [ -n "$(git -C "$repo" diff --cached --name-only 2>/dev/null)" ]; then
      cur=$(git -C "$repo" symbolic-ref --quiet --short HEAD 2>/dev/null || true)
      gd=$(git -C "$repo" rev-parse --git-dir 2>/dev/null)
      case "$gd" in /*) ;; *) gd="$repo/$gd" ;; esac
      if [ -z "$cur" ]; then
        fail "$repo: changes are staged on a detached HEAD (no branch) — check out dev before committing"; clean=0
      elif [ "$cur" = "main" ] || [ "$cur" = "master" ]; then
        if [ -f "$gd/MERGE_HEAD" ]; then
          info "$repo: merge in progress on $cur (release SOP)"
        else
          fail "$repo: changes are staged on $cur — never commit on $cur directly; commit on dev (or hotfix/* when the owner asked)"; clean=0
        fi
      fi
    fi
    [ "$clean" -eq 1 ] && pass "$repo: nothing staged that must not be committed"
  done
}

# --- secrets: uncommitted changes and commits that are not pushed yet ---------
Q="[\"']"
SECRET_RE="(AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{60,}|glpat-[A-Za-z0-9_-]{20}|xox[abprs]-[A-Za-z0-9-]{10,}|sk-[A-Za-z0-9_-]{20,}|sk_live_[A-Za-z0-9]{20,}|AIza[0-9A-Za-z_-]{35}|(password|passwd|pwd|secret|api_?key|access_?key|auth_?token|token|client_secret)${Q}?[[:space:]]*(=>|:|=)[[:space:]]*${Q}[^\"'[:space:]]{8,}${Q}|[A-Z0-9_]*(PASSWORD|PASSWD|SECRET|API_KEY|ACCESS_KEY|TOKEN)[A-Z0-9_]*=[^[:space:]\"'\$<{]{8,})"
# values that are clearly not secrets: env lookups, templates, placeholders
PLACEHOLDER_RE='\$\{|\{\{|env\(|getenv|process\.env|os\.environ|<[a-z_-]+>|changeme|change_me|your[_-]|example|placeholder|xxxx|\*\*\*\*|dummy|redacted'
scan_added_lines() { # stdin: a diff; prints the number of suspicious added lines
  grep -E '^\+' | grep -v '^+++' | grep -Ei -- "$SECRET_RE" | grep -viE -- "$PLACEHOLDER_RE" | wc -l | tr -d ' '
}
check_secrets() {
  echo "== secrets"
  for repo in $(code_repos); do
    if command -v gitleaks >/dev/null 2>&1; then
      if (cd "$repo" && gitleaks protect --staged --no-banner >/dev/null 2>&1); then
        pass "$repo: gitleaks found no secrets in staged changes"
      else
        fail "$repo: gitleaks reported secrets in staged changes (run: cd $repo && gitleaks protect --staged -v)"
      fi
    fi
    hits=$( { git -C "$repo" diff --cached; git -C "$repo" diff; } 2>/dev/null | scan_added_lines)
    if [ "$hits" -gt 0 ]; then
      fail "$repo: $hits added line(s) in uncommitted changes look like secrets — review the diff; never print the values"
    else
      pass "$repo: no secret patterns in uncommitted changes"
    fi
    if [ -n "$(git -C "$repo" remote 2>/dev/null)" ] && git -C "$repo" rev-parse --verify --quiet HEAD >/dev/null; then
      # shellcheck disable=SC2046
      hits=$(git -C "$repo" log -p --no-color --format= $(unpushed_range "$repo") 2>/dev/null | scan_added_lines)
      if [ "$hits" -gt 0 ]; then
        fail "$repo: $hits added line(s) in commits not pushed yet look like secrets — do not push; tell the owner (the commit must be rewritten and the secret rotated)"
      else
        pass "$repo: no secret patterns in commits not pushed yet"
      fi
    fi
  done
}

# --- attribution: no AI credit in commit messages (AGENTS.md §2.2 rule 5) -----
ATTR_RE='co-authored-by:.*(claude|anthropic|openai|chatgpt|gpt-|copilot|codex|gemini|bard|cursor|windsurf|codeium|devin|aider|cline|opencode|amazon q|codewhisperer|tabnine|[^a-z]ai[^a-z]|noreply@(anthropic|openai)[.]com)|generated (with|by) .*(claude|chatgpt|copilot|codex|gemini|cursor|windsurf|[^a-z]ai[^a-z]|aider|devin)|🤖'
check_attribution() {
  echo "== attribution"
  for repo in $(code_repos); do
    git -C "$repo" rev-parse --verify --quiet HEAD >/dev/null || { info "$repo: no commits yet"; continue; }
    # shellcheck disable=SC2046
    bad=$(git -C "$repo" log --format='%h%x09%B%x1e' $(unpushed_range "$repo") 2>/dev/null \
      | awk -v RS='\036' -v re="$ATTR_RE" 'tolower($0) ~ re { split($0, a, "\t"); gsub(/^[[:space:]]+/, "", a[1]); print a[1] }' | tr '\n' ' ')
    if [ -n "$bad" ]; then
      fail "$repo: AI attribution in commit message(s) $bad— do not push; tell the owner (the messages must be rewritten)"
    else
      pass "$repo: no AI attribution in commits not pushed yet"
    fi
  done
}

# --- deliverables: no TODO-DATA in final outputs (workflow/05, qa-gate) ------
check_deliverables() {
  echo "== deliverables"
  final=""
  if [ -d reports ]; then
    final=$(grep -rl "TODO-DATA" reports 2>/dev/null | grep -Ev '/working/|/drafts?/' || true)
  fi
  if [ -n "$final" ]; then
    fail "TODO-DATA placeholder in final outputs: $(echo "$final" | head -5 | tr '\n' ' ')"
  else
    pass "no TODO-DATA placeholder in reports/"
  fi
  for repo in $(code_repos); do
    n=$(git -C "$repo" grep -l "TODO-DATA" 2>/dev/null | wc -l | tr -d ' ')
    if [ "$n" -gt 0 ]; then
      warn "$repo: $n file(s) contain TODO-DATA — allowed only in drafts, demo data and dev seeders; each must be listed in KNOWN_ISSUES.md; must be gone before release"
    fi
  done
}

# --- freshness: state docs keep up with commits (workflow/06) ----------------
check_freshness() {
  echo "== freshness"
  state=dev-docs/ai/CURRENT_STATE.md
  latest=0
  for repo in $(code_repos); do
    t=$(git -C "$repo" log -1 --format=%ct 2>/dev/null || echo 0)
    [ "$t" -gt "$latest" ] && latest=$t
    h=$(git -C "$repo" log -1 --format=%h 2>/dev/null || true)
    if [ -n "$h" ]; then
      if [ -d dev-docs/ai/commit-logs ] && grep -rqs "$h" dev-docs/ai/commit-logs; then
        pass "$repo: latest commit $h is in dev-docs/ai/commit-logs/"
      else
        warn "$repo: latest commit $h is not in dev-docs/ai/commit-logs/ (T1 documentation)"
      fi
    fi
  done
  if [ -f "$state" ]; then
    m=$(mtime "$state")
    if [ "$latest" -gt 0 ] && [ "$m" -lt "$latest" ]; then
      warn "$state is older than the latest commit — update it (T1)"
    else
      pass "$state is up to date with the latest commit"
    fi
  else
    warn "$state does not exist (create it from dev-docs-ai-templates/CURRENT_STATE-template.md)"
  fi
  # size limits: CURRENT_STATE <= 150 lines (workflow/06 §4); TASKS / KNOWN_ISSUES: heuristic 400
  for spec in dev-docs/ai/CURRENT_STATE.md:150 dev-docs/ai/TASKS.md:400 dev-docs/ai/KNOWN_ISSUES.md:400; do
    f=${spec%%:*}; max=${spec##*:}
    if [ -f "$f" ]; then
      n=$(wc -l < "$f" | tr -d ' ')
      [ "$n" -gt "$max" ] && warn "$f has $n lines (limit $max) — archive per workflow/06-documentation-sync.md"
    fi
  done
  return 0
}

# --- holds: plans waiting for someone (workflow/07 §5) -----------------------
check_holds() {
  echo "== holds"
  if [ -d planning/features ]; then
    holds=$(grep -l "On hold" planning/features/*.md 2>/dev/null || true)
    if [ -n "$holds" ]; then
      for f in $holds; do
        info "on hold: $f — $(grep -m1 -o 'On hold[^|]*' "$f")"
      done
    else
      pass "no plans on hold"
    fi
  else
    info "planning/features/ does not exist yet"
  fi
}

# --- remote: local branches vs their remote (workflow/01-git-branching.md §3.1) --
# Fetches first (only origin/* refs move; local branches and files never do).
# Behind = WARN (fast-forward before the first change), diverged = FAIL (ask the
# owner), upstream deleted = WARN, ahead only = INFO (unpushed commits).
remote_state() { # repo branch label how-to-fast-forward
  r=$1; b=$2; label=$3; ff=$4
  rem=$(git -C "$r" config "branch.$b.remote" 2>/dev/null || true)
  mrg=$(git -C "$r" config "branch.$b.merge" 2>/dev/null || true)
  if [ -z "$rem" ] || [ -z "$mrg" ]; then
    info "$label: no upstream"
    return 0
  fi
  up="$rem/${mrg#refs/heads/}"
  [ "$ff" = "fetch" ] && ff="git fetch $rem $b:$b"
  if ! git -C "$r" rev-parse --verify --quiet "refs/remotes/$up" >/dev/null; then
    warn "$label: upstream $up is gone (remote branch deleted); ask the owner which branch to use"
    return 0
  fi
  if ! counts=$(git -C "$r" rev-list --left-right --count "refs/heads/$b...refs/remotes/$up" 2>/dev/null) || [ -z "$counts" ]; then
    warn "$label: could not compare with $up (no common history?); ask the owner"
    return 0
  fi
  ahead=$(echo "$counts" | awk '{print $1}')
  behind=$(echo "$counts" | awk '{print $2}')
  if [ "$ahead" -gt 0 ] && [ "$behind" -gt 0 ]; then
    fail "$label: diverged from $up (ahead $ahead, behind $behind); stop and ask the owner"
  elif [ "$behind" -gt 0 ]; then
    warn "$label: behind $up by $behind commit(s); fast-forward before the first change ($ff)"
  elif [ "$ahead" -gt 0 ]; then
    info "$label: ahead of $up by $ahead commit(s) (not pushed yet)"
  else
    pass "$label: up to date with $up"
  fi
}

check_remote() {
  echo "== remote"
  repos=$(code_repos)
  if [ -z "$repos" ]; then
    info "no code repos"
    return 0
  fi
  for r in $repos; do
    if ! git -C "$r" rev-parse --verify --quiet HEAD >/dev/null; then
      info "$r: no commits yet"
      continue
    fi
    cur=$(git -C "$r" symbolic-ref --quiet --short HEAD 2>/dev/null || true)
    if [ "${REMOTE_FETCH:-1}" != "0" ]; then
      for rem in $(git -C "$r" remote 2>/dev/null); do
        if ! GIT_TERMINAL_PROMPT=0 GIT_SSH_COMMAND="${GIT_SSH_COMMAND:-ssh -o BatchMode=yes -o ConnectTimeout=10}" \
          git -C "$r" fetch --quiet --prune "$rem" 2>/dev/null; then
          warn "$r: fetch from $rem failed (offline or no access); using the last fetch"
        fi
      done
    fi
    if [ -z "$cur" ]; then
      warn "$r: detached HEAD (no branch checked out); check out dev before working"
    else
      remote_state "$r" "$cur" "$r ($cur)" "git pull --ff-only"
    fi
    # long-lived branches that are not checked out: fast-forward with `git fetch {remote} main:main`
    for b in main master; do
      [ "$b" = "$cur" ] && continue
      git -C "$r" rev-parse --verify --quiet "refs/heads/$b" >/dev/null || continue
      remote_state "$r" "$b" "$r ($b)" "fetch"
    done
  done
}

# --- integrity: ai-rules/ is unchanged since its release (AGENTS.md §0.3) -----
check_integrity() {
  echo "== integrity"
  man=ai-rules/MANIFEST.sha256
  if [ ! -f "$man" ]; then
    info "ai-rules/ has no MANIFEST.sha256 (versions before 2.6.0); integrity not checked"
    return 0
  fi
  changed=""; missing=""; n=0
  while read -r sum path; do
    [ -z "$path" ] && continue
    n=$((n + 1))
    if [ ! -f "ai-rules/$path" ]; then missing="$missing $path"
    elif [ "$(sha256 "ai-rules/$path")" != "$sum" ]; then changed="$changed $path"
    fi
  done < "$man"
  added=$(cd ai-rules && comm -13 \
    <(sed -E 's/^[0-9a-f]+[[:space:]]+\*?//' MANIFEST.sha256 | sort) \
    <(find . -type f ! -name MANIFEST.sha256 ! -name .DS_Store ! -name Thumbs.db | sed 's#^\./##' | sort) | tr '\n' ' ')
  [ -n "$changed" ] && fail "ai-rules/ was edited:$changed — restore with tools/update.sh --repair; project rules belong in STANDING_RULES.md"
  [ -n "$missing" ] && fail "ai-rules/ files are missing:$missing — restore with tools/update.sh --repair"
  [ -n "$added" ] && fail "ai-rules/ has files that are not part of the release: $added— move them to an output folder"
  [ -z "$changed$missing$added" ] && pass "ai-rules/ matches its release ($n files, v$(rules_version))"
}

# --- version: is a newer ai-rules release available? -------------------------
check_version() {
  echo "== version"
  cur=$(rules_version)
  if [ -z "$cur" ]; then
    warn "cannot read the version from ai-rules/AGENTS.md"
    return 0
  fi
  if [ "${CHECK_UPDATES:-1}" = "0" ] || ! command -v curl >/dev/null 2>&1; then
    info "ai-rules v$cur (update check skipped)"
    return 0
  fi
  latest=$(curl -fsS --max-time 6 "https://api.github.com/repos/$AI_RULES_REPO/releases/latest" 2>/dev/null \
    | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name"[[:space:]]*:[[:space:]]*"v?([^"]+)".*/\1/')
  if [ -z "$latest" ]; then
    info "ai-rules v$cur (could not reach GitHub to look for updates)"
  elif version_lt "$cur" "$latest"; then
    warn "ai-rules v$cur is installed; v$latest is available — ask the owner, then: bash ai-rules/tools/update.sh"
  else
    pass "ai-rules v$cur is the latest release"
  fi
}

run() {
  case "$1" in
    guard) check_guard ;;
    staged) check_staged ;;
    secrets) check_secrets ;;
    attribution) check_attribution ;;
    deliverables) check_deliverables ;;
    freshness) check_freshness ;;
    holds) check_holds ;;
    remote) check_remote ;;
    integrity) check_integrity ;;
    version) check_version ;;
    *) echo "Unknown check: $1 ($(echo $ALL_CHECKS | sed 's/ / | /g') | selftest)" >&2; exit 2 ;;
  esac
}

if [ $# -eq 0 ]; then
  for c in $ALL_CHECKS; do run "$c"; done
else
  for c in "$@"; do run "$c"; done
fi

echo "== summary: $FAILS fail, $WARNS warn"
[ "$FAILS" -eq 0 ]
