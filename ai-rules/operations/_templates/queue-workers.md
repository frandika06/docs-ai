# Queue Workers — {App Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/queue-workers.md` + config in `{apps}/deploy/supervisor/` (or `deploy/systemd/`)
> Covers queue workers and any long-running process (supervisor, systemd, PM2, or a container). Remove the variants you do not use. No secrets in this file or in `deploy/`.

## 1. What and why

| Item | Value |
|---|---|
| Process | {e.g. queue worker for notifications and exports} |
| Command | `{php artisan queue:work redis --sleep=3 --tries=3 --max-time=3600}` |
| Run as user | `{www-data / app user}` |
| Instances | `{2}` |
| Manager | {supervisor / systemd / PM2 / container service} |
| If it stops | {emails not sent, exports never finish} |
| `.env` keys used | `QUEUE_CONNECTION`, `REDIS_HOST`, `REDIS_PASSWORD` (names only) |

## 2. Variant A — supervisor

`{apps}/deploy/supervisor/{app}-worker.conf`:

```ini
[program:{app}-worker]
process_name=%(program_name)s_%(process_num)02d
directory={APP_DIR}/current
command=/usr/bin/php artisan queue:work redis --sleep=3 --tries=3 --max-time=3600
user={app-user}
numprocs=2
autostart=true
autorestart=true
stopasgroup=true
killasgroup=true
stopwaitsecs=3600          ; longer than the longest job, for graceful shutdown
redirect_stderr=true
stdout_logfile={APP_DIR}/shared/logs/worker.log
```

Install:

```bash
sudo cp {APP_DIR}/current/deploy/supervisor/{app}-worker.conf /etc/supervisor/conf.d/
sudo supervisorctl reread && sudo supervisorctl update
sudo supervisorctl status '{app}-worker:*'
```

## 3. Variant B — systemd

`{apps}/deploy/systemd/{app}-worker@.service`:

```ini
[Unit]
Description={App} queue worker %i
After=network.target

[Service]
User={app-user}
WorkingDirectory={APP_DIR}/current
ExecStart=/usr/bin/php artisan queue:work redis --sleep=3 --tries=3 --max-time=3600
Restart=always
RestartSec=5
KillSignal=SIGTERM
TimeoutStopSec=3600

[Install]
WantedBy=multi-user.target
```

```bash
sudo cp {APP_DIR}/current/deploy/systemd/{app}-worker@.service /etc/systemd/system/
sudo systemd-analyze verify /etc/systemd/system/{app}-worker@.service
sudo systemctl daemon-reload && sudo systemctl enable --now {app}-worker@1 {app}-worker@2
```

## 4. Variant C — container / PM2

| Stack | Pattern |
|---|---|
| Docker Compose | separate service using the app image: `command: php artisan queue:work …`, `restart: unless-stopped`, memory limit set |
| Node (PM2) | `pm2 start ecosystem.config.js --only {app}-worker && pm2 save`; ecosystem file in `deploy/pm2/` |
| Python (Celery) | `celery -A {project} worker -l info` under supervisor/systemd as above |

## 5. Deploy hook

Workers hold old code in memory. After every deploy: `php artisan queue:restart` (Laravel), `supervisorctl restart '{app}-worker:*'`, `systemctl restart {app}-worker@*`, or `docker compose up -d {worker-service}`. This is part of [workflow/03-release-sop.md](../../workflow/03-release-sop.md) step 5.

## 6. Verify

```bash
sudo supervisorctl status '{app}-worker:*'      # RUNNING, uptime increasing
tail -n 50 {APP_DIR}/shared/logs/worker.log
{php artisan queue:monitor redis:default --max=100}   # backlog check, if available
```

## 7. Operate

| Action | supervisor | systemd |
|---|---|---|
| Restart | `supervisorctl restart '{app}-worker:*'` | `systemctl restart '{app}-worker@*'` |
| Stop | `supervisorctl stop '{app}-worker:*'` | `systemctl stop '{app}-worker@*'` |
| Remove | stop, delete conf, `reread && update` | `disable --now`, delete unit, `daemon-reload` |

## 8. Troubleshoot

| Symptom | Check | Fix |
|---|---|---|
| `FATAL` / `BACKOFF` | `supervisorctl tail {app}-worker:{app}-worker_00 stderr` | wrong path/user, missing extension |
| Restarts constantly | app log, `dmesg \| grep -i oom` | memory limit, `--max-jobs`/`--max-time` |
| Jobs stuck | backlog grows, failed jobs table | worker not restarted after deploy; queue connection in `.env` |
| Timezone in job output wrong | app timezone config | set to `TIMEZONE` from `PROJECT_CONFIG.md` |
