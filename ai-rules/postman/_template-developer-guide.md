# {Project Name} — API Developer Guide

> **Type:** TEMPLATE → output: `dev-docs/postman/DEVELOPER_GUIDE.md`
> For external developers consuming the API. Contract source: `planning/api-contract.md`. No credentials in this file — explain how to obtain them.

## 1. Overview

{One paragraph: what the API offers, for which clients, scope of this version.}

## 2. Environments

| Environment | Base URL | Notes |
|---|---|---|
| Local | `{LOCAL_URL}` | your own machine |
| Staging | `https://{staging-api-host}` | test data only; may be reset |
| Production | `https://{api-host}` | access on request |

## 3. Authentication

| Item | Value |
|---|---|
| Method | {Bearer token / OAuth2 client credentials} |
| Obtain token | `POST /api/v1/auth/login` (or `{token endpoint}`) |
| Header | `Authorization: Bearer {token}` |
| Token lifetime | {…}; on `401`, obtain a new token |
| Credentials | requested from {role/channel}; test accounts per role for staging |
| Lockout | after `{LOGIN_MAX_ATTEMPTS}` failed attempts for `{LOGIN_LOCKOUT_SECONDS}` s (`429` with `Retry-After`) |

```bash
curl -X POST "{base_url}/api/v1/auth/login" \
  -H "Content-Type: application/json" -H "Accept: application/json" \
  -d '{"username":"{your-username}","password":"{your-password}","device_name":"{client-name}"}'
```

```json
{ "data": { "token": "{token}", "user": { "id": "0190c3e2-7b1a-7c4e-9a51-3f2d8e6b1a00", "name": "{name}", "roles": ["{role}"] } } }
```

## 4. Conventions

- IDs are UUID strings. Dates are ISO 8601 UTC.
- Pagination: `?page=&per_page=` (max 100); response `meta` has `current_page`, `per_page`, `total`, `last_page`.
- Errors: `{ "error": { "code", "message", "details", "request_id" } }`. Quote `request_id` when reporting a problem.

| HTTP | Meaning |
|---|---|
| 200 / 201 / 204 | OK / created / no content |
| 401 | not authenticated or token expired |
| 403 | not allowed |
| 404 | not found |
| 422 | validation failed (`details` per field) |
| 429 | rate limited or login locked — wait for `Retry-After` |
| 500 | server error (generic message) |

## 5. Endpoints

### Auth

| Method | Endpoint | Purpose |
|---|---|---|
| POST | `/api/v1/auth/login` | obtain token |
| GET | `/api/v1/auth/me` | current user and roles |
| POST | `/api/v1/auth/logout` | revoke token |

### {Module}

| Method | Endpoint | Purpose | Notes |
|---|---|---|---|
| GET | `/api/v1/{prefix}` | list | filters: `{…}` |
| GET | `/api/v1/{prefix}/{id}` | detail | |
| POST | `/api/v1/{prefix}` | create | |
| PATCH | `/api/v1/{prefix}/{id}` | update | |
| DELETE | `/api/v1/{prefix}/{id}` | delete (soft) | |

{Business rules a client must know: allowed status transitions, enum values, upload limits (`UPLOAD_MAX_MB`, types).}

## 6. Postman setup

1. Import `{project}-api.postman_collection.json`.
2. Import the environment file for your target (`local` / `staging`).
3. Fill `username` and `password` locally (never commit or share the filled environment).
4. Run **Auth → Login**; the token is stored for the session.

## 7. Changelog

| Date | Endpoint | Change | Breaking |
|---|---|---|---|
| {YYYY-MM-DD} | {…} | {…} | {yes / no} |
