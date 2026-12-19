# CURRENT_STATE — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/CURRENT_STATE.md`
> The current picture only: where each repo stands, what changed last, what is next. **Maximum 150 lines.** Rewrite sections in place; do not append history — history lives in `commit-logs/`, `CHANGELOG.md` and reports.
> Update (T1): after every commit/batch. At session start, compare with `git log -1` per repo and backfill if stale (`workflow/06-documentation-sync.md`).

**Last updated:** {YYYY-MM-DD HH:mm} ({TIMEZONE})

## 1. Repos

| Repo | Branch | Last commit | Version | Working tree | Notes |
|---|---|---|---|---|---|
| `{apps / backend / frontend}` | `dev` | `{hash} {type(module): summary}` | `{x.y.z}` | clean | {ahead of origin by N, not pushed} |

## 2. Last batch

- {what changed, 1–5 bullets}
- Verification: {command / result / screenshot path}

## 3. In progress / next

1. {next item, from `TASKS.md`}
2. {…}

## 4. On hold

| Item | Waiting for | Since |
|---|---|---|
| {TASK-xxx} | {who / what} | {YYYY-MM-DD} |

## 5. Module state

| Module | Repo | State | Notes |
|---|---|---|---|
| `{module}` | {…} | {Planned / In progress / Beta / Production / Deprecated} | {…} |

## 6. Quality

| Repo | Tests | Lint | Build | Last run |
|---|---|---|---|---|
| `{repo}` | {passing / failing (n) / not run} | {…} | {…} | {YYYY-MM-DD} |

## 7. Environments

| Environment | Version / commit | Updated | Notes |
|---|---|---|---|
| Staging | {…} | {…} | |
| Production | {…} | {…} | |

## 8. Things to know

- {non-obvious facts, docs/code discrepancies found, assumptions}
