# Database Architecture — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/architecture/database.md`
> The database as built: connections, conventions, migrations, storage. The plan is in `planning/database.md`; standards in `coding-standards/13-database-standards.md`. Per-module tables are documented in `dev-docs/modules/{module}/database.md`.
> No hosts, usernames or passwords here — `.env` key names only.
> Update (T2): when a connection, a fundamental migration, a convention, or the storage setup changes.

## 1. Connections

| Connection | Driver + version | Database | `.env` keys | Purpose |
|---|---|---|---|---|
| `default` | {mariadb 11} | `{name}` | `DB_*` | primary |
| `{legacy}` | {…} | {…} | `{LEGACY_DB_*}` | read-only source |

Local engine and major version match production (`LOCAL_DB_ENGINE`).

## 2. Conventions in force

| Convention | Implementation | Exceptions |
|---|---|---|
| UUID primary keys (`ID_STRATEGY`) | {trait / column type} | {tables + reason} |
| Soft delete | {trait} on business entities | {…} |
| Audit columns | `created_by`, `updated_by`, `deleted_by` | |
| Audit trail | see `dev-docs/architecture/auth-and-access.md` Section 6 | |
| Naming | {snake_case plural tables, `{table}_id` FKs} | |
| Money / time | {decimal / integer minor units; UTC timestamps} | |

## 3. Migrations

| Path | Domain |
|---|---|
| `{database/migrations/}` | {core + modules} |

Rules after go-live: additive and reversible; backup before running in production; destructive changes need owner approval.

## 4. Cross-database access

{Cross-database queries, replication, sync jobs, eventual consistency, ownership of shared tables.}

## 5. File storage

| Disk | Driver | Visibility | Served via |
|---|---|---|---|
| `{private}` | {local / s3} | private (`UPLOAD_STORAGE`) | authorised route `{route}` |
| `{public}` | {…} | public | only non-sensitive assets |

## 6. Operational commands

| Task | Command | Notes |
|---|---|---|
| Migrate | `{…}` | `--force` only in the release SOP |
| Seed reference data | `{…}` | production-safe seeders only |
| Seed demo / test accounts | `{…}` | local and staging only |
| Backup / restore | see `prod-docs/docs/operations/backup.md` | |
