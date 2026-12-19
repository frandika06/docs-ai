# Backend Structure — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/architecture/backend-structure.md`
> Map of the backend code (`apps/` or `backend/`): directories, layers, middleware, commands. Target structure is defined by `coding-standards/12-project-structure.md`; record here what this project actually has and any gap.
> Update (T2): when directories, layers, middleware or commands change.

## 1. Top-level layout

| Path | Role |
|---|---|
| `{app/Modules/{Module}/}` | domain module: controllers, requests, models, services, policies |
| `{app/Http/Middleware/}` | shared middleware |
| `{routes/}` | route files per module |
| `{config/}` | configuration (reads `.env`) |
| `{database/migrations/}` | migrations (UUID keys, soft delete, audit columns) |
| `{deploy/}` | server configs and deploy scripts |
| `{tests/}` | feature and unit tests |

## 2. Layers

| Layer | Responsibility | Convention |
|---|---|---|
| Route | URL, middleware, name | grouped per module |
| Controller / handler | HTTP in/out only | thin; no business logic |
| Request / DTO | validation, authorisation hook | one per write action |
| Service / action | business rules, transactions | {…} |
| Model / repository | persistence, scopes, relations | {…} |
| Resource / view model | response shaping, field whitelisting | {…} |

Gaps against the standard: {e.g. "legacy module `x` keeps logic in controllers — see TD-004"}.

## 3. Middleware

| Alias | Purpose | Applied to |
|---|---|---|
| `auth` | authenticated user | all module groups |
| `{permission}` | permission check | per route |
| `{throttle:login}` | login throttling (`LOGIN_MAX_ATTEMPTS`) | login, password reset |
| `{security-headers}` | CSP (`CSP_MODE`) and headers | global |

## 4. Commands and scheduled jobs

| Command | Purpose | Schedule | Documented in |
|---|---|---|---|
| `{command}` | {…} | {cron expression} | `prod-docs/docs/operations/{file}.md` |

## 5. Packages that shape the architecture

| Package | Purpose | Notes |
|---|---|---|
| {…} | {…} | {…} |
