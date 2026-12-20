# App Backup Job — {App Name}

> **Type:** TEMPLATE → output: `{apps}/deploy/backup/backup.sh` (+ cron entry in `deploy/cron/`), documented in `prod-docs/docs/operations/backup.md` (from [prod-docs-templates/docs/operations/backup.md](../../prod-docs-templates/docs/operations/backup.md))
> The app-side backup script. Fleet rules (two layers, retention, encryption, restore tests, decommissioning) are in [server-ops/backup-strategy.md](../../server-ops/backup-strategy.md) and override anything here.

## 1. Requirements for the script

- Reads credentials from the app's `.env` or a root-only option file — never hard-coded, never on the command line where `ps` can see them (use `MYSQL_PWD` / `PGPASSWORD` env vars or option files).
- Writes to `{BACKUP_DIR}` (default `/srv/backup/{app}/`), mode 700.
- Produces `{app}_db_{YYYYMMDD-HHMM}.sql.gz` (or `.dump`), `{app}_files_{…}.tar.gz` and a `.sha256` for each.
- Fails loudly: `set -euo pipefail`, non-zero exit on any error, an empty dump counts as failure.
- Applies layer-1 retention; uploads to layer 2 if configured (`BACKUP_REMOTE` in `.env`).
- Writes a one-line status (`OK`/`FAIL`, time, sizes) to a log that monitoring reads for "last successful backup".

## 2. Script skeleton (`{apps}/deploy/backup/backup.sh`)

```bash
#!/usr/bin/env bash
set -euo pipefail
APP_DIR="${APP_DIR:-/opt/{app}}"
BACKUP_DIR="${BACKUP_DIR:-/srv/backup/{app}}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
WEEKLY_RETENTION_DAYS="${WEEKLY_RETENTION_DAYS:-28}"
set -a; . "$APP_DIR/shared/.env"; set +a          # DB_HOST, DB_DATABASE, DB_USERNAME, DB_PASSWORD, BACKUP_REMOTE (optional)

TS="$(date +%Y%m%d-%H%M)"
umask 077; mkdir -p "$BACKUP_DIR"

# --- database (pick one) ---
MYSQL_PWD="$DB_PASSWORD" mysqldump -h "$DB_HOST" -u "$DB_USERNAME" --single-transaction --routines --triggers "$DB_DATABASE" \
  | gzip > "$BACKUP_DIR/{app}_db_$TS.sql.gz"
# PGPASSWORD="$DB_PASSWORD" pg_dump -h "$DB_HOST" -U "$DB_USERNAME" -Fc "$DB_DATABASE" > "$BACKUP_DIR/{app}_db_$TS.dump"

# --- files ---
tar -czf "$BACKUP_DIR/{app}_files_$TS.tar.gz" -C "$APP_DIR/shared" storage

# --- verify + checksum ---
for f in "$BACKUP_DIR"/{app}_*_"$TS".*; do
  [ -s "$f" ] || { echo "$(date -Is) FAIL empty $f" >> "$BACKUP_DIR/backup-status.log"; exit 1; }
  sha256sum "$f" > "$f.sha256"
done
gzip -t "$BACKUP_DIR/{app}_db_$TS.sql.gz"

# --- layer 2 (optional, encrypted remote) ---
if [ -n "${BACKUP_REMOTE:-}" ]; then
  rclone copy "$BACKUP_DIR" "$BACKUP_REMOTE" --include "{app}_*_$TS.*"
fi

# --- retention (layer 1: 7 daily + 4 weekly, server-ops/backup-strategy.md) ---
if [ "$(date +%u)" = "7" ]; then                     # Sunday: keep a weekly copy
  mkdir -p "$BACKUP_DIR/weekly"
  cp "$BACKUP_DIR"/{app}_*_"$TS".* "$BACKUP_DIR/weekly/"
fi
find "$BACKUP_DIR" -maxdepth 1 -name "{app}_*" -type f -mtime +"$RETENTION_DAYS" -delete
find "$BACKUP_DIR/weekly" -name "{app}_*" -type f -mtime +"$WEEKLY_RETENTION_DAYS" -delete 2>/dev/null || true

echo "$(date -Is) OK $(du -ch "$BACKUP_DIR"/{app}_*_"$TS".* | tail -1)" >> "$BACKUP_DIR/backup-status.log"
```

Container databases: replace the dump line with `docker exec {db_container} sh -c '…'` so credentials stay inside the container (see `deployment/maintenance/backup-procedure.md` Step 1).

## 3. Schedule

Add to `{apps}/deploy/cron/{app}.cron` (see [cronjob.md](./cronjob.md)), with `flock` and the time in both server clock and `{TIMEZONE}`.

## 4. Verify and restore test

```bash
sudo {APP_DIR}/current/deploy/backup/backup.sh && tail -1 {BACKUP_DIR}/backup-status.log
sha256sum -c {BACKUP_DIR}/{app}_db_*.sql.gz.sha256 | tail -1
# restore test into a scratch database (never production):
gunzip -c {BACKUP_DIR}/{app}_db_{TS}.sql.gz | mysql {scratch_db}
```

Record each restore test (date, file, result) in `prod-docs/docs/operations/backup.md`.

## 5. What to write in `prod-docs/docs/operations/backup.md`

Script path, schedule ({TIMEZONE}), `{BACKUP_DIR}`, retention, remote target name (not its secret), `.env` keys used, last restore test, restore procedure.
