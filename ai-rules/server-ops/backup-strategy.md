# Backup Strategy (Fleet Level)

> **Type:** RULE (read-only)
> **Read when:** designing backups for a server or app, checking that backups work, restoring, or decommissioning an app.

Per-server details (what, where, schedule, restore commands) are documented in `prod-docs/servers/{server}/docs/operations/backup.md` from [prod-docs-templates/docs/operations/backup.md](../prod-docs-templates/docs/operations/backup.md). App-side backup scripts are described in [operations/_templates/backup.md](../operations/_templates/backup.md). This file sets the rules they must meet.

## 1. Two layers plus a cold copy

| Layer | What | Where | Frequency | Owner |
|---|---|---|---|---|
| **1. Server-side automated** | DB dumps, uploaded files, app config (without secrets), compose files | `{BACKUP_DIR}` on the same host (e.g. `/srv/backup/{app}/`) | daily (DB), daily or weekly (files) | cron / systemd timer on the host |
| **2. Offsite / cloud** | copy of layer 1 | object storage or cloud drive (e.g. S3-compatible bucket, `rclone` remote), different provider or region from the server | after each layer-1 run | same job, or a pull job from another host |
| **Cold copy** | monthly snapshot of layer 2 | offline disk held by the owner (`backup/` in the workspace or an external drive) | monthly | owner, assisted by the agent |

A backup that exists only on the server it protects is **not** a backup.

## 2. Requirements

| Item | Rule |
|---|---|
| Retention (default) | layer 1: 7 daily + 4 weekly; layer 2: 30 daily + 12 monthly; cold: 12 monthly. Record deviations in the server's `backup.md`. |
| Naming | `{app}_{db\|files}_{YYYYMMDD-HHMM}.{sql.gz\|tar.gz}` plus `.sha256` |
| Integrity | write a SHA-256 checksum next to every file; verify after every copy (`sha256sum -c`) |
| Encryption | layer 2 and cold copies MUST be encrypted at rest (e.g. `age`, `gpg`, `rclone crypt`, bucket SSE). Keys/passphrases live in `prod-docs/credentials/`, never next to the backup. |
| Credentials | scripts read DB credentials from the app's `.env` or a root-only option file (`~/.my.cnf`, `.pgpass`, mode 600). Never on the command line, never in the script. |
| Consistency | MySQL/MariaDB `--single-transaction --routines --triggers`; PostgreSQL `pg_dump -Fc`; containers: dump via `docker exec`, do not copy live data directories |
| Permissions | `{BACKUP_DIR}` mode 700, owned by root or a backup user |
| Monitoring | a failed or missing backup MUST alert (see [monitoring.md](./monitoring.md)); "last successful backup" age is a monitored metric |
| Restore test | at least quarterly per production app (monthly for critical apps): restore into a scratch database/container, run a row-count or app smoke check, record the result |

## 3. Restore

1. Owner approval for any restore into production.
2. Take a fresh backup of the current (broken) state first.
3. Restore into a scratch target, verify, then switch or import.
4. Report with backup file name, checksum, duration, data loss window (time between backup and incident).

## 4. Decommissioning an app

Never just delete. Archive, verify, then drop with approval.

1. **Freeze** — put the app in maintenance mode or stop public access; note the date.
2. **Archive** with the standard layout:

   ```
   {BACKUP_DIR}/_decommissioned/{app}_{YYYYMMDD}/
   ├── README.md          <- what the app was, owner, domain, stack, why decommissioned, restore steps
   ├── app/               <- code snapshot (git bundle or tarball) + compose/nginx/cron/systemd configs
   ├── db/                <- full dumps per database + .sha256
   ├── files/             <- uploads / storage + .sha256
   └── env-keys.txt       <- list of .env KEY NAMES only (values go to prod-docs/credentials/)
   ```
3. **Copy offsite and cold** — layer 2 + cold copy, verify checksums at both destinations.
4. **Request approval** — show the owner the archive listing, sizes and checksums.
5. **Drop** (approved) — stop containers for that compose project only, remove its vhost (`nginx -t` + reload), cron entries, DNS (owner), database and DB user, then app directory. Never `docker compose down -v` on a shared directory.
6. **Record** — server `docs/changelog.md`, `prod-docs/inventory.md` (remove app), report in `reports/task/YYYY-MM/`.
