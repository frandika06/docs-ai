# API Contract — {Product Name}

> **Type:** TEMPLATE → output: `planning/api-contract.md`
> Required for `fullstack`, mobile clients, and any API consumed by partners. The backend complies with this contract; clients consume it as written. Breaking changes need a new version prefix and owner approval.
> Security: OWASP API Security Top 10 applies to every endpoint (`security/README.md`).

## 1. Conventions

| Item | Convention |
|---|---|
| Base path | `/api/v1` — new major version = new prefix (`/api/v2`); old version kept until clients migrate |
| Content type | `application/json; charset=utf-8` |
| Auth | `Authorization: Bearer {token}` or session cookie for same-site SPA (`{choose}`) |
| IDs | UUID strings in paths and payloads. Never expose sequential IDs. |
| Field naming | `snake_case` |
| Dates | ISO 8601 UTC (`2026-01-31T09:00:00Z`); dates without time `YYYY-MM-DD` |
| Money / decimals | string or integer minor units, never float |
| Pagination | `?page=1&per_page=20` (max `per_page`: 100) |
| Sorting / filtering | `?sort=-created_at` · `?filter[status]=active` · `?search=` |
| Rate limits | `RATE_LIMIT_API` per user, `RATE_LIMIT_PUBLIC` per IP; `429` with `Retry-After` |
| Request tracing | response header `X-Request-Id` |

## 2. Response formats

### Success

```json
{ "data": { "id": "0190c3e2-7b1a-7c4e-9a51-3f2d8e6b1a00", "name": "Example" } }
```

### Paginated list

```json
{
  "data": [ { "id": "0190c3e2-...", "name": "Example" } ],
  "meta": { "current_page": 1, "per_page": 20, "total": 200, "last_page": 10 }
}
```

### Error (all 4xx/5xx)

```json
{
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "The given data was invalid.",
    "details": { "email": ["The email field is required."] },
    "request_id": "c1f8…"
  }
}
```

| HTTP | `code` | When |
|---|---|---|
| 400 | `BAD_REQUEST` | malformed request |
| 401 | `UNAUTHENTICATED` | missing/expired credentials |
| 403 | `FORBIDDEN` | authenticated but not allowed (also for other tenants' objects) |
| 404 | `NOT_FOUND` | resource does not exist or is soft-deleted |
| 409 | `CONFLICT` | state conflict, duplicate |
| 422 | `VALIDATION_FAILED` | validation errors in `details` |
| 423 | `ACCOUNT_LOCKED` | lockout per `LOGIN_LOCKOUT_SECONDS` |
| 429 | `TOO_MANY_REQUESTS` | throttled |
| 500 | `SERVER_ERROR` | generic message only; no stack traces, SQL or paths |

## 3. Endpoints

### Module: {module}

| Method | Path | Permission | Purpose |
|---|---|---|---|
| GET | `/api/v1/{module}` | `{module}.view` | list (paginated) |
| GET | `/api/v1/{module}/{id}` | `{module}.view` | detail |
| POST | `/api/v1/{module}` | `{module}.create` | create → `201` |
| PATCH | `/api/v1/{module}/{id}` | `{module}.update` | partial update |
| DELETE | `/api/v1/{module}/{id}` | `{module}.delete` | soft delete → `204` |
| POST | `/api/v1/{module}/{id}/restore` | `{module}.restore` | restore |

**Create — request**
```json
{ "name": "string, required, max 150", "category_id": "uuid, required" }
```

**Create — response 201**
```json
{ "data": { "id": "uuid", "name": "…", "category": { "id": "uuid", "name": "…" }, "created_at": "…" } }
```

Rules: object-level authorisation on every `{id}` (no BOLA); only whitelisted fields are writable (no mass assignment); responses expose only fields the role may see (PII masked per `PII_FIELDS`).

## 4. Server-side table endpoints (optional)

If the UI uses a server-side data table, document its query parameters and response here and keep it inside `/api/v1`.

## 5. Change log

| Date | Version | Change | Breaking |
|---|---|---|---|
| {YYYY-MM-DD} | v1 | initial contract | — |
