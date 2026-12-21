# tools/ — Workspace Checker

> **Type:** TOOL (read-only — agents run it, never edit it)
> **Read when:** at session start, before every commit, before saying a task is done, before a release.

`check.sh` turns the most-forgotten rules into one command. It only reads files and git state; it never changes anything.

```bash
bash ai-rules/tools/check.sh                 # all checks, from the project root
bash ai-rules/tools/check.sh guard staged    # selected checks
```

| Check | What it verifies | Rule |
|---|---|---|
| `guard` | root is not a git repo; root `.gitignore` covers `ai-rules/` and outputs; no rulebook/output folder inside or tracked by a code repo; code repo `.gitignore` has the safety block | `AGENTS.md` §1.3, `workflow/08-workspace-guard.md` |
| `staged` | no documentation folder, root entry file or `.env*` (except `.env.example`) is staged | `workflow/02-commits.md` §4 |
| `secrets` | added lines in uncommitted changes do not look like keys, tokens, private keys or passwords (uses `gitleaks` too when installed) | `security/part-a-credential-management.md` |
| `deliverables` | no `TODO-DATA` placeholder in `reports/` (except `working/`/`drafts/`); warns about placeholders left in code | `workflow/05-working-modes.md`, `testing/qa-gate.md` |
| `freshness` | latest commit of each repo is in the commit logs; `CURRENT_STATE.md` is newer than the latest commit; state files not oversized | `workflow/06-documentation-sync.md` |
| `holds` | lists plans `On hold` in `planning/features/` so they are not forgotten | `workflow/07-planning-gate.md` §5 |

## When to run

| Moment | Command | On FAIL |
|---|---|---|
| Session start | `check.sh guard freshness holds` | Fix `.gitignore` and stale docs yourself; for a root repo or misplaced folder, stop and report |
| Before every commit | `check.sh staged secrets` | Unstage the file / remove the secret, then re-run |
| Before saying "done" | `check.sh` | Part of the QA gate evidence |
| Before a release | `check.sh` | A FAIL blocks the release |

Output lines start with `PASS`, `WARN`, `FAIL` or `INFO`; exit code 1 means at least one `FAIL`. Put the summary line in the closing report's verification table. When the checker gates a commit or push, test its exit status, never the output of a pipe (`testing/qa-gate.md` Section 6). The checker is a safety net, not a replacement for reading the diff: patterns cannot catch every secret, and a `PASS` does not prove the absence of problems.

Requirements: `bash`, `git`, `grep` (macOS and Linux). On Windows use Git Bash or WSL.
