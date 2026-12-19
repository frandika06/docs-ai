# Monitoring and Logging — {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/monitoring.md`
> What is monitored on this server, where alerts go, and where logs are. Thresholds and alert hygiene follow `ai-rules/server-ops/monitoring.md`. App-side signals: `ai-rules/operations/_templates/monitoring.md`.

## 1. Tools

| Purpose | Tool | Location / URL | Access (credentials in) |
|---|---|---|---|
| External uptime + TLS expiry | {uptime service / Uptime Kuma on another host} | `{url}` | `prod-docs/credentials/monitoring.md` |
| Host resources | {Netdata / node-exporter + Prometheus / provider metrics} | `{url, auth required}` | same |
| Error tracking | {…} | `{url}` | same |
| Long-term evidence | monthly export → `reports/monitoring/` | | |

## 2. Checks

| Check | Target | Interval | Threshold | Severity | Channel |
|---|---|---|---|---|---|
| Uptime | `https://{app-a.example.com}/health` | 1 min | 2 fails | critical | {critical channel} |
| TLS expiry | `{app-a.example.com}` | daily | < 21 d / < 7 d | warning / critical | |
| Disk | `/`, `/var/lib/docker`, `{BACKUP_DIR}` | 5 min | > 80 % / > 90 % | warning / critical | |
| Memory / OOM | host | 5 min | < 10 % avail; any OOM | warning / critical | |
| CPU | host | 5 min | > 90 % for 10 min | warning | |
| Backup age | `backup-status.log` | hourly | > 26 h | critical | |
| Containers | restart count | 5 min | > 3 in 10 min | warning | |

Dedup: re-notify every {60} min; host-down suppresses app alerts; resolved notifications on. Last test alert sent: {YYYY-MM-DD}.

## 3. Alert channels

| Channel | Used for | Recipients | Secret reference |
|---|---|---|---|
| {chat webhook} | critical | owner, on-call | `prod-docs/credentials/monitoring.md` |
| {email digest} | warnings (daily) | owner | |

## 4. Logs

| Log | Location | Rotation / retention |
|---|---|---|
| App | `{APP_DIR}/shared/logs/` | `operations/log-rotation.md` |
| nginx | `/var/log/nginx/` | 30 days |
| Containers | `docker logs {c}` | json-file 10m × 5 |
| System | `journalctl` | `SystemMaxUse={500M}` |
| Auth / SSH | `/var/log/auth.log` | distro default |

```bash
# useful queries
awk '$9 ~ /^5/' /var/log/nginx/{app}.access.log | tail          # 5xx (default combined format)
journalctl -u ssh --since today | grep -c 'Failed password'
docker logs --since 1h {c} 2>&1 | grep -iE 'error|exception' | tail
```

## 5. Monthly evidence

Written to `reports/monitoring/{YYYY-MM}-{server}.md` (workspace): uptime %, outages (start, duration, cause category incl. our own faults), resource trends, alert counts.

---
Last updated: {YYYY-MM-DD}
