#!/usr/bin/env bash
# =============================================================================
# ai-rules workspace checker (read-only: it never changes files, local branches
# or the working tree; `remote` only fetches, which updates origin/* refs)
#
# Usage (from the project root):
#   bash ai-rules/tools/check.sh            # all checks
#   bash ai-rules/tools/check.sh guard      # one check: guard | staged | secrets
#                                           #   | deliverables | freshness | holds
#                                           #   | remote
#   REMOTE_FETCH=0 bash ai-rules/tools/check.sh remote   # offline: last fetch
#
# Output lines start with PASS, WARN, FAIL or INFO. Exit code 1 if any FAIL.
# Paste the summary into the closing report as evidence (testing/qa-gate.md).
# Docs: ai-rules/tools/README.md
# =============================================================================
set -u

FAILS=0
WARNS=0
pass() { printf 'PASS  %s\n' "$*"; }
warn() { printf 'WARN  %s\n' "$*"; WARNS=$((WARNS + 1)); }
fail() { printf 'FAIL  %s\n' "$*"; FAILS=$((FAILS + 1)); }
info() { printf 'INFO  %s\n' "$*"; }

if [ ! -d ai-rules ]; then
  echo "Run this from the project root (the folder that contains ai-rules/)." >&2
  exit 2
fi

DOC_DIRS="ai-rules planning dev-docs prod-docs reports revamp referensi-data old_apps backup .artifacts .private"
DOC_RE='^(ai-rules|planning|dev-docs|prod-docs|reports|revamp|referensi-data|old_apps|backup|\.artifacts|\.private)/|^(AGENTS|CLAUDE|GEMINI)\.md$'

# Code repos: apps backend frontend mobile sites/* that contain .git
code_repos() {
  for r in apps backend frontend mobile; do
    [ -e "$r/.git" ] && echo "$r"
  done
  if [ -d sites ]; then
    for r in sites/*; do
      [ -e "$r/.git" ] && echo "$r"
    done
  fi
  return 0
}

mtime() { stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null || echo 0; }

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
    if [ -n "$missing" ]; then
      fail "root .gitignore is missing:$missing (add them from project-root-templates/gitignore.template)"
    else
      pass "root .gitignore covers ai-rules/ and all output folders"
    fi
  else
    fail "root .gitignore does not exist (create it from project-root-templates/gitignore.template)"
  fi

  repos=$(code_repos)
  [ -z "$repos" ] && info "no code repos found (server-ops or docs-only project, or repos not cloned yet)"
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

# --- staged: nothing from the rulebook or docs is staged (workflow/02 §4) ----
check_staged() {
  echo "== staged"
  for repo in $(code_repos); do
    bad=$(git -C "$repo" diff --cached --name-only 2>/dev/null \
      | grep -E "$DOC_RE|(^|/)\.env($|\.)" | grep -v '\.env\.example$' || true)
    if [ -n "$bad" ]; then
      fail "$repo has staged files that must not be committed: $(echo "$bad" | tr '\n' ' ')"
    else
      pass "$repo: no documentation or .env files staged"
    fi
  done
}

# --- secrets: staged and unstaged changes in each code repo ------------------
SECRET_RE='(AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{36}|glpat-[A-Za-z0-9_-]{20}|xox[abprs]-[A-Za-z0-9-]{10,}|sk-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{35}|(password|passwd|secret|api_key|apikey|token)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][^"'"'"'[:space:]]{8,}["'"'"'])'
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
    hits=$( { git -C "$repo" diff --cached; git -C "$repo" diff; } 2>/dev/null \
      | grep -E '^\+' | grep -v '^+++' | grep -Ei "$SECRET_RE" | grep -v '\.env\.example' | wc -l | tr -d ' ')
    if [ "$hits" -gt 0 ]; then
      fail "$repo: $hits added line(s) look like secrets — review the diff; never print the values"
    else
      pass "$repo: no secret patterns in uncommitted changes"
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
  counts=$(git -C "$r" rev-list --left-right --count "refs/heads/$b...refs/remotes/$up" 2>/dev/null || echo "0 0")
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
      warn "$r: detached HEAD"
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

run() {
  case "$1" in
    guard) check_guard ;;
    staged) check_staged ;;
    secrets) check_secrets ;;
    deliverables) check_deliverables ;;
    freshness) check_freshness ;;
    holds) check_holds ;;
    remote) check_remote ;;
    *) echo "Unknown check: $1 (guard | staged | secrets | deliverables | freshness | holds | remote)" >&2; exit 2 ;;
  esac
}

if [ $# -eq 0 ]; then
  for c in guard staged secrets deliverables freshness holds remote; do run "$c"; done
else
  for c in "$@"; do run "$c"; done
fi

echo "== summary: $FAILS fail, $WARNS warn"
[ "$FAILS" -eq 0 ]
