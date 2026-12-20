# 06 — Documentation Sync and Anti-Bloat

> **Type:** RULE (read-only)
> **Read when:** after each commit, feature and release; when a doc file grows large.

## 1. Tiers

| Tier | Trigger | Update |
|---|---|---|
| **T1** | every commit | `dev-docs/ai/commit-logs/YYYY-MM-DD.md` (one line: time, repo, hash, type(module): summary) · `CURRENT_STATE.md` (what changed, what is next) · `TASKS.md` (status) |
| **T2** | feature/module done, scope change | `dev-docs/modules/{module}/*` · `MODULE_MAP.md` · `dev-docs/CHANGELOG.md` `[Unreleased]` · `KNOWN_ISSUES.md` · `TECHNICAL_DEBT.md` · `decisions/NNN-*.md` · `planning/*` if scope changed (mark "approved by owner on YYYY-MM-DD" when approved) · `STANDING_RULES.md` if the owner set a rule · task report in `reports/task/YYYY-MM/` |
| **T3** | release | `CHANGELOG.md` version section · `FINAL_SYSTEM_HANDOVER.md` · `{apps}/README.md` · `reports/user-changelog.md` · release report in `reports/task/YYYY-MM/` |

T1 is never skipped. If a T2/T3 file did not need changes, say so in one line in the closing report.

`{apps}/README.md` is updated directly at T3; propose a draft first only if `STANDING_RULES.md` asks for review.

## 2. Code is the source of truth

When documentation and code disagree, the code (and production behaviour) wins. Fix the documentation, note the discrepancy in `CURRENT_STATE.md`. On adoption of an existing project, reconcile all docs against the code before new work.

## 3. Freshness check

At session start, compare the newest entry in `commit-logs/` with `git log -1` of each repo. If commits are missing from the log, backfill T1 before starting new work.

## 4. Anti-bloat (archive) rules

| File | Keep | Move to |
|---|---|---|
| `TASKS.md` | active + done in last 7 days | `TASKS-ARCHIVE.md` |
| `KNOWN_ISSUES.md` | open + resolved in last 14 days | `RESOLVED.md` |
| `COMMIT_LOG.md` | index only (one line per day) | details in `commit-logs/YYYY-MM-DD.md` |
| `CURRENT_STATE.md` | <= 150 lines, current picture only | history belongs in commit logs |
| `CHANGELOG.md` | current year | `CHANGELOG-{YYYY}.md` |
| module docs | `README.md` is an index | split per aspect (`routes.md`, `services.md` …) |
| integrations | `README.md` is an index | one file per service |

Principle: an agent should read only what is relevant, never everything.

## 5. Other permanent records

| Record | File |
|---|---|
| Owner's permanent rules | `dev-docs/ai/STANDING_RULES.md` |
| Stakeholder requests (who asked what, when, status) | `planning/requests-log.md` |
| Client/stakeholder decisions | `planning/decisions-log.md` |
| Items on hold (waiting for whom, since when) | `TASKS.md` status `HOLD` with `waiting_for` and `since` |
| Meeting notes | raw files from the owner in `referensi-data/meetings/` (read-only) → agent summary in `planning/meetings/YYYY-MM-DD-{topic}.md`, requests copied to `requests-log.md` |
| Test accounts | `dev-docs/ai/TEST_ACCOUNTS.md` (no passwords; reference `.env` / `prod-docs/credentials/`) |

## 6. Scratch vs permanent

- `dev-docs/temp/` and `.artifacts/` are disposable. Never store anything there that another agent must rely on.
- Messages between agents are permanent: `dev-docs/messages/` (see `collaboration/README.md`).
