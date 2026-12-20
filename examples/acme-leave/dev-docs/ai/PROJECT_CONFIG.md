# PROJECT_CONFIG.md — Acme Leave

## 1. Project

```yaml
PROJECT_NAME: "Acme Leave"
PROJECT_TYPE: monolith
CODE_FOLDERS: [apps]
EXTRA_CODE_FOLDERS: []
STACK: "Laravel 12 + Livewire 3 + MariaDB 11 + Redis"
LANGUAGE: en
UI_LANGUAGES: [id]
TIMEZONE: "Asia/Jakarta"
```

## 2. Commands and environments

```yaml
LOCAL_URL: "https://acme-leave.test"
STAGING_URL: "https://staging-leave.example.com"
PRODUCTION_URL: "https://leave.example.com"
TEST_CMD: "php artisan test"
LINT_CMD: "./vendor/bin/pint --test && ./vendor/bin/phpstan analyse"
BUILD_CMD: "npm run build"
LOCAL_DB_ENGINE: "mariadb 11"
```

## 3. Workflow flags

```yaml
BRANCH_MAP: {}
BRANCH_POLICY: strict
COMMIT_ATTRIBUTION: owner-only
DOCS_TIER_MIN: T1
AUTO_SYNC_DEV: false
RELEASE_FREEZE: ["2026-03-25..2026-03-31 payroll closing"]
MAINTENANCE_ACTIVE: false
AUTO_SETUP_OPERATIONS: false
SERVER_ACCESS: read-only
PLANNING_GATE: standard
COVERAGE_MIN_CHANGED: 80
LOG_FORMAT: json
LOG_LEVEL_PRODUCTION: info
LOG_RETENTION_DAYS: 90
PERF_LCP_MS: 2500
PERF_INP_MS: 200
PERF_CLS: 0.1
PERF_JS_KB: 300
```

## 4. Security parameters

| Key | Default | Value | Notes |
|---|---|---|---|
| `ID_STRATEGY` | `uuidv7` | `uuidv7` | |
| `SOFT_DELETE` | `on` | `on` | |
| `AUDIT_TRAIL` | `on` | `on` | |
| `AUDIT_RETENTION_DAYS` | `365` | `1825` | HR policy keeps leave history for 5 years |
| `LOGIN_MAX_ATTEMPTS` | `5` | `5` | |
| `LOGIN_LOCKOUT_SECONDS` | `60` | `60` | |
| `RATE_LIMIT_API` | `60/min/user` | `60/min/user` | |
| `RATE_LIMIT_PUBLIC` | `30/min/ip` | `30/min/ip` | |
| `PASSWORD_MIN_LENGTH` | `12` | `12` | SSO planned for v2 |
| `MFA` | `optional` | `required` | HR data; owner decision 2026-02-20 |
| `SESSION_IDLE_MINUTES` | `30` | `30` | |
| `SESSION_ABSOLUTE_HOURS` | `12` | `12` | |
| `CSP_MODE` | `strict-compatible` | `strict-compatible` | |
| `CDN_ALLOWED` | `false` | `false` | |
| `UPLOAD_MAX_MB` | `10` | `5` | Only medical certificates (PDF/JPG) |
| `UPLOAD_STORAGE` | `private` | `private` | |
| `PII_FIELDS` | `[]` | `[national_id, phone, medical_note]` | |
| `CORS_ORIGINS` | `[]` | `[]` | No external API clients |
| `SEARCH_INDEXING` | `production-only` | `never` | Internal app, never indexed |
| `PRIVACY_LAW` | `{required}` | `[UU-PDP]` | |
| `AI_FEATURES` | `off` | `off` | |

## 5. Integrations and access (names only — no secrets here)

| Item | Where the secret lives |
|---|---|
| Database | `apps/.env` → `DB_*` |
| SMTP | `apps/.env` → `MAIL_*`; source in `prod-docs/credentials/smtp.md` |
| Servers | `prod-docs/docs/operations/ssh-access.md` |

## 6. Change log of this file

| Date | Key | Old → New | Reason | Approved by |
|---|---|---|---|---|
| 2026-02-20 | `MFA` | `optional` → `required` | HR and medical data | owner |
| 2026-02-20 | `AUDIT_RETENTION_DAYS` | `365` → `1825` | HR retention policy | owner |
| 2026-02-20 | `UPLOAD_MAX_MB` | `10` → `5` | Only medical certificates are uploaded | owner |
| 2026-02-20 | `SEARCH_INDEXING` | `production-only` → `never` | Internal application | owner |
