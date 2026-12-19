# Request Flow — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/architecture/api-flow.md`
> How a request travels through the system, layer by layer. Monolith: one flow (browser → app → view/JSON). Fullstack: two flows (browser → frontend, frontend → backend API).
> Update (T2): when the middleware pipeline, request handling pattern, a significant API, or an import/export pipeline changes.

## 1. Web request

```text
[Browser] → [Reverse proxy: TLS, headers] → [App entry] → [Middleware: session, CSRF, auth, active role, throttle]
         → [Router: module route group] → [Policy / permission check] → [Controller] → [Service + transaction]
         → [Model / repository] → [Response: view or JSON] → [Audit event]
```

| Step | Where in code | Notes |
|---|---|---|
| Middleware order | `{file}` | {…} |
| Route groups | `{routes/…}` | one group per module |
| Authorisation | `{policies path}` | object-level checks |
| Error handling | `{exception handler}` | generic messages to users; details only in logs |

## 2. API request (fullstack / mobile / partners)

| Item | Value |
|---|---|
| Client | {fetch / axios / `$fetch` / generated client} at `{path}` |
| Auth transport | {Bearer token / same-site session cookie + CSRF} |
| Base path | `/api/v1` (contract: `planning/api-contract.md`) |
| Throttling | `RATE_LIMIT_API`, `RATE_LIMIT_PUBLIC` |
| CORS | `CORS_ORIGINS` (explicit list) |

## 3. Mutations (create / update / delete)

{Validation location (server always; client for UX), transaction boundaries, soft delete, audit entry, response pattern (redirect + flash / JSON + toast), how validation errors render.}

## 4. Import / export

{Upload validation (type, size `UPLOAD_MAX_MB`), template + example file, queued processing and chunking, row-level error report to the user, export formats and PII masking.}

## 5. Background work

| Job / command | Trigger | Queue | Retries / failure handling |
|---|---|---|---|
| `{job}` | {event / schedule} | `{queue}` | {…} |

## 6. Local debugging

{Debug tools enabled locally only, where logs live, query logging, how to reproduce with test accounts at `LOCAL_URL`.}
