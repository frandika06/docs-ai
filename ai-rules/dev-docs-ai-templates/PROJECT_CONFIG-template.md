# PROJECT_CONFIG.md — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/PROJECT_CONFIG.md`
> Machine-readable project settings. Agents read this before working. The owner (or an agent, on the owner's instruction) edits values here — never in `ai-rules/`.
> Every security value below has a safe default. A value MAY be tuned for the project; the control itself MUST NOT be disabled. Record the reason for any non-default value in the `Notes` column.

## 1. Project

```yaml
PROJECT_NAME: "{Project Name}"
PROJECT_TYPE: monolith          # monolith | fullstack | server-ops | docs-only
CODE_FOLDERS: [apps]            # monolith: [apps] | fullstack: [backend, frontend]
EXTRA_CODE_FOLDERS: []          # optional: [mobile, sites/public-web]
STACK: "{e.g. Laravel 12 + Livewire 3 + MariaDB 11 + Redis}"
LANGUAGE: en                    # language for chat, docs, reports, commits (e.g. en, id)
UI_LANGUAGES: [en]              # e.g. [id] or [id, en] for bilingual UI
TIMEZONE: "UTC"                 # e.g. Asia/Jakarta — used for logs, schedules, reports
```

## 2. Commands and environments

```yaml
LOCAL_URL: "{e.g. https://project.test}"   # use the real local host (Valet, Herd, Docker); do not kill shared ports
STAGING_URL: "{staging url or none}"
PRODUCTION_URL: "{production url}"
TEST_CMD: "{e.g. php artisan test}"
LINT_CMD: "{e.g. ./vendor/bin/pint --test && ./vendor/bin/phpstan}"
BUILD_CMD: "{e.g. npm run build}"
LOCAL_DB_ENGINE: "{must match production, e.g. mariadb 11}"
```

## 3. Workflow flags

```yaml
BRANCH_MAP: {}                  # only for repos whose branches are not dev/main (client repos), see workflow/01 §1.1
                                # e.g. { apps: { owner: client, production: master, development: dev-agency, other: [main-{unit}] } }
BRANCH_POLICY: strict           # strict: only dev + main (+ hotfix/* on owner request)
                                # flexible: feature/*, fix/*, release/* allowed (see workflow/01)
COMMIT_ATTRIBUTION: owner-only  # fixed, cannot be changed: no AI co-author lines anywhere (AGENTS.md §2.1)
AUTO_SYNC_DEV: false            # true: agent may pull/push dev without asking each time
RELEASE_FREEZE: []              # windows when releases are forbidden, e.g. ["Mon-Fri 07:00-16:00", "2026-06-01..2026-06-14 exams"]
MAINTENANCE_ACTIVE: false       # true: maintenance scope in reports/maintenance/ is active
AUTO_SETUP_OPERATIONS: false    # true: agent may apply ops configs on servers itself; false: write docs, owner applies
SERVER_ACCESS: none             # none | read-only | maintenance — what the agent may do over SSH
PLANNING_GATE: standard         # standard: M = short spec then build (request/choice = approval); L = plan + approval
                                # strict: M also waits for approval (client/regulated projects) — workflow/07
COVERAGE_MIN_CHANGED: 80        # % coverage target for new/changed code when the stack reports coverage (testing/qa-gate.md)
LOG_FORMAT: json                # json in staging/production; text allowed locally (coding-standards/14)
LOG_LEVEL_PRODUCTION: info
LOG_RETENTION_DAYS: 90          # application logs; audit trail uses AUDIT_RETENTION_DAYS
PERF_LCP_MS: 2500               # performance budget (coding-standards/12 §12)
PERF_INP_MS: 200
PERF_CLS: 0.1
PERF_JS_KB: 300                 # initial JS per page, compressed
```

## 4. Security parameters

| Key | Default | Value | Notes |
|---|---|---|---|
| `ID_STRATEGY` | `uuidv7` | | `uuidv7` or `ulid`. Auto-increment primary keys are not allowed. |
| `SOFT_DELETE` | `on` | | Business entities only; hard delete via retention jobs |
| `AUDIT_TRAIL` | `on` | | Append-only, see `coding-standards/10-database-standards.md` |
| `AUDIT_RETENTION_DAYS` | `365` | | |
| `LOGIN_MAX_ATTEMPTS` | `5` | | per account + per IP |
| `LOGIN_LOCKOUT_SECONDS` | `60` | | escalate on repeated lockouts |
| `RATE_LIMIT_API` | `60/min/user` | | |
| `RATE_LIMIT_PUBLIC` | `30/min/ip` | | forms, search, public endpoints |
| `PASSWORD_MIN_LENGTH` | `12` | | plus breached-password check when available |
| `MFA` | `optional` | | `optional` / `required`. Admin roles in production always require MFA (unless the SSO identity provider enforces it). `off` is not allowed. |
| `SESSION_IDLE_MINUTES` | `30` | | |
| `SESSION_ABSOLUTE_HOURS` | `12` | | |
| `CSP_MODE` | `strict-compatible` | | `strict` (nonce/hash only) or `strict-compatible` (tuned so the UI has zero console errors; never `unsafe-eval` in production) |
| `CDN_ALLOWED` | `false` | | `false`: all assets self-hosted. `true` requires SRI on every tag |
| `UPLOAD_MAX_MB` | `10` | | |
| `UPLOAD_STORAGE` | `private` | | files served via authorised routes |
| `PII_FIELDS` | `[]` | | e.g. `[national_id, phone, address]` — masked in UI/exports unless permitted |
| `CORS_ORIGINS` | `[]` | | explicit list, never `*` with credentials |
| `SEARCH_INDEXING` | `production-only` | | `production-only` or `never` (internal apps); staging/dev always `noindex` |
| `PRIVACY_LAW` | `{required}` | | ask the owner at setup; e.g. `[UU-PDP]`, `[GDPR]`, `[UU-PDP, GDPR]` — breach deadlines and rights in `security/part-k` §7 |
| `AI_FEATURES` | `off` | | `on` when the app calls an LLM/AI API — then `security/part-s` applies in full |
| `AI_PROVIDERS` | `[]` | | allow-list, e.g. `[anthropic]`; new provider = owner approval |
| `AI_MONTHLY_BUDGET` | `{amount}` | | alert at 80%, degrade or stop at 100% |
| `RATE_LIMIT_AI` | `20/min/user` | | plus max input/output tokens per request |
| `AI_PII_ALLOWED` | `false` | | `true` only with an approved processor entry (`security/part-k` §6) |

## 5. Integrations and access (names only — no secrets here)

| Item | Where the secret lives |
|---|---|
| Database | `{apps}/.env` → `DB_*` |
| SSO / OAuth | `{apps}/.env` → `{KEY_NAMES}`; source file in `prod-docs/credentials/{file}` |
| Git deploy token | `prod-docs/credentials/{file}` (expires {YYYY-MM-DD}) |
| Servers | `prod-docs/docs/operations/ssh-access.md` (SSH config names only); server-ops workspaces: `prod-docs/inventory.md` |

## 6. Change log of this file

| Date | Key | Old → New | Reason | Approved by |
|---|---|---|---|---|
| {YYYY-MM-DD} | | | | owner |
