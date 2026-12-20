# Task Report Template

> **Type:** TEMPLATE → output: `reports/task/YYYY-MM/YYYY-MM-DD-{slug}.md`
> Rules: [task-report-rules.md](./task-report-rules.md). Copy everything below the line. Delete sections 7–8 if they do not apply; never leave placeholders.

---

~~~~markdown
---
date: {YYYY-MM-DD}
title: {One-line title}
repo: {apps | backend | frontend | backend, frontend | none}
category: {backend | frontend | fullstack | devops/server | docs | presentation}
module: {module or -}
branch: {dev}
commits: [{abc1234}, {def5678}]
status: {committed | pushed | released | deployed}
requested_by: {owner | role}
---

# {Title}

## 1. Description

{What changed: feature, fix, refactor, configuration. Two to six sentences.}

## 2. Purpose and benefit

- {Why the change was needed}
- {Effect for users / operations / security}

## 3. Files changed

**{repo}**
- `{path/to/file}` — {one-line reason}
- `{path/to/file}` — {one-line reason}

## 4. Code snapshots

> Mask secrets and personal data: `API_KEY=***`.

### 4.1 {Short heading, e.g. "Lockout after failed logins"}

File: `{repo}/{path/to/file}`

Before:
```{lang}
{relevant lines before}
```

After:
```{lang}
{relevant lines after}
```

## 5. Verification and UAT

Environment: `{LOCAL_URL | staging}` · Accounts: `{roles used, from TEST_ACCOUNTS.md}`

| # | Test | Type | Result | Evidence |
|---|---|---|---|---|
| 1 | {AC-1 valid input saves record and writes audit log} | success | PASS | {.artifacts/2026-04-17/save-ok.png; audit row checked} |
| 2 | {AC-2 invalid input shows field error, nothing saved} | failure | PASS | {screenshot / response 422} |
| 3 | {AC-3 role without permission gets 403} | RBAC | PASS | {response 403} |
| 4 | {Automated tests for touched area} | automated | PASS | {`TEST_CMD --filter=...`: 24 passed} |

Side effects checked: {DB rows, audit trail, files, jobs, notifications}.

Result column uses `PASS` / `FAIL` / `BLOCKED` / `NOT TESTED` (`testing/qa-gate.md`). Task status: `{DONE / DONE, NOT VERIFIED / NOT DONE}`.

## 6. Documentation updated

- T1: {commit log, CURRENT_STATE, TASKS}
- T2: {module docs / CHANGELOG / none needed}
- T3: {only on release, else "not applicable"}

## 7. Release

| Item | Value |
|---|---|
| Target | {staging / production} |
| Tag | {vX.Y.Z} |
| Backup | {reference, size} |
| Smoke test | {result} |
| Released on | {YYYY-MM-DD HH:MM TZ} |

## 8. Client message

```text
{plain-text message from client-message-template.md}
```
~~~~
