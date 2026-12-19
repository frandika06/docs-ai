# FINAL_SYSTEM_HANDOVER — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/FINAL_SYSTEM_HANDOVER.md`
> The state of the system for the next engineer or agent. It stays in `dev-docs/` — it MUST NOT be copied into a code repository.
> It MUST NOT contain secrets, IP addresses, connection strings, tokens or personal data. Refer to `.env` key names and `prod-docs/` files instead.
> Update (T3): on every release, before a handover, and at the end of a contract or maintenance period.

**Last updated:** {YYYY-MM-DD}

## 1. System identity

| Repo | Version | Tag | `main` commit | `dev` commit |
|---|---|---|---|---|
| `{apps / backend / frontend}` | `{x.y.z}` | `v{x.y.z}` | `{hash}` | `{hash}` |

| Item | Value |
|---|---|
| `PROJECT_TYPE` | {…} |
| Production URL | {…} |
| Staging URL | {… or none} |
| Server documentation | `prod-docs/docs/architecture/overview.md` |

## 2. Architecture summary

{1–3 paragraphs: pattern, main components (web, worker, scheduler), critical dependencies (database, cache, queue, external services), how frontend and backend talk (fullstack).}

## 3. Modules

| Module | Repo | State | Notes |
|---|---|---|---|
| `{module}` | {…} | {Production / Beta / …} | {what is complete, what is missing} |

## 4. Changes since last handover

| Date | Repo | Version | Summary |
|---|---|---|---|
| {YYYY-MM-DD} | {…} | {…} | {…} |

## 5. Open issues and debt

| Item | Repo | Severity | Mitigation / plan |
|---|---|---|---|
| ISS-xxx / TD-xxx | {…} | {…} | {…} |

## 6. Next work

| Priority | Repo | Task | Blocker |
|---|---|---|---|
| P1 | {…} | {…} | {…} |

## 7. Operations

| Item | Where |
|---|---|
| Deploy method and steps | `{apps}/deploy/README.md`, `prod-docs/docs/operations/deployment.md` |
| Queue workers, scheduler | `prod-docs/docs/operations/` |
| Backups and restore test | `prod-docs/docs/operations/backup.md` |
| Monitoring and alerts | `prod-docs/docs/operations/monitoring.md` |
| Secrets inventory (names only) | `.env.example`; values in `prod-docs/credentials/` |
| Test accounts | `dev-docs/ai/TEST_ACCOUNTS.md` |

Last release needed: migrations {yes/no} · new config keys {names} · service restarts {which}.

## 8. Verification

```bash
cd {apps}                 # or backend / frontend
{TEST_CMD}                # full suite
{LINT_CMD}
curl -fsS {LOCAL_URL}/health    # or the project's health route
```

Production smoke checks: see `workflow/03-release-sop.md` step 6 and `prod-docs/`.
