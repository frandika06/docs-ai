# Cron Jobs — {App Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/cronjob.md` + entries in `{apps}/deploy/cron/{app}.cron`
> For stand-alone system cron jobs (scripts, maintenance commands). Application-defined schedules use [scheduler.md](./scheduler.md). Prefer `/etc/cron.d/{app}` files over editing user crontabs: they are versioned in `deploy/` and do not touch other apps' entries.

## 1. Jobs

| Job | Schedule (server clock) | = {TIMEZONE} | Command | User | Log | On failure |
|---|---|---|---|---|---|---|
| {DB backup} | `30 18 * * *` | 01:30 | `{APP_DIR}/current/deploy/backup/backup.sh` | root | `{APP_DIR}/shared/logs/backup.log` | alert (see backup.md) |
| {cleanup temp exports} | `0 19 * * *` | 02:00 | `{…}` | {app-user} | {…} | log only |

## 2. File

`{apps}/deploy/cron/{app}.cron`:

```cron
# {app} cron jobs — installed to /etc/cron.d/{app}. Server clock: {UTC}. App timezone: {TIMEZONE}.
SHELL=/bin/bash
PATH=/usr/local/bin:/usr/bin:/bin
MAILTO=""
30 18 * * * root {APP_DIR}/current/deploy/backup/backup.sh >> {APP_DIR}/shared/logs/backup.log 2>&1
```

Rules: absolute paths; explicit user column; output redirected to a rotated log; wrap long jobs in `flock -n /run/lock/{app}-{job}.lock` to prevent overlap; no secrets on the command line (scripts read `.env`).

## 3. Install / update / remove

```bash
sudo cp {APP_DIR}/current/deploy/cron/{app}.cron /etc/cron.d/{app} && sudo chmod 644 /etc/cron.d/{app}
sudo rm /etc/cron.d/{app}        # remove (approval required on production)
```

If a job must live in a user crontab, back it up first: `crontab -l > {BACKUP_DIR}/crontab-$(date +%Y%m%d-%H%M).txt`. Never replace a whole crontab with `crontab file` on a shared host.

## 4. Verify

```bash
cat /etc/cron.d/{app}
grep CRON /var/log/syslog | grep {app} | tail          # Debian/Ubuntu; RHEL: /var/log/cron
{run the command once by hand as the same user}        # sudo -u {app-user} …
```

## 5. Troubleshoot

| Symptom | Fix |
|---|---|
| Job never runs | file mode 644, owned by root, name without dots, trailing newline, user column present |
| `command not found` | absolute paths or `PATH=` line |
| Works by hand, fails in cron | cron has a minimal environment: load `.env` inside the script |
| Wrong time | server clock vs `TIMEZONE` — see `operations/README.md` Section 5 |

Cron expression reference: `minute hour day-of-month month day-of-week` (e.g. `*/5 * * * *` every 5 min, `0 2 * * 1` Mondays 02:00).
