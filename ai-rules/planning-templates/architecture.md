# Architecture Plan — {Product Name}

> **Type:** TEMPLATE → output: `planning/architecture.md`
> The technical blueprint before development. Significant choices also get an ADR in `dev-docs/decisions/` (template: `ai-rules/decisions/001-architecture.md`).

## 1. Project type

| Item | Value |
|---|---|
| `PROJECT_TYPE` | `{monolith / fullstack}` |
| Code folders (git repos) | `{apps/}` or `{backend/ + frontend/}`; extras: `{mobile/, sites/{site-name}/}` |
| Deploy material in repo | `{apps}/deploy/` (configs, scripts, short README) |

## 2. Tech stack

| Layer | Technology | Version | Why |
|---|---|---|---|
| Backend | {…} | {…} | {…} |
| Frontend | {…} | {…} | {…} |
| Database | {…} | {…} | Same engine and major version locally and in production |
| Cache / queue | {…} | {…} | |
| File storage | {private disk / S3-compatible} | | Files served through authorised routes |
| Web server / proxy | {…} | {…} | |

No CDN assets unless `CDN_ALLOWED: true` (then SRI on every tag). New dependencies need owner approval.

## 3. System design

**Pattern:** {modular monolith / layered / API + SPA}. **Why:** {…}

```text
[Browser] → [Reverse proxy] → [App] → [Database]
                                 ├──▶ [Cache]
                                 └──▶ [Queue worker] → [External services]
```

## 4. Components

| Component | Type | Responsibility | Repo |
|---|---|---|---|
| {Web app / API} | backend | {…} | {apps / backend} |
| {Admin console} | frontend | {…} | {apps / frontend} |
| {Worker / scheduler} | background | {…} | {apps / backend} |

## 5. Code organisation

Follow `coding-standards/12-project-structure.md`: modular folders per domain, grouped routes per module, layered (route → controller/handler → service → model/repository), size limits per `coding-standards/01-file-size-limits.md`.

| Item | Convention |
|---|---|
| Module folder | `{e.g. app/Modules/{Module}/ or src/modules/{module}/}` |
| Routes | one file/group per module, prefix `/{module}`, middleware per group |
| API prefix | `/api/v1` (see `planning/api-contract.md`) |
| Auth | {session / token / OIDC SSO} |

## 6. Security plan

Baseline is mandatory (`security/README.md`). Record the concrete mechanism per area:

| Area | Mechanism |
|---|---|
| Authentication | {e.g. session + MFA for admins; SSO via OIDC} |
| Authorisation | {RBAC with permission per action; policies per model} |
| Throttling / lockout | per `PROJECT_CONFIG.md` (`LOGIN_MAX_ATTEMPTS`, `RATE_LIMIT_*`) |
| CSP / headers | `CSP_MODE`: {strict / strict-compatible} |
| IDs | UUID (`ID_STRATEGY`), never sequential IDs in URLs |
| Uploads | type + size validation, private storage, authorised download route |
| Audit | audit trail on business entities and auth events |
| Secrets | `.env` only; key names in `.env.example` |

## 7. Data flow

```text
[Form] → [Validation] → [Controller] → [Service + transaction] → [DB]
                                              └──▶ [Queued job] → [Notification]
```

## 8. Environments

| Environment | Host (no IPs here) | URL | Branch | Data |
|---|---|---|---|---|
| Local | {Valet / Herd / Docker} | `LOCAL_URL` | `dev` | real local data, masked if copied from production |
| Staging | {…} | `STAGING_URL` | `dev` | demo or masked, `noindex` |
| Production | {…} | `PRODUCTION_URL` | `main` | real |

Deploy method: `{git pull with read-only deploy key / release artifact + checksum / container image tag}` — see `deployment/` and `prod-docs/docs/operations/deployment.md`.

## 9. Key decisions

| # | Decision | Why | ADR |
|---|---|---|---|
| 1 | {…} | {…} | `dev-docs/decisions/001-{slug}.md` |

---

**Approved by owner on:** {YYYY-MM-DD}
