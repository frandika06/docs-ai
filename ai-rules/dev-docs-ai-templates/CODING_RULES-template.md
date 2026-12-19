# CODING_RULES — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/CODING_RULES.md`
> Project-specific conventions only — what this codebase already does or what the owner decided. General standards live in `ai-rules/coding-standards/CODING_STANDARDS.md` and are not repeated here. Where this file narrows or deviates from a standard, name the standard and the reason; a deviation that relaxes a baseline control is not allowed.
> Update (T2): after first analysis, when a convention changes, or when the owner sets a coding rule (also record owner rules in `STANDING_RULES.md`).
> For `fullstack`, fill Part A for `backend/` and Part B for `frontend/`. Monolith: fill both for `apps/`.

## Part A — Backend

### A1. Modules and routes

| Item | Convention in this project |
|---|---|
| Module folder | {e.g. `app/Modules/{Module}/` with Http, Models, Services, Policies} |
| Route files | {e.g. `routes/modules/{module}.php`, prefix `/{module}`, name `{module}.*`} |
| Middleware per group | {e.g. `auth`, `active-role`, `permission:{module}.{action}`} |
| API routes | {e.g. `/api/v1/{module}`, resources in `Http/Resources`} |

### A2. Authorisation

{Permission naming (`{module}.{action}`), where policies live, role hierarchy (e.g. Super Admin bypass), module admins, impersonation rules.}

### A3. Data

| Item | Convention |
|---|---|
| IDs | {e.g. `HasUuids` trait with uuidv7} |
| Soft delete / audit | {trait/package and how it is applied} |
| Validation | {form request classes / DTOs} |
| Transactions | {service methods wrap multi-table writes} |
| Settings and master data | {business values in DB settings, not `.env`} |

### A4. Import / export / documents

{Excel import with template + example file, chunking and queues, export formats, official documents from Word templates, PDF only for external recipients.}

## Part B — Frontend

### B1. UI

{Component organisation, layout usage, template component mapping, naming, state management, how the API is consumed, toast/confirm patterns, text from translation files per `UI_LANGUAGES`.}

### B2. Assets

{Build tool, where sources/outputs live, self-hosted fonts/icons, CSP-compatible scripts (no inline handlers if `CSP_MODE: strict`).}

## Part C — Both

### C1. Testing

| Item | Convention |
|---|---|
| Framework | {Pest / PHPUnit / Vitest / Playwright / pytest / go test} |
| Location and naming | {…} |
| Required per change | {feature test per endpoint, success + failure + permission-denied case} |
| Browser checks | {Playwright at mobile/1024 px/desktop, zero console errors} |

### C2. Comments and docs

{Docblock expectations, language of code comments (English unless the owner decides otherwise), where the API contract lives.}

### C3. Deviations from coding-standards

| Standard | Deviation | Reason | Approved by owner on |
|---|---|---|---|
| `coding-standards/{file}` | {…} | {…} | {YYYY-MM-DD} |
