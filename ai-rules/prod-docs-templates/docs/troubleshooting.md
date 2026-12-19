# Troubleshooting — {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/troubleshooting.md`
> Known problems on **this** server and how they were solved. Start with the generic playbook below; add a server-specific entry every time a new problem is solved. Commands are read-only unless marked **[approval]**.

## 1. First five minutes

```bash
uptime; free -h; df -h; df -i
docker ps -a --format 'table {{.Names}}\t{{.Status}}'   # exited / restarting?
systemctl --failed --no-pager
journalctl -p err --since "-1h" --no-pager | tail -50
curl -fsS -o /dev/null -w '%{http_code} %{time_total}s\n' https://{app-domain}/health
```

Check the provider status page and the network prerequisite before assuming the server is at fault.

## 2. Generic playbook

| Symptom | Check | Typical fix |
|---|---|---|
| Container exits / restart loop | `docker logs --tail 200 {c}`; `docker inspect {c} --format '{{.State.ExitCode}} {{.State.OOMKilled}}'` | fix config/env key name; raise memory limit **[approval]**; port conflict (`ss -tlnp`) |
| 502 / 504 from nginx | upstream up? `curl -I http://127.0.0.1:{port}`; `tail /var/log/nginx/error.log` | restart only that app's service; check upstream port in vhost |
| High CPU | `top -o %CPU`; `docker stats --no-stream` | runaway worker/cron overlap → `flock`, fix schedule; restart that service |
| High memory / OOM | `free -h`; `dmesg -T \| grep -i oom` | limits per container; worker `--max-jobs`; add swap **[approval]** |
| Disk full | `du -xh / --max-depth=2 \| sort -h \| tail -20`; `docker system df`; `journalctl --disk-usage` | rotate logs; `docker image prune` (dangling) **[approval]**; old backups per retention **[approval]** |
| DB connection errors | DB container/service up? `ss -tlnp \| grep {3306\|5432}`; max connections | restart DB only if it is this app's own DB **[approval]**; fix pool size |
| TLS error / expired | `certbot certificates`; `openssl s_client …` | `certbot renew` + `nginx -t` + reload |
| Slow responses | nginx `$request_time`; slow query log | add index (through the app repo); cache; scale workers |
| Can't SSH | network prerequisite; fail2ban ban of your IP (from second session / console) | owner unbans via console; add IP to `ignoreip` **[approval]** |
| Queue not processing | worker status; backlog; last deploy time | restart workers (deploy hook missed) |
| Cron/scheduler not running | `/etc/cron.d/{app}` mode 644; `grep CRON /var/log/syslog` | fix file; timezone mismatch |

## 3. Known issues on this server

### {YYYY-MM-DD} — {Short symptom}
- **Symptom:** {what users/monitoring saw}
- **Cause:** {root cause}
- **Diagnosis:** `{commands that proved it}`
- **Fix:** `{commands}` ({approval needed? who approved})
- **Prevention:** {monitoring/config change, task ID}
- **Report:** `{path}`

---
Last updated: {YYYY-MM-DD}
