# Task Report Rules

> **Type:** RULE (read-only)
> **Read when:** after committing a completed task; after a push, release or deploy; when the owner asks for a task report.

A task report is the permanent, reviewable record of one completed piece of work. It is written for the owner and for whoever writes the monthly report later.

## 1. When

| Event | Action |
|---|---|
| A task (feature, fix, refactor, ops change, document) is complete and committed | Create the report **in the same batch**, right after the commit |
| The same task is later pushed, released or deployed | Append the "Release" section to the same report (while it is not yet submitted) |
| A release (`workflow/03-release-sop.md`) | Create `YYYY-MM-DD-release-v{X.Y.Z}.md` (commit range, tag, backup reference, smoke test) |
| Incident or rollback | Create `YYYY-MM-DD-incident-{slug}.md` |

- Never defer a report to a later session. "I'll write the report next time" is not allowed.
- One report per task. A task spanning several commits gets one report listing all commits.
- Small, routine commits (typo, formatting) do not need their own report; group them under the task they belong to.

## 2. Where and how named

```
reports/task/YYYY-MM/YYYY-MM-DD-{slug}.md
```

- `YYYY-MM` folder and `YYYY-MM-DD` prefix = the **true date** the task was completed (see `README.md` Section 3.2).
- `{slug}`: kebab-case, English or `LANGUAGE`, at most ~6 words: `2026-04-17-add-learning-report-menu.md`.
- No split by backend/frontend. A change across repos is **one** report with `repo: backend, frontend` and `category: fullstack`.

## 3. Front matter fields

| Field | Values |
|---|---|
| `date` | `YYYY-MM-DD` (completion date) |
| `title` | one line |
| `repo` | `apps` · `backend` · `frontend` · `backend, frontend` · `mobile` · `sites/{name}` · `none` |
| `category` | `backend` · `frontend` · `fullstack` · `devops/server` · `docs` · `presentation` |
| `module` | domain module(s) touched, or `-` |
| `branch` | e.g. `dev` |
| `commits` | short hashes, oldest first |
| `status` | `committed` · `pushed` · `released` · `deployed` |
| `requested_by` | role of the requester (from `planning/requests-log.md`), or `owner` |

## 4. Required content

1. **Description** — what changed, in clear sentences.
2. **Purpose and benefit** — why, and the effect for users or operations.
3. **Files changed** — grouped by repo, paths relative to the repo.
4. **Code snapshots (before → after)** — the essential hunks, from `git show` / `git diff`. New file: "after" only. Keep each snippet short (the meaningful lines, not whole files). Mask any secret or personal data.
5. **Verification and UAT evidence** — table of tests run with result and evidence (command output summary, screenshot path in `.artifacts/`, test name). See `testing/uat.md`.
6. **Documentation updated** — tiers touched (T1/T2/T3) or "none needed".
7. **Release** — only when pushed/released/deployed: target, tag, backup reference, smoke result.
8. **Client message** — only when the change was delivered to users: the plain-text message from `client-message-template.md`.

## 5. Self-UAT before the report

- Use `LOCAL_URL` from `PROJECT_CONFIG.md` (the project's real local host). Do **not** start a throwaway server on a fixed port and do **not** run `kill $(lsof -ti :PORT)`: other projects and agents share the machine.
- If a dev process is required (e.g. an asset watcher), start it yourself, record its PID, and stop only that PID.
- Test at least one success case and one failure / edge case, and check side effects (database rows, audit log, files, queued jobs, notifications).
- Any `FAIL` in the UAT table: stop, fix, re-verify. A report with an open `FAIL` is `NOT DONE`; `BLOCKED` or `NOT TESTED` items make it `DONE, NOT VERIFIED` with the items listed (`testing/qa-gate.md`).
- "Passed" requires evidence produced in this session.

## 6. Do not

- Do not include secrets, tokens, real passwords or unmasked personal data.
- Do not claim tests or deployments that did not happen.
- Do not edit a report after it has been submitted outside the team (`README.md` Section 3.1).
