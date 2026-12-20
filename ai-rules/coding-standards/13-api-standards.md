# 13 — API Standards

> **Type:** RULE (read-only)
> **Read when:** creating or changing any JSON endpoint (REST API, AJAX endpoint of a monolith, mobile or partner API, webhook); writing `planning/api-contract.md` or a Postman collection.

Every JSON endpoint in every project looks the same to its consumer. Routing rules (grouping, names, versioning, UUID parameters) are in [02-route-organization.md](./02-route-organization.md); API security in `security/` (OWASP API Security Top 10, Parts C, D, G); the project contract template in `planning-templates/api-contract.md`. This file is the rule those documents follow.

## 1. Resources and URLs

1. Plural, kebab-case nouns: `/api/v1/leave-requests`. No verbs in paths except explicit workflow actions on one resource (`POST /api/v1/leave-requests/{id}/approve`).
2. Version prefix `/api/v1`. A breaking change (removed/renamed field, changed type or meaning, stricter validation) requires `/api/v2` and owner approval. Adding optional fields is not breaking.
3. IDs in paths and payloads are UUID strings (`10-database-standards.md`). Sequential numbers are never exposed as identifiers.
4. Nesting at most one level (`/employees/{id}/documents`); deeper relations use filters.
5. JSON endpoints of a monolith (AJAX, datatables, selects) follow the same response and error format, under the web route group with session auth and CSRF.

## 2. Methods and status codes

| Method | Use | Success |
|---|---|---|
| GET | read, never changes state | `200` |
| POST | create, or a workflow action | `201` + `Location` (create) · `200`/`202` (action) |
| PATCH | partial update (default) | `200` with the updated resource |
| PUT | full replacement (only when the resource is replaced as a whole) | `200` |
| DELETE | soft delete | `204` |

Errors use the codes in Section 4. `200` with `"success": false` in the body is forbidden.

## 3. Response format

```json
{ "data": { "id": "0190c3e2-7b1a-7c4e-9a51-3f2d8e6b1a00", "name": "Example" } }
```

```json
{
  "data": [ { "id": "0190c3e2-…", "name": "Example" } ],
  "meta": { "current_page": 1, "per_page": 20, "total": 200, "last_page": 10 }
}
```

1. Always wrap in `data`; lists add `meta` (and MAY add `links`). Never return a bare array.
2. Field names `snake_case`, consistent across the whole API.
3. Dates ISO 8601 in UTC (`2026-01-31T09:00:00Z`); date-only `YYYY-MM-DD`. The client converts to `TIMEZONE`.
4. Money and precise decimals as strings or integer minor units, never floats.
5. Enums as stable lowercase strings (`"status": "approved"`), with a label only if the client cannot translate it.
6. Responses go through a resource/serializer/DTO layer. Never return an ORM model directly: it leaks columns (password hashes, internal flags, `deleted_at`) and breaks when the schema changes (OWASP API3).
7. `null` fields are returned as `null`, not omitted, so the shape is stable.

## 4. Error format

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
| 400 | `BAD_REQUEST` | malformed JSON, wrong content type |
| 401 | `UNAUTHENTICATED` | missing or expired credentials |
| 403 | `FORBIDDEN` | authenticated but not allowed |
| 404 | `NOT_FOUND` | does not exist, soft-deleted, or belongs to another tenant/owner (do not reveal which) |
| 405 | `METHOD_NOT_ALLOWED` | |
| 409 | `CONFLICT` | duplicate, state conflict, stale version |
| 413 | `PAYLOAD_TOO_LARGE` | upload above `UPLOAD_MAX_MB` |
| 415 | `UNSUPPORTED_MEDIA_TYPE` | |
| 422 | `VALIDATION_FAILED` | field errors in `details` |
| 429 | `TOO_MANY_REQUESTS` | throttled, including login lockout (`LOGIN_LOCKOUT_SECONDS`, `security/part-c`); `Retry-After` header; never reveal whether an account exists |
| 500 | `SERVER_ERROR` | generic message only |
| 503 | `SERVICE_UNAVAILABLE` | maintenance or dependency down; `Retry-After` when known |

1. One global exception handler produces this format (`14-logging-and-errors.md`, `security/part-e-code-security-standards.md` Section 6). Controllers do not build error bodies by hand.
2. `message` is safe for end users and translatable. No stack traces, SQL, file paths, class names or library versions.
3. Module-specific codes are allowed, prefixed and documented: `INVOICE_ALREADY_PAID`.
4. Validation messages name the field and the rule; they never echo secrets back.

## 5. Lists: pagination, filtering, sorting

1. **Every list endpoint is paginated.** Default `per_page` 20, maximum 100. Unbounded lists are a defect (OWASP API4).
2. Query parameters: `?page=` `&per_page=` · `?sort=-created_at,name` · `?filter[status]=active` · `?search=`.
3. Sort and filter fields are **whitelisted** per endpoint. Unknown fields are rejected with `422` or ignored consistently; never passed into a query.
4. Large or append-only datasets (logs, feeds, sync) use cursor pagination (`?cursor=`, `meta.next_cursor`).
5. Avoid N+1: eager-load relations needed by the resource; check query count in tests for list endpoints.
6. Response time budget: p95 ≤ 500 ms for typical requests (`12-ui-ux-standards.md` §12); slower work goes to a queue (Section 7).

## 6. Requests and validation

1. Every endpoint validates input in a request/validator class (`04-separation-of-concerns.md`): types, required, length, format, existence of referenced UUIDs, and that the user may use them.
2. Mass assignment is explicit: only whitelisted fields are accepted (OWASP API3). Fields like `role`, `status`, `owner_id`, `is_admin` are never taken from the body unless the endpoint is meant for them and authorised.
3. Content type `application/json; charset=utf-8`; uploads `multipart/form-data` with type/size checks (`security/part-d-input-validation-output-sanitization.md`).

## 7. Idempotency, concurrency and long jobs

1. POST endpoints that create payments, orders, submissions, or are called by mobile/partner clients accept an `Idempotency-Key` header; the same key returns the original result instead of creating a duplicate.
2. Concurrent edits of important records use optimistic locking (`updated_at` or `version` check → `409 CONFLICT`).
3. Work longer than a few seconds (exports, imports, bulk actions, reports) runs in a queue: respond `202 Accepted` with a job resource (`/api/v1/jobs/{id}`) the client can poll, or notify on completion.
4. File downloads stream through an authorised endpoint; never expose storage paths or public bucket URLs for private files.

## 8. Authentication, authorisation and limits

1. Auth: `Authorization: Bearer {token}` for mobile/partner clients; session cookie + CSRF for same-site SPAs and monolith AJAX. Tokens are scoped and expire (`security/part-c-authentication-authorization.md`).
2. Every endpoint checks object-level access (the user may access *this* record), not only the role (OWASP API1, BOLA) and function-level access (OWASP API5).
3. Rate limits from `RATE_LIMIT_API` / `RATE_LIMIT_PUBLIC`; stricter limits on login, OTP, password reset, search and export. Responses include `Retry-After` on `429`.
4. CORS from `CORS_ORIGINS` only; never `*` with credentials.

## 9. Traceability and documentation

1. Every response carries `X-Request-Id` (generated or propagated); the same ID appears in logs and in error bodies (`14-logging-and-errors.md`).
2. Every endpoint is documented in the same batch it is created or changed: `planning/api-contract.md` (agreed contract), `dev-docs/modules/{module}/routes.md`, and the Postman collection in `dev-docs/postman/` (`postman/` templates). OpenAPI SHOULD be generated when the stack supports it.
3. Deprecated endpoints send `Deprecation` and `Sunset` headers and are listed in `dev-docs/integrations/` with the migration path.

## 10. Webhooks (outgoing and incoming)

1. Outgoing: signed payload (HMAC with a per-consumer secret, timestamp in signature), retries with backoff, delivery log, consumer can be disabled.
2. Incoming: verify signature and timestamp before parsing; reject replays; respond fast (`200`/`202`) and process in a queue; idempotent by event ID.

## 11. Tests (minimum per endpoint)

Success shape (`data`/`meta`), validation failure (`422` + `details`), unauthenticated (`401`), wrong role (`403`), other user's object (`404`/`403`), pagination limits, and rate limit where configured. See `testing/qa-gate.md`.
