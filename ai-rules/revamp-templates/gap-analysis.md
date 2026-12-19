# Gap Analysis — {Legacy} → {New System}

> **Type:** TEMPLATE → output: `revamp/gap-analysis.md`
> What stays, changes, is added or dropped between the legacy system (`revamp/old-system.md`) and the planned system (`planning/`). Input for `migration-strategy.md` and `data-migration.md`. Dropping a feature needs owner approval (record in `planning/decisions-log.md`).

## 1. Stack

| Layer | Legacy | New | Reason |
|---|---|---|---|
| Backend | {…} | {…} | {…} |
| Frontend | {…} | {…} | {…} |
| Database | {…} | {…} | {…} |
| Auth | {…} | {…} | {…} |

## 2. Features

| Module | Legacy | New | Action | Decision |
|---|---|---|---|---|
| `{a}` | ✅ | ✅ | migrate as is | |
| `{b}` | ✅ | ❌ | drop — {reason} | DEC-xxx |
| `{c}` | ❌ | ✅ | build new | REQ-xxx |
| `{d}` | ✅ basic | ✅ improved | improve — {what} | |

## 3. Data model

| Entity | Legacy | New | Transformation |
|---|---|---|---|
| `{users}` | integer id, MD5 password | UUID id, modern hash | id mapping table; password reset |
| `{…}` | | | |

Dropped data: `{table}` — {reason}. Retention or archive of dropped data: {…}.

## 4. URLs and APIs

| Legacy URL / endpoint | New URL / endpoint | Redirect needed |
|---|---|---|
| `/admin/users` | `/users` · `/api/v1/users` | ✅ 301 |

## 5. Business logic

| Logic | Legacy | New | Notes |
|---|---|---|---|
| {approval flow} | {…} | {…} | {needs stakeholder confirmation} |

## 6. Security and baseline

| Control | Legacy | New |
|---|---|---|
| Primary keys | {integer} | UUID (`ID_STRATEGY`) |
| Soft delete / audit trail | {…} | on |
| Throttling / lockout | {…} | per `PROJECT_CONFIG.md` |
| File storage | {…} | private + authorised route |

## 7. Infrastructure

| Component | Legacy | New |
|---|---|---|
| Hosting | {…} | {…} |
| Deploy method | {…} | {git pull with deploy key / release artifact / container image} |
| Backups | {…} | {scheduled + restore tested} |
| Monitoring | {…} | {…} |
