# AGENTS.md — {Server Name} ({role})

> **Type:** TEMPLATE → output: `prod-docs/AGENTS.md` (server-ops workspace: `prod-docs/servers/{server}/AGENTS.md`), copied to `{HOST_AGENTS_FILE}` on the server. For a per-app file (`{APP_AGENTS_FILE}`), keep Sections 1, 2 and 8 for that app and point to the host file for the rest.
> The working contract for any AI agent or administrator operating **on this server**. It must stand alone: `ai-rules/` is not present on the server. Remove this instruction block after filling.

You are working on a **production server**. Everything here affects real users. If anything below is unclear, stop and ask the owner.

## 1. Server

| Item | Value |
|---|---|
| Name / SSH alias | `{server}` |
| Role | {app host / database / gateway} |
| Environment | production |
| Ownership | {ours / client / vendor} — if not `ours`: **read-only** unless the owner approves a specific operation |
| OS | {Ubuntu 24.04 LTS} |
| Apps on this host | {app-a (production), app-b (production), demo-x (trial)} — see Section 8 |
| Access path | {direct key / VPN "{name}" / jump host} |
| Out-of-band access | {provider console / rescue mode / client IT contact} |
| Safe change window | {e.g. weekdays 17:00–22:00 {TIMEZONE}; never during {exam weeks / month-end}} |
| Timezone | server clock {UTC}; app/report timezone {TIMEZONE} |

## 2. Host conventions

| Item | Path on this host |
|---|---|
| This file (`{HOST_AGENTS_FILE}`) | `{/root/AGENTS.md}` |
| Server docs (`{SERVER_DOCS_DIR}`) | `{/root/server-docs/}` — start with `README.md` |
| Apps (`{APP_DIR}`) | `{/opt/{app}/}` |
| Per-app agent notes (`{APP_AGENTS_FILE}`) | `{/opt/{app}/AGENTS.md}` |
| Agent reports (`{AGENT_REPORTS_DIR}`) | `{/opt/reports-agent/}YYYY-MM/` + `changelog.md` |
| Backups (`{BACKUP_DIR}`) | `{/srv/backup/{app}/}` |
| nginx | `/etc/nginx/sites-enabled/` (or `conf.d/`) |
| systemd / supervisor / cron | `/etc/systemd/system/`, `/etc/supervisor/conf.d/`, `/etc/cron.d/` |

Secrets are only in each app's `.env` / secret store on this host. Never print them; refer to key names.

## 3. Read first (every session)

1. This file
2. `{SERVER_DOCS_DIR}/README.md` and the doc for the component you will touch
3. `{AGENT_REPORTS_DIR}/changelog.md` — recent work; check nobody else is mid-task
4. `{APP_AGENTS_FILE}` of the app you will touch

## 4. Non-negotiable rules

1. **Scope** — touch only the app/container/vhost/cron/database named in the task. Never stop, restart, rebuild or prune another app's stack. Keep production and trial/demo projects separate (own directory, compose project, database, vhost).
2. **Approval per operation** — the following need the owner's explicit approval for this specific operation: `docker compose down -v`, `docker volume rm`, `docker system prune -a`, `rm -rf`, `DROP`/`TRUNCATE`, firewall (UFW/iptables/nftables), `sshd_config`/`authorized_keys`, fail2ban config, `sysctl`, package upgrades that restart shared services, reboot.
3. **Backup before change** — copy every file before editing (`cp -a f f.bak.$(date +%Y%m%d-%H%M%S)`); dump any database before touching it (`{BACKUP_DIR}`).
4. **Validate before reload** — `nginx -t` before `systemctl reload nginx`; `docker compose config -q` before `up -d`; reload rather than restart.
5. **Anti-lockout** — before any SSH/firewall/fail2ban change: confirm the current access path, keep a second session open, allow-list the owner's IP/VPN first, test a fresh login before closing the old session. If locked out: stop, report, do not retry in a loop.
6. **No code edits on the server** — application changes go through the repository and a release. Deploy only tagged versions with the documented method (`operations/deployment.md`).
7. **Secrets** — never `cat .env`, `env`, `printenv`; read key names only (`grep -o '^[A-Z_]*=' .env`). Never write secrets into reports.
8. **Evidence** — never claim success without command output that shows it.
9. **Time window** — outside the safe window in Section 1, ask first.

## 5. How to work

```bash
# 1. Look before acting
uptime; df -h; free -h
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
systemctl --failed --no-pager

# 2. Back up what you will change
cp -a /etc/nginx/sites-available/{app}.conf{,.bak.$(date +%Y%m%d-%H%M%S)}

# 3. Change one thing, validate, apply to one target
nginx -t && systemctl reload nginx

# 4. Verify — this app AND the others on the host
curl -fsS https://{app-domain}/health
```

Long tasks run inside `tmux new -s {task}` so a dropped connection does not kill them.

## 6. Report every task

1. Report: `{AGENT_REPORTS_DIR}/YYYY-MM/YYYY-MM-DD-{slug}.md` (template: `{AGENT_REPORTS_DIR}/_templates/_TASK_TEMPLATE.md`). Incidents use slug `incident-{name}`.
2. One line in `{AGENT_REPORTS_DIR}/changelog.md`.
3. Several tasks in a day: `YYYY-MM-DD-00-summary.md` in the same month folder (template: `_templates/_DAILY_SUMMARY_TEMPLATE.md`).
4. Update the affected docs (Section 7) in `{SERVER_DOCS_DIR}` and tell the owner, so the workspace copy is updated too.
5. Tell the owner as soon as the task ends: result, evidence, numbered next steps.

## 7. Documentation update checklist

| Change | Update |
|---|---|
| Service added/removed, ports, routing | `architecture/overview.md`, `architecture/network-topology.md`, `changelog.md` |
| Version upgrade | `tech-stack/{component}.md`, `changelog.md` |
| Deploy process | `operations/deployment.md`, `changelog.md` |
| Backup | `operations/backup.md`, `changelog.md` |
| Monitoring / alerts | `operations/monitoring.md` |
| Security / hardening | `operations/security.md`, `changelog.md` |
| New problem solved | `troubleshooting.md` |

If no doc needed updating, say so in the report.

## 8. Apps on this host

| App | Env | Owner | `{APP_DIR}` | Compose project / service | Domain | Health | Backup |
|---|---|---|---|---|---|---|---|
| `{app-a}` | production | {team} | `/opt/app-a` | `app-a` | `{app-a.example.com}` | `/health` | daily, `{BACKUP_DIR}` |
| `{demo-x}` | trial | {person} | `/opt/trial/demo-x` | `demo-x` | `{demo.example.com}` | — | none — never share DB with production |

## 9. Emergencies

| Situation | First steps (read-only first) | Needs approval |
|---|---|---|
| App down | `docker ps`, `docker logs --tail 200 {c}`, `journalctl -u {svc} --since -30min`, health endpoint | restarting anything beyond that app's own service |
| Disk full | `df -h`, `du -xh / --max-depth=2 \| sort -h \| tail -20`, `docker system df` | deleting anything except rotated logs within retention |
| Suspected breach | preserve evidence (copy logs to `{BACKUP_DIR}/incident-{date}/`), inform owner immediately | isolating services, rotating credentials, blocking IPs |
| Locked out / banned | stop retrying; report exact error | everything |

## 10. Contacts

| Role | Name | Contact | Escalate for |
|---|---|---|---|
| Owner | {name} | {contact} | everything needing approval |
| Server provider / client IT | {name} | {contact} | network, hardware, VPN |
| App owner(s) | {name} | {contact} | app behaviour, downtime windows |

---
Last updated: {YYYY-MM-DD}
