# Backup and Recovery — {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/backup.md`
> What is backed up on this server, where, how often, and how to restore. Must meet `ai-rules/server-ops/backup-strategy.md` (two layers + monthly cold copy, encryption, checksums, restore tests). App backup scripts: `ai-rules/operations/_templates/backup.md`.

## 1. Backup matrix

| App / item | Method | Schedule ({TIMEZONE}) | Layer 1 (`{BACKUP_DIR}`) | Layer 2 (offsite) | Cold copy | Retention | Encrypted |
|---|---|---|---|---|---|---|---|
| `{app-a}` DB | `deploy/backup/backup.sh` (dump) | daily 01:30 | `/srv/backup/app-a/` | `{remote name}:{path}` | monthly, owner disk | 7d / 30d+12m / 12m | layer 2 + cold |
| `{app-a}` files | same script (tar) | daily 01:30 | same | same | monthly | same | same |
| Server configs (`/etc/nginx`, `/etc/cron.d`, compose files) | `{tar}` | weekly | `/srv/backup/_host/` | same | monthly | 4 weeks | |

Excluded on purpose: `.env` files (values are in `prod-docs/credentials/`), logs, `vendor/`, `node_modules/`, docker images.

## 2. Jobs

| Job | Installed at | Runs as | Log / status | Alert |
|---|---|---|---|---|
| `{app-a} backup` | `/etc/cron.d/{app-a}` | root | `{BACKUP_DIR}/backup-status.log` | no `OK` in 26 h → {channel} |

Offsite remote: `{rclone remote name}` (type {S3-compatible / cloud drive}, crypt: {yes}); credentials: `prod-docs/credentials/backup.md`.

## 3. Verify (weekly, read-only)

```bash
tail -3 {BACKUP_DIR}/backup-status.log
ls -lh {BACKUP_DIR} | tail
sha256sum -c {BACKUP_DIR}/{app}_db_{TS}.sql.gz.sha256
rclone lsl {remote}:{path} | tail          # offsite copy present
```

## 4. Restore procedures (owner approval for production)

### Database

```bash
# 1. backup current state first
# 2. restore into a scratch DB and check
gunzip -c {BACKUP_DIR}/{app}_db_{TS}.sql.gz | docker exec -i {db_container} sh -c 'exec mysql -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" {scratch_db}'
# 3. after checks: switch / import into production (maintenance mode on)
```

### Files

```bash
tar -xzf {BACKUP_DIR}/{app}_files_{TS}.tar.gz -C {APP_DIR}/shared/ --keep-newer-files    # or into a temp dir first
```

### Whole server

Provision → hardening baseline → restore host configs → deploy tag per `deployment.md` → restore DB + files → DNS/TLS → smoke test. Target RTO: {4 h}.

## 5. Restore tests

| Date | App | Backup file | Target | Result | Duration | By |
|---|---|---|---|---|---|---|
| {YYYY-MM-DD} | `{app-a}` | `{file}` | scratch DB | rows match / app boots | {12 min} | {name} |

## 6. Cold copies

| Month | Media | Contents | Checksums verified | Held by |
|---|---|---|---|---|
| {YYYY-MM} | {external disk label} | all apps, layer 2 snapshot | yes | owner |

---
Last updated: {YYYY-MM-DD}
