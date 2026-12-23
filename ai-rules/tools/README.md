# tools/ — Workspace Checker and Updater

> **Type:** TOOL (read-only — agents run these, never edit them)
> **Read when:** at session start, before every commit and push, before saying a task is done, before a release, and when the owner asks to update the rulebook.

| Tool | Purpose |
|---|---|
| `check.sh` | Turns the most-forgotten rules into one command. Read-only. |
| `selftest.sh` | Proves that `check.sh` and `update.sh` fail where they must, on this machine (`check.sh selftest`). |
| `update.sh` | Replaces the whole `ai-rules/` folder with a released version, on the owner's request. |

Requirements: `bash` (3.2 or later), `git`, `grep`, `awk`, `sed`, `find`, `comm`, plus `curl` for `version` and `update.sh`. Works on macOS and Linux; on Windows use Git Bash or WSL.

## 1. check.sh

```bash
bash ai-rules/tools/check.sh                       # all checks, from the project root
bash ai-rules/tools/check.sh staged secrets        # selected checks
bash ai-rules/tools/check.sh selftest              # run the self-test (Section 2)
```

`check.sh` never changes files, local branches or the working tree. It writes in two places only: the `remote` check's `git fetch`, which moves `origin/*` refs, and the `version` check's request to the GitHub API. Set `REMOTE_FETCH=0` and `CHECK_UPDATES=0` to work offline.

Code repos are the folders in `CODE_FOLDERS` and `EXTRA_CODE_FOLDERS` (`dev-docs/ai/PROJECT_CONFIG.md`), plus `apps/`, `backend/`, `frontend/`, `mobile/` and `sites/*`, if they contain `.git`. Any other git repo the checker finds is reported by `guard`, so it is never skipped silently.

| Check | What it verifies | Rule |
|---|---|---|
| `guard` | The root is not a git repo. The root `.gitignore` covers `ai-rules/` and the outputs, and no `!` line re-includes them. No rulebook or output folder is inside, or tracked by, a code repo. Each code repo's `.gitignore` has the safety block. Git repos outside `CODE_FOLDERS` are reported | `AGENTS.md` §1.3, `workflow/08-workspace-guard.md` |
| `staged` | Nothing staged that must not be committed: documentation files, `.env*` (templates such as `.env.example` excepted), keys and credential files (`FAIL`), dumps and certificates (`WARN`). Changes staged on `main`/`master` (outside a release merge) or on a detached HEAD → `FAIL` | `workflow/02-commits.md` §4, `workflow/01-git-branching.md` §2 |
| `secrets` | Added lines in uncommitted changes **and in commits that are not pushed yet** do not look like keys, tokens, private keys or passwords, quoted or `KEY=value`. Env lookups and template placeholders are ignored. Uses `gitleaks` too, when installed | `security/part-a-credential-management.md` |
| `attribution` | Commits that are not pushed yet carry no AI attribution (`Co-Authored-By` an AI, "Generated with …"). Without a remote: the last 20 commits | `AGENTS.md` §2.2 |
| `deliverables` | No `TODO-DATA` placeholder in `reports/` (except `working/`/`drafts/`). Warns about placeholders left in code | `workflow/05-working-modes.md`, `testing/qa-gate.md` |
| `freshness` | The latest commit of each repo is in the commit logs. `CURRENT_STATE.md` is newer than the latest commit. State files are not oversized | `workflow/06-documentation-sync.md` |
| `holds` | Lists plans `On hold` in `planning/features/`, so they are not forgotten | `workflow/07-planning-gate.md` §5 |
| `remote` | Fetches, then compares each code folder's current branch (and `main`/`master`) with its remote: `PASS` up to date, `INFO` ahead (not pushed), `WARN` behind, upstream deleted or detached HEAD, `FAIL` diverged. Never pulls | `workflow/01-git-branching.md` §3.1 |
| `integrity` | `ai-rules/` matches its release manifest (`MANIFEST.sha256`): no file edited, deleted or added | `AGENTS.md` §0.3 |
| `version` | Reports a newer `ai-rules` release (`WARN`). Tell the owner; update only when asked (Section 3) | `AGENTS.md` §0.3 |

### When to run

| Moment | Command | On FAIL |
|---|---|---|
| Session start | `check.sh guard freshness holds remote integrity version` | Fix `.gitignore` and stale docs yourself. For a root repo, a misplaced folder or an edited `ai-rules/`, stop and report. Behind: `git pull --ff-only`. Diverged or gone: stop and ask |
| Before every commit | `check.sh staged secrets` (plus `remote` where others push to the branch) | Unstage the file, remove the secret, or switch to `dev`; then re-run |
| Before every push | `check.sh secrets attribution remote` | Do not push. Tell the owner: rewriting commits and rotating a leaked secret are the owner's decisions |
| Before saying "done" | `check.sh` | Part of the QA gate evidence |
| Before a release | `check.sh` | A FAIL blocks the release |

Output lines start with `PASS`, `WARN`, `FAIL` or `INFO`. Exit code 1 means at least one `FAIL`, and 2 means a usage error. Put the summary line in the closing report's verification table. When the checker gates a commit or push, test its exit status, never the output of a pipe (`testing/qa-gate.md` Section 6).

The checker is a safety net, not a replacement for reading the diff. Patterns cannot catch every secret, and a `PASS` does not prove the absence of problems.

## 2. selftest.sh — does the checker really fail?

A rule that reads correctly can still have a hole. A check that never fails protects nothing. `check.sh selftest` builds throw-away workspaces in a temp folder (no network, nothing else touched) and runs every check against cases that **must fail** and cases that **must pass**. Examples:

- changes staged on `main` or on a detached HEAD (no branch name);
- `.env.production` in a sub-folder; a key file;
- a secret written as `KEY=value`; a secret in a commit that is not pushed yet;
- `Co-Authored-By` an AI;
- a repo outside the default folder names;
- an `!` line in `.gitignore`;
- a stray `GIT_DIR` in the environment;
- an edited, deleted or added file in `ai-rules/`;
- a tampered download, and a major version without `--allow-major`.

On the pass side it covers `.env.example`, env lookups such as `${DB_PASSWORD}`, a human co-author, and a release merge on `main`.

```bash
bash ai-rules/tools/check.sh selftest                     # ok / WRONG per case, exit 1 if any is WRONG
SELFTEST_VERBOSE=1 bash ai-rules/tools/check.sh selftest  # also print the checker output of WRONG cases
```

Run it once on a new machine or CI image, because GNU/BSD tools and bash versions differ, and after updating `ai-rules/`. Report a `WRONG` line as an issue in the docs-ai repository.

## 3. update.sh — update the rulebook

`ai-rules/` stays read-only for agents (`AGENTS.md` §0.3). The only allowed change is replacing the whole folder with a released version, and only when the owner asks.

```bash
bash ai-rules/tools/update.sh --check            # installed vs latest release
bash ai-rules/tools/update.sh                    # plan for the latest release (changes nothing, exit 3)
bash ai-rules/tools/update.sh --yes              # apply it, after the owner approved the plan
bash ai-rules/tools/update.sh --to v2.7.0        # a specific release (plan; add --yes to apply)
bash ai-rules/tools/update.sh --repair --yes     # restore edited files to the installed version
bash ai-rules/tools/update.sh --rollback --yes   # put the previous folder back
```

What it does:
1. Finds the target release (latest, or `--to`) on GitHub.
2. Downloads it and verifies it against its `MANIFEST.sha256`. A download that does not match is refused.
3. Stops if the installed `ai-rules/` has local edits. Move project rules to `STANDING_RULES.md` first, or use `--force`.
4. Refuses a downgrade without `--force`, and a major version (v2 → v3) without `--allow-major`. Read the README "Upgrading" section for a major version first.
5. Shows the plan: versions, files changed, added and removed, the changelog entries in between, and the backup path.
6. With `--yes`: moves the old folder to `.artifacts/ai-rules-backup/ai-rules-v{old}-{timestamp}/`, installs the new one, then runs `check.sh guard integrity`.

It writes only `ai-rules/` and `.artifacts/ai-rules-backup/`, and never runs git. Options for forks or offline use: `--source DIR|FILE.tar.gz`, or `AI_RULES_REPO=owner/repo`. Exit codes: 0 done or nothing to do, 1 error, 2 usage, 3 plan shown (approval needed).

### Agent steps when the owner asks for an update

1. Run `bash ai-rules/tools/update.sh` and show the plan to the owner, in full.
2. Wait for approval. Then run `bash ai-rules/tools/update.sh --yes` (with `--to` if the owner named a version).
3. Read the changelog lines it printed. Apply what they ask for outside `ai-rules/`, such as new root files or `PROJECT_CONFIG` keys, the same way as any other change.
4. Record the update in `dev-docs/ai/CURRENT_STATE.md` (old → new version) and in the closing report, including the `check.sh` summary.
