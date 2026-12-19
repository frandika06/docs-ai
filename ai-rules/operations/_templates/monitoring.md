# App Monitoring — {App Name}

> **Type:** TEMPLATE → output: monitoring section for this app in `prod-docs/docs/operations/monitoring.md` (from [prod-docs-templates/docs/operations/monitoring.md](../../prod-docs-templates/docs/operations/monitoring.md)); exporter/alert configs, if any, in `{apps}/deploy/monitoring/`
> What the application must provide so it can be monitored. Fleet rules (what is monitored, thresholds, alert anti-spam, long-term evidence) are in [server-ops/monitoring.md](../../server-ops/monitoring.md).

## 1. App-side requirements

| Requirement | Detail |
|---|---|
| Health endpoint | `GET /health` per [health-check.md](./health-check.md); used by the external uptime check |
| Structured logs | one line per event, JSON or key=value, with timestamp + zone, level, request id, user id (no PII values, no secrets) |
| Error tracking | unhandled exceptions reported to the error tracker or to a log that is alerted on; no stack traces to users |
| Metrics (optional) | `/metrics` (Prometheus format) bound to localhost or protected by auth / IP allow-list — never public |
| Queue / scheduler signals | backlog size, failed jobs count, last scheduler run timestamp |
| Backup signal | `backup-status.log` last `OK` line (see [backup.md](./backup.md)) |

## 2. Checks to register for this app

| Check | Target | Interval | Alert when | Channel |
|---|---|---|---|---|
| Uptime | `https://{domain}/health` from outside | 1 min | 2 consecutive failures | critical |
| TLS expiry | `{domain}` | daily | < 21 days | warning |
| Error rate | app/nginx logs | 5 min | 5xx > {2} % over 10 min | critical |
| Queue backlog | `{queue}` | 5 min | > {1000} jobs for 15 min | warning |
| Failed jobs | failed jobs table/log | 15 min | new failures > {10}/h | warning |
| Last backup | `backup-status.log` | hourly | no `OK` in 26 h | critical |
| Scheduler heartbeat | last run timestamp | 5 min | older than 5 min | warning |

Secrets for monitoring tools (webhook URLs, API keys) are `.env` keys (`MONITOR_WEBHOOK_URL`) with values in `prod-docs/credentials/`.

## 3. Stack examples

| Stack | Health | Metrics | Errors |
|---|---|---|---|
| Laravel | route `/health` or `/up` (built-in health route in recent versions), extended with DB/cache checks | `spatie/laravel-prometheus` or exporter | log channel + error tracker |
| Node / Nuxt / Next | route handler `/health` | `prom-client` | error tracker SDK |
| Go | `http.HandleFunc("/health", …)` | `prometheus/client_golang` | structured logger |
| Django / FastAPI | view/route `/health` | `django-prometheus` / `prometheus-fastapi-instrumentator` | error tracker SDK |

## 4. Verify

```bash
curl -fsS https://{domain}/health
curl -fsS http://127.0.0.1:{port}/metrics | head      # on the server only
```

Send one test alert per channel and record the date in `prod-docs/docs/operations/monitoring.md`.
