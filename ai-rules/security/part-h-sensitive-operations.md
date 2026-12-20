# Part H — Sensitive Operations, Audit Trail and Soft Delete

> **Type:** RULE (read-only)
> **Read when:** building create/update/delete for business entities, exports, bulk actions, permission changes, or any admin feature.

Database schema details (UUID keys, soft-delete columns, audit tables, indexes) live in [`coding-standards/10-database-standards.md`](../coding-standards/10-database-standards.md). This Part defines **what** must be protected and recorded.

## 1. Sensitive operations

| Operation | Required guards |
|---|---|
| Delete (single) | Permission + confirmation dialog + POST/DELETE with CSRF + soft delete + audit |
| Bulk change / bulk delete | Permission + confirmation showing the count + re-authentication or MFA step-up above a threshold (e.g. > 50 records) + audit with affected IDs |
| Export / download of personal data | Dedicated `*.export` permission + PII masking per Part K + throttling + audit (filters, record count) |
| Role / permission change | Super Admin or delegated permission + audit with before/after + session regeneration of the target |
| Password / MFA reset by admin | Permission + audit + notify the user |
| Impersonation | Part G Section 4 |
| System configuration change | Super Admin + audit (old/new value, secrets masked) |
| Restore / force delete | Super Admin + audit; force delete only in the cases listed in `coding-standards/10-database-standards.md` Section 2 |

State-changing actions MUST NOT use GET. All forms carry CSRF protection (or use SameSite cookies + token for SPAs).

Step-up verification (re-enter password or MFA code, valid ~5 minutes) SHOULD protect: bulk deletes, PII exports, role changes, MFA reset, and changes to payout/bank details.

## 2. Audit trail (always on, `AUDIT_TRAIL`)

Record every event below in an **append-only** audit log.

| Events | Examples |
|---|---|
| Data changes | create, update, delete, restore, force delete of business entities |
| Authentication | login success/failure, logout, lockout, MFA enrol/reset, password change/reset |
| Authorization | role/permission assignment, role switch, impersonation start/stop, access denied on sensitive resources |
| Data egress | export, report generation with personal data, download of sensitive documents |
| Administration | configuration changes, integration key changes, user enable/disable |

Each entry contains:

| Field | Notes |
|---|---|
| `id` | UUIDv7 / ULID |
| `occurred_at` | UTC timestamp with timezone |
| `actor_id`, `actor_type` | User or system/job; `on_behalf_of` during impersonation |
| `action` | `created`, `updated`, `deleted`, `login_failed`, `exported`, ... |
| `entity_type`, `entity_id` | Model name + UUID |
| `changes` | Before/after diff of changed fields only; `PII_FIELDS` masked, secrets never stored |
| `ip`, `user_agent` | From the trusted proxy chain |
| `request_id` | Correlates with application logs (Part Q) |
| `meta` | Context: active role, export filters, record count, reason |

Rules:
1. **Append-only**: the application DB user has INSERT and SELECT only on audit tables (no UPDATE/DELETE); no UI to edit or delete entries.
2. **Tamper resistance**: at least one of — hash chain (`hash = H(prev_hash + entry)`), periodic export to write-once/off-host storage, or shipping to a separate log system. Record which one in `dev-docs/architecture/`.
3. **Retention**: keep for `AUDIT_RETENTION_DAYS` (default 365, or longer if law requires), then archive or purge via a scheduled job that is itself audited.
4. Write the audit entry in the same transaction as the change, or via a reliable outbox, so a committed change always has its entry.
5. **Viewer**: Super Admin (or an `audit.view` permission) gets a read-only viewer with filters (actor, entity, action, date range) and export; viewing PII in the viewer follows Part K masking.
6. Do not duplicate: framework request logs and security monitoring (Part Q) are separate from the business audit trail.

## 3. Soft delete (`SOFT_DELETE`)

- Business entities are soft-deleted (`deleted_at`, `deleted_by`); default queries exclude them.
- Unique constraints account for soft-deleted rows with a partial index or generated column, as specified in `coding-standards/10-database-standards.md` Section 2 (a plain composite with `deleted_at` does not work).
- Restore is a permissioned, audited action. Hard delete happens only in the cases listed in `coding-standards/10-database-standards.md` Section 2 (retention job, privacy erasure, or an explicit owner instruction for specific records).
- Pure technical tables (cache, sessions, jobs, pivot tables without business meaning) MAY hard delete.

## 4. Framework examples

| Stack | Audit trail | Soft delete |
|---|---|---|
| Laravel | `owen-it/laravel-auditing` or `spatie/laravel-activitylog` + DB grants for append-only | `SoftDeletes` trait |
| Node | Prisma/TypeORM/Sequelize middleware or subscribers writing to an audit table | `deletedAt` + default scope / `paranoid: true` |
| Go | Repository layer writes audit rows in the same transaction | `gorm.DeletedAt` |
| Django | `django-auditlog` / `django-simple-history` | `django-safedelete` or a manager excluding deleted rows |

---
Back to [Security Baseline](./README.md)
