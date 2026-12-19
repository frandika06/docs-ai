# Log Rotation — {App Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/log-rotation.md` + `{apps}/deploy/logrotate/{app}`
> Unrotated logs are the most common cause of full disks. Retention must satisfy `AUDIT_RETENTION_DAYS` in `PROJECT_CONFIG.md` for audit/security logs and the hardening baseline ([server-ops/hardening-baseline.md](../../server-ops/hardening-baseline.md) H11, H14).

## 1. Logs

| Log | Path | Written by | Rotation | Keep |
|---|---|---|---|---|
| App | `{APP_DIR}/shared/logs/*.log` | app | daily (or app's own daily files) | {14} days |
| Worker / scheduler | `{APP_DIR}/shared/logs/worker.log` | supervisor/systemd | daily | {14} days |
| Backup status | `{BACKUP_DIR}/backup-status.log` | backup.sh | monthly | {12} months |
| nginx | `/var/log/nginx/{app}.*.log` | nginx | distro default (daily) | {30} days |
| Container stdout | docker json-file | docker | `max-size` / `max-file` | ~{50} MB per container |
| Audit trail | database table | app | retention job | `AUDIT_RETENTION_DAYS` |

## 2. `{apps}/deploy/logrotate/{app}`

```conf
{APP_DIR}/shared/logs/*.log {
    daily
    rotate 14
    compress
    delaycompress
    missingok
    notifempty
    copytruncate          # app keeps the file handle open; or use the framework's daily log files instead
    su {app-user} {app-user}
    create 0640 {app-user} {app-user}
}
```

Install and test:

```bash
sudo cp {APP_DIR}/current/deploy/logrotate/{app} /etc/logrotate.d/{app}
sudo logrotate -d /etc/logrotate.d/{app}      # dry run
sudo logrotate -f /etc/logrotate.d/{app}      # force once, then check files
```

## 3. Docker and journald (host-level, approval needed on shared hosts)

`/etc/docker/daemon.json` (applies to new containers; restarting docker affects every app on the host):

```json
{ "log-driver": "json-file", "log-opts": { "max-size": "10m", "max-file": "5" } }
```

Or per service in compose (no host restart needed):

```yaml
logging:
  driver: json-file
  options: { max-size: "10m", max-file: "5" }
```

journald: `SystemMaxUse=500M` in `/etc/systemd/journald.conf`; check with `journalctl --disk-usage`.

## 4. Verify

```bash
ls -lh {APP_DIR}/shared/logs/
du -sh /var/lib/docker/containers/*/*-json.log | sort -h | tail
journalctl --disk-usage
```

Logs MUST NOT contain secrets, tokens, passwords or full personal data (`PII_FIELDS` masked).
