# {Component Name} — {Technology}

> **Type:** TEMPLATE → output: `prod-docs/docs/tech-stack/{component}.md` (one per app, database, proxy, cache, …)
> Everything needed to operate one component on this server. Remove sections that do not apply. No secret values: `.env` key names and `prod-docs/credentials/` references only.

## 1. Overview

| Item | Value |
|---|---|
| Purpose | {what it does, who uses it} |
| Type | {app / database / proxy / cache / worker} |
| Owner | {team / client / vendor} |
| Environment | {production / staging / trial} |
| Version | {v{X.Y.Z} / engine version} |
| Repository | {git remote — or "n/a"} |
| Location | `{APP_DIR}` |
| Domain(s) | `{…}` |

## 2. Runtime

| Item | Value |
|---|---|
| Language / framework | {PHP 8.3 / Laravel 12} |
| Runs as | {container `{name}` from image `{registry}/{app}:v{X.Y.Z}` / systemd unit / supervisor program} |
| User | {app-user} |
| Compose project / file | `{project}` / `{APP_DIR}/docker-compose.yml` |
| Resource limits | {cpus: 1.0, memory: 1g} |
| Restart policy | {unless-stopped} |
| Healthcheck | `{GET /health}` |

## 3. Configuration

| File / source | Path | Notes |
|---|---|---|
| Environment | `{APP_DIR}/shared/.env` (mode 600) | keys listed below |
| nginx vhost | `/etc/nginx/sites-available/{app}.conf` | from `{apps}/deploy/nginx/` |
| Other | `{…}` | |

`.env` keys (names only): `APP_ENV`, `APP_URL`, `DB_*`, `REDIS_*`, `MAIL_*`, `{…}`.

## 4. Storage

| Data | Path / volume | Size (date) | Backed up |
|---|---|---|---|
| Uploads | `{APP_DIR}/shared/storage` | {…} | yes, daily |
| DB data | volume `{app}-db` | {…} | via dump, not volume copy |
| Logs | `{APP_DIR}/shared/logs` | {…} | no (rotated) |

## 5. Network

| Port | Bind | Consumers |
|---|---|---|
| `{8080}` | 127.0.0.1 | nginx |

Docker networks: `{app}_internal` (app ↔ db ↔ redis), `{proxy}` (nginx ↔ app).

## 6. Database (if applicable)

| Item | Value |
|---|---|
| Engine / version | {MariaDB 11.4} |
| Database / user | `{db_name}` / `{db_user}` (least privilege; credentials: `prod-docs/credentials/{app}-db.md`) |
| Migrations | `{php artisan migrate --force}` — only during deploy step 5 |
| Connection limit / pool | {…} |

## 7. Deploy and rollback

Method {A / B / C}; procedure in `operations/deployment.md`. Component-specific post-deploy steps:

```bash
{php artisan migrate --force && php artisan optimize && php artisan queue:restart}
```

## 8. Monitoring and logs

| Signal | Where |
|---|---|
| Health | `https://{domain}/health` |
| App log | `{APP_DIR}/shared/logs/{app}.log` / `docker logs {c}` |
| Errors | {error tracker / log alert} |
| Metrics | {…} |

## 9. Backup and restore

What, schedule and restore: `operations/backup.md` § {app}. Quick restore check:

```bash
{gunzip -c {BACKUP_DIR}/{app}_db_{TS}.sql.gz | head}
```

## 10. Known issues and tuning

| Issue / setting | Detail | Reference |
|---|---|---|
| {…} | {…} | `troubleshooting.md` § {…} |

## 11. Useful commands

```bash
docker compose -p {project} ps
docker compose -p {project} logs --tail 100 {service}
docker compose -p {project} exec {service} {cli} --version
```

---
Last updated: {YYYY-MM-DD}
