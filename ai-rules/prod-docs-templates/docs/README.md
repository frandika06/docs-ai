# Server Documentation — {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/README.md` (copied to `{SERVER_DOCS_DIR}/README.md`)
> Index and one-page quick reference. Keep it short; details belong in the linked files.

## 1. Quick reference

| Item | Value |
|---|---|
| Server / SSH alias | `{server}` |
| Role / environment | {app host} / production |
| Ownership | {ours / client / vendor} |
| OS / kernel | {Ubuntu 24.04} / `{uname -r}` |
| Resources | {4 vCPU, 8 GB RAM, 100 GB disk} |
| Agent contract | `{HOST_AGENTS_FILE}` |
| Timezone | server {UTC}; app/reports {TIMEZONE} |

### Apps

| App | Env | `{APP_DIR}` | Domain | Stack doc | Deploy method |
|---|---|---|---|---|---|
| `{app-a}` | production | `/opt/app-a` | `{app-a.example.com}` | [tech-stack/app-a.md](./tech-stack/{app-a}.md) | {A git tag / B artifact / C image} |

### Data stores

| Store | Engine / version | Where | Used by | Backup |
|---|---|---|---|---|
| `{app_a_db}` | {MariaDB 11} | {container `app-a-db` / host} | app-a | daily → [operations/backup.md](./operations/backup.md) |

## 2. Index

| Need | File |
|---|---|
| What runs where, data flow | [architecture/overview.md](./architecture/overview.md) |
| Ports, firewall, DNS, TLS, routing | [architecture/network-topology.md](./architecture/network-topology.md) |
| One component in depth | `tech-stack/{component}.md` |
| Deploy and rollback | [operations/deployment.md](./operations/deployment.md) |
| Server ↔ git access | [operations/repository-access.md](./operations/repository-access.md) |
| Agent ↔ server access | `operations/ssh-access.md` |
| Backup and restore | [operations/backup.md](./operations/backup.md) |
| Monitoring, alerts, logs | [operations/monitoring.md](./operations/monitoring.md) |
| Hardening and security controls | [operations/security.md](./operations/security.md) |
| Workers, scheduler, cron, health, TLS renewal, log rotation | `operations/{topic}.md` |
| Handover facts from development | `production-readiness.md` |
| Known problems and fixes | [troubleshooting.md](./troubleshooting.md) |
| What changed and when | [changelog.md](./changelog.md) |
| Agent task history | `{AGENT_REPORTS_DIR}/changelog.md` |

## 3. Everyday commands (read-only)

```bash
uptime; df -h; free -h
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
docker stats --no-stream
systemctl --failed --no-pager
ss -tlnp
journalctl -p err --since today --no-pager | tail -50
curl -fsS https://{app-domain}/health
```

## 4. Contacts

| Role | Name | Contact |
|---|---|---|
| Owner | {name} | {contact} |
| Provider / client IT | {name} | {contact} |

---
Last updated: {YYYY-MM-DD}
