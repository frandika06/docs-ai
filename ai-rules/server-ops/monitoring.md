# Monitoring (Fleet Level)

> **Type:** RULE (read-only)
> **Read when:** setting up or changing monitoring/alerting, triaging alert noise, preparing a provider or vendor evaluation.

Per-server setup is documented in `prod-docs/servers/{server}/docs/operations/monitoring.md` ([template](../prod-docs-templates/docs/operations/monitoring.md)). App-side health and metrics endpoints follow [operations/_templates/monitoring.md](../operations/_templates/monitoring.md) and [operations/_templates/health-check.md](../operations/_templates/health-check.md). Fleet overview lives in `prod-docs/shared/monitoring.md`.

## 1. What MUST be monitored

| Signal | Check | Default alert threshold |
|---|---|---|
| Uptime | HTTPS check of each production URL and its health endpoint, from **outside** the host | 2 consecutive failures (1-minute interval) |
| TLS certificate | expiry date of every public hostname | < 21 days (warning), < 7 days (critical) |
| CPU | sustained load | > 90 % for 10 min |
| Memory | available memory, OOM kills | < 10 % for 10 min; any OOM kill |
| Disk | per mount, incl. `/var/lib/docker` and `{BACKUP_DIR}` | > 80 % warning, > 90 % critical |
| Backups | age of the newest successful backup per app | > 26 h for daily backups |
| Containers / services | restart loops, unhealthy status | > 3 restarts in 10 min |
| Domain | domain registration expiry (if we manage the domain) | < 30 days |

Tools are a project choice (e.g. an external uptime service, Uptime Kuma, Prometheus + Alertmanager, Netdata, provider monitoring). External uptime checks are REQUIRED because a host cannot report its own outage.

## 2. Alert hygiene (anti-spam)

1. **Deduplicate** — one alert per incident, not one per check interval. Use "alert after N failures" and "re-notify every {60} min" rather than per-check notifications.
2. **Group** — group alerts per server; a host-down alert suppresses the app-down alerts on that host.
3. **Recover message** — always send a resolved notification so the owner knows it ended.
4. **Quiet hours** — non-critical alerts MAY be batched into a daily digest; critical (down, cert < 7 days, disk > 90 %, backup missing) always notify.
5. **Route** — one channel for critical, one for warnings/digest. Record channels in `prod-docs/shared/monitoring.md` (webhook URLs and tokens in `prod-docs/credentials/`).
6. **Review** — an alert that fired more than 5 times in a month without action is either a real problem (create a task) or a bad threshold (tune it and record the change).

## 3. Long-term evidence (provider and vendor evaluation)

Monitoring data is also evidence when discussing service quality with a hosting provider, data centre, network vendor or client IT team.

- Keep uptime and incident history for at least **13 months** (export monthly if the tool keeps less).
- Monthly, write `reports/monitoring/{YYYY-MM}-{server-or-provider}.md`: uptime %, number and duration of outages, root cause category (provider network, power, our app, our config, unknown), response time p50/p95 if available, resource trends, notable alerts.
- Mark outages caused by us honestly; an evaluation is only credible if our own faults are included.
- Attach raw exports or screenshots under `.artifacts/monitoring/{YYYY-MM}/`.

## 4. Changing monitoring

Adding an agent/exporter on a host is a change: follow [shared-host-rules.md](./shared-host-rules.md), bind exporters to localhost or the private network, never expose dashboards publicly without authentication.
