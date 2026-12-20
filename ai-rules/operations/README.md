# operations/ — Operations Documentation and Deploy Material

> **Type:** RULE (read-only)
> **Read when:** you build or change anything that needs setup on a server: queue workers, scheduler, cron, process manager, backup, monitoring, health check, TLS renewal, log rotation, webhooks, websockets.

A feature that needs server setup is not done until its operations material exists. Write it in the same batch as the feature.

## 1. Where things go

| What | Location | In git? |
|---|---|---|
| Operations **documentation** (what, why, how to install, verify, troubleshoot) | `prod-docs/docs/operations/{topic}.md` | No (root output folder) |
| Config files and scripts that must **ship with the code** (supervisor/systemd units, cron file, nginx vhost, logrotate, backup and deploy scripts) | `{apps}/deploy/{kind}/` | Yes |
| Short DevOps entry point for that folder | `{apps}/deploy/README.md` | Yes |
| Secret values | server `.env` / secret store; documented copies only in `prod-docs/credentials/` | No |

The old location `{apps}/docs/operations/` is removed. If you find it in an existing repo, move configs/scripts to `{apps}/deploy/` and documentation to `prod-docs/docs/operations/`, after the owner approves the move (structure change, `AGENTS.md` Section 9), in one commit, and note it in the report.

### `{apps}/deploy/` layout

```
{apps}/deploy/
├── README.md                    <- what is here, how to install, link "see prod-docs" (no hosts, IPs or secrets)
├── nginx/{app}.conf
├── supervisor/{app}-worker.conf     (or systemd/{app}-worker.service)
├── cron/{app}.cron
├── logrotate/{app}
├── backup/backup.sh
└── scripts/deploy.sh  healthcheck.sh
```

Everything in `{apps}/deploy/` is public to anyone with repo access: no passwords, tokens, keys, IP addresses, internal hostnames or connection strings. Scripts read values from the app's `.env` (`set -a; . "$APP_DIR/shared/.env"; set +a`) or from environment variables, and paths from variables (`APP_DIR`, `BACKUP_DIR`) with documented defaults.

## 2. Topics and templates

| Topic | Template | Doc output | Deploy material |
|---|---|---|---|
| Queue workers / long-running processes (supervisor, systemd, PM2, container) | [queue-workers.md](./_templates/queue-workers.md) | `prod-docs/docs/operations/queue-workers.md` | `deploy/supervisor/` or `deploy/systemd/` |
| Application scheduler (Laravel scheduler, node-cron, Celery beat, gocron) | [scheduler.md](./_templates/scheduler.md) | `…/scheduler.md` | `deploy/cron/` (single trigger entry) |
| Plain cron jobs | [cronjob.md](./_templates/cronjob.md) | `…/cronjob.md` | `deploy/cron/` |
| App backup (DB + files) | [backup.md](./_templates/backup.md) | section in `…/backup.md` ([prod-docs template](../prod-docs-templates/docs/operations/backup.md)) | `deploy/backup/` |
| Monitoring, metrics, alerts | [monitoring.md](./_templates/monitoring.md) | section in `…/monitoring.md` ([prod-docs template](../prod-docs-templates/docs/operations/monitoring.md)) | exporter/alert config if any |
| Health checks | [health-check.md](./_templates/health-check.md) | `…/health-check.md` | `deploy/scripts/healthcheck.sh` |
| TLS certificate renewal | [ssl-renewal.md](./_templates/ssl-renewal.md) | `…/ssl-renewal.md` | — (host-level) |
| Log rotation | [log-rotation.md](./_templates/log-rotation.md) | `…/log-rotation.md` | `deploy/logrotate/` |

Other topics (webhooks, websocket server, storage sync, cache warm-up) use the same section structure (Section 3) in `prod-docs/docs/operations/{topic}.md`.

Fleet-level rules for backup, monitoring and hardening are in [server-ops/](../server-ops/README.md); these templates must comply with them.

## 3. Required sections in every operations doc

1. **What and why** — service name, what breaks without it
2. **Prerequisites** — packages, users, directories, `.env` keys (names only)
3. **Install** — exact commands, copying from `{apps}/deploy/`
4. **Verify** — commands and expected output
5. **Operate** — start / stop / restart / update / remove
6. **Troubleshoot** — symptom → check → fix
7. **Timezone** — which clock it uses (see Section 5)

## 4. Who applies it

| `AUTO_SETUP_OPERATIONS` | `SERVER_ACCESS` | Behaviour |
|---|---|---|
| `false` (default) | any | Agent writes `deploy/` files and the doc; the owner applies them. Give the exact commands. |
| `true` | `maintenance` | Agent MAY apply on non-production and, after explicit owner approval for that operation, on production — following [server-ops/shared-host-rules.md](../server-ops/shared-host-rules.md) (backup, validate, apply to one target, verify). |
| `true` | `none` / `read-only` | Treated as `false`. |

Both flags live in `dev-docs/ai/PROJECT_CONFIG.md`.

## 5. Timezone

- Application schedules use `TIMEZONE` from `PROJECT_CONFIG.md` (set it in the app config, e.g. `APP_TIMEZONE`).
- System cron uses the server clock. Check with `timedatectl`. If the server runs UTC and the app runs local time, either set `CRON_TZ={TIMEZONE}` at the top of the cron file (cronie/Vixie-cron support varies — verify) or convert times and write both in the doc: `02:00 {TIMEZONE} = 19:00 UTC`.
- Logs and reports state the zone explicitly.

## 6. Pre-production checklist

- [ ] Every background process, schedule and cron job has a doc and deploy material
- [ ] Backup job installed, ran once, restore tested
- [ ] Health endpoint live and monitored externally
- [ ] TLS auto-renewal verified (`certbot renew --dry-run` or equivalent)
- [ ] Log rotation in place for app, worker and nginx logs
- [ ] Alerts reach the owner (test alert sent)
- [ ] No secret, IP or internal hostname in `{apps}/deploy/`
