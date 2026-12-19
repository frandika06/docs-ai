# Application Scheduler — {App Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/scheduler.md` + trigger entry in `{apps}/deploy/cron/{app}.cron`
> For schedules defined inside the application (Laravel scheduler, node-cron, Celery beat, APScheduler, gocron). For stand-alone cron jobs use [cronjob.md](./cronjob.md).

## 1. What and why

| Item | Value |
|---|---|
| Framework / package | {Laravel scheduler / node-cron / Celery beat / gocron} |
| Trigger | {one cron entry every minute / long-running process / container service} |
| App timezone | `{TIMEZONE}` from `PROJECT_CONFIG.md` (`APP_TIMEZONE` or equivalent) |
| Server timezone | `{UTC}` (`timedatectl`) |
| Overlap protection | {`withoutOverlapping()` / lock / single instance} |
| Multi-server | {runs on one server only: `onOneServer()` / leader lock / single scheduler container} |

## 2. Scheduled tasks

Keep this table in sync with the code (`php artisan schedule:list`, scheduler module, beat schedule).

| Task | Schedule ({TIMEZONE}) | Purpose | On failure |
|---|---|---|---|
| `{cleanup:expired-sessions}` | daily 02:00 | {…} | {logged + alert} |
| `{reports:weekly}` | Mon 06:00 | {…} | {email owner} |
| `{backup:run}` | daily 01:30 | {see backup.md} | {alert} |

## 3. Trigger by stack

| Stack | Trigger |
|---|---|
| Laravel | `* * * * * {app-user} cd {APP_DIR}/current && php artisan schedule:run >> /dev/null 2>&1` in `/etc/cron.d/{app}` |
| Node (node-cron) | scheduler runs inside a long-running process managed like a worker ([queue-workers.md](./queue-workers.md)); exactly **one** instance |
| Python (Celery beat) | `celery -A {project} beat` as a single supervised process |
| Go (gocron) | started from `main()`; ensure only one replica runs schedules (env flag `SCHEDULER_ENABLED=true` on one instance) |
| Containers | dedicated `scheduler` service (`command: php artisan schedule:work` or equivalent), replicas = 1 |

`{apps}/deploy/cron/{app}.cron` (Laravel example, for `/etc/cron.d/`):

```cron
# {app} scheduler trigger — installed to /etc/cron.d/{app}
SHELL=/bin/bash
PATH=/usr/local/bin:/usr/bin:/bin
* * * * * {app-user} cd {APP_DIR}/current && php artisan schedule:run >> /dev/null 2>&1
```

## 4. Install

```bash
sudo cp {APP_DIR}/current/deploy/cron/{app}.cron /etc/cron.d/{app}
sudo chmod 644 /etc/cron.d/{app}      # cron.d files must not be group/world-writable
```

## 5. Verify

```bash
php artisan schedule:list                   # or the framework equivalent
grep CRON /var/log/syslog | tail            # trigger fires every minute (Debian/Ubuntu)
tail -n 50 {APP_DIR}/shared/logs/{app}.log
```

Confirm the "next due" times are in `{TIMEZONE}`.

## 6. Troubleshoot

| Symptom | Check | Fix |
|---|---|---|
| Nothing runs | cron entry present? user exists? | reinstall `/etc/cron.d/{app}`; file mode 644, ends with newline |
| Runs at wrong hour | app vs server timezone | set app timezone to `TIMEZONE`; document conversion |
| Runs twice | two servers or two scheduler containers | `onOneServer()` / single replica / leader lock |
| Overlapping runs | long task + short interval | `withoutOverlapping()` or a lock |
