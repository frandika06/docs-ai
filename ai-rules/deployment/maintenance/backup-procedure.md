# Production Backup Procedure (Maintenance Scope A)

> **Type:** RULE (read-only)
> **Read when:** executing maintenance Scope A, or the owner asks for a full production backup pulled to the workspace.

Scope A produces a complete, verified, offsite copy of production before any other maintenance work. Server-side automated backups ([server-ops/backup-strategy.md](../../server-ops/backup-strategy.md)) do not replace it; Scope A also proves those backups can be retrieved.

## Prerequisites

- [ ] `MAINTENANCE_ACTIVE: true` and `SERVER_ACCESS` ≥ `read-only` in `dev-docs/ai/PROJECT_CONFIG.md`
- [ ] Network prerequisite for the server is on (`prod-docs/docs/operations/ssh-access.md`)
- [ ] Free space: on the server ≥ 2 × expected dump size in `{BACKUP_DIR}`; locally in `backup/` (`df -h`)
- [ ] Database credentials available to the dump command without typing them on the command line (see Step 1)
- [ ] Safe time window agreed (dumps add load)

## Target list

| Item | Server source | Server temp | Local destination | Expected size |
|---|---|---|---|---|
| DB `{db_name}` | {container `{app}-db` / host DB} | `{BACKUP_DIR}/scope-a/` | `backup/{YYYY}/{app}/db/` | {…} |
| Application | `{APP_DIR}` | `{BACKUP_DIR}/scope-a/` | `backup/{YYYY}/{app}/app/` | {…} |
| Uploads / storage | `{APP_DIR}/shared/storage` | `{BACKUP_DIR}/scope-a/` | `backup/{YYYY}/{app}/files/` | {…} |

## Step 1 — Dump databases on the server

Credentials come from a root-only option file or the app's `.env` inside the container; never `-p{password}` on the command line.

```bash
ssh {server} 'mkdir -p {BACKUP_DIR}/scope-a && chmod 700 {BACKUP_DIR}/scope-a'

# MySQL / MariaDB (host install, credentials in /root/.my.cnf mode 600)
ssh {server} 'mysqldump --single-transaction --routines --triggers {db_name} | gzip > {BACKUP_DIR}/scope-a/{app}_db_$(date +%Y%m%d-%H%M).sql.gz'

# MySQL / MariaDB in a container — run in a shell on the server (the password stays inside the container's env)
docker exec {db_container} sh -c 'exec mysqldump --single-transaction --routines --triggers -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" "$MYSQL_DATABASE"' \
  | gzip > {BACKUP_DIR}/scope-a/{app}_db_$(date +%Y%m%d-%H%M).sql.gz

# PostgreSQL
ssh {server} 'docker exec {db_container} pg_dump -U {db_user} -Fc {db_name} > {BACKUP_DIR}/scope-a/{app}_db_$(date +%Y%m%d-%H%M).dump'
```

## Step 2 — Archive application and files on the server

```bash
ssh {server} 'tar -czf {BACKUP_DIR}/scope-a/{app}_app_$(date +%Y%m%d-%H%M).tar.gz \
  --exclude=node_modules --exclude=vendor --exclude="*/storage/logs/*" --exclude=".env" \
  -C $(dirname {APP_DIR}) $(basename {APP_DIR})'
ssh {server} 'tar -czf {BACKUP_DIR}/scope-a/{app}_files_$(date +%Y%m%d-%H%M).tar.gz -C {APP_DIR}/shared storage'
```

`.env` is excluded on purpose: its key names are recorded in `prod-docs/docs/production-readiness.md`, its values in `prod-docs/credentials/`.

## Step 3 — Checksums on the server

```bash
ssh {server} 'cd {BACKUP_DIR}/scope-a && sha256sum *.gz *.dump 2>/dev/null > SHA256SUMS && cat SHA256SUMS && ls -lh'
```

## Step 4 — Download and verify locally

```bash
mkdir -p backup/{YYYY}/{app}/{db,app,files}
rsync -av --progress {server}:{BACKUP_DIR}/scope-a/ backup/{YYYY}/{app}/incoming/
cd backup/{YYYY}/{app}/incoming && sha256sum -c SHA256SUMS        # macOS: shasum -a 256 -c SHA256SUMS
gzip -t *.gz && tar -tzf {app}_app_*.tar.gz > /dev/null            # archive integrity
```

Then move files into `db/`, `app/`, `files/` and keep `SHA256SUMS` alongside.

## Step 5 — Offsite copy (encrypted)

```bash
rclone copy backup/{YYYY}/{app}/ {remote}:{bucket-or-folder}/{app}/{YYYY}/ --progress     # remote configured with crypt, or encrypt first with age/gpg
rclone check backup/{YYYY}/{app}/ {remote}:{bucket-or-folder}/{app}/{YYYY}/
```

## Step 6 — Clean up the server temp folder

Only after Steps 4 and 5 succeeded:

```bash
ssh {server} 'rm -f {BACKUP_DIR}/scope-a/*.gz {BACKUP_DIR}/scope-a/*.dump {BACKUP_DIR}/scope-a/SHA256SUMS && rmdir {BACKUP_DIR}/scope-a'
```

## Step 7 — Restore test

Restore the database dump into a local or staging database of the same engine and major version, run a row-count check on key tables, and record the result. Mask personal data if the restored copy stays on a workstation (`security/part-k-data-protection-privacy.md`).

## Verification checklist

- [ ] Every database dumped; dump not empty; `gzip -t` / `pg_restore -l` passes
- [ ] Application and files archives readable (`tar -tzf`)
- [ ] Checksums match on server, local and offsite copies
- [ ] Offsite copy encrypted
- [ ] Server temp files removed
- [ ] Restore test done and recorded
- [ ] Scope A report written (`_template-scope-report.md`) with sizes and checksums (no IPs, no credentials)
