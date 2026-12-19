# Shared-Host Rules

> **Type:** RULE (read-only)
> **Read when:** before any write command on a server that runs more than one app or stack, that is not owned by us, or that you did not set up yourself.

A shared host is any server where a mistake can hit something that is not the task at hand: other apps, other teams, the owner's own access. Assume every server is shared until `prod-docs/` proves otherwise.

## 1. Scope

1. Touch only the app, container, compose project, vhost, cron entry and database named in the task.
2. You MUST NOT stop, restart, rebuild, prune or reconfigure another app's stack, even if it looks broken or unused. Report it instead.
3. Production and non-production (trial, demo, personal or experimental projects) on the same host MUST be kept separate: own directory, own compose project name, own database and database user, own vhost, own resource limits. Never let a trial project share a production database, network alias or volume.
4. Servers with ownership `client` or `vendor` in `prod-docs/inventory.md` are read-only unless the owner approves a specific operation.

## 2. Forbidden without explicit approval for that specific operation

| Operation | Why |
|---|---|
| `docker compose down -v`, `docker volume rm`, `docker system prune -a --volumes` | deletes data volumes, possibly of other apps |
| `docker system prune -a`, removing images you did not build | breaks rollback for other apps |
| UFW / iptables / nftables / cloud firewall changes | lockout and exposure risk |
| `sshd_config`, `authorized_keys` of other users, SSH port, PAM | lockout risk |
| fail2ban jail or ban-time changes | may ban the owner |
| `sysctl`, kernel parameters, swap, mounts, `/etc/fstab` | host-wide effect |
| package upgrades that restart shared services (docker, nginx, database) | outage for every app |
| `rm -rf`, `DROP`, `TRUNCATE`, database user changes | irreversible |
| reboot | outage for every app |

Approval is **per incident / per operation**. An approval given yesterday, or for another server, does not carry over.

## 3. Safe-change procedure

1. **Announce** — state in chat what you will change, on which host, expected impact and rollback.
2. **Time window** — use the safe window recorded in the server's `AGENTS.md` (e.g. outside business hours, not during exams or peak traffic) and respect `RELEASE_FREEZE` in `PROJECT_CONFIG.md`. Outside the window: ask.
3. **Backup first** — copy every file you will edit (`cp -a file file.bak.$(date +%Y%m%d-%H%M%S)`); dump any database you will touch to `{BACKUP_DIR}`.
4. **Validate before reload**
   - nginx: `nginx -t` before `systemctl reload nginx` (never `restart` unless reload is impossible)
   - compose: `docker compose config -q` before `up -d`
   - systemd: `systemd-analyze verify {unit}` before `daemon-reload`
   - cron: `crontab -l > backup` before editing
5. **Apply to one target** — `docker compose up -d {service}` for that service only, `-p {project}` when the directory is ambiguous.
6. **Verify** — health endpoint, the other apps' health on the same host, error logs.
7. **Document and report** — per [incident-and-reports.md](./incident-and-reports.md).

## 4. Anti-lockout (mandatory before any access-related change)

1. **Confirm the current access path** — which key, which user, from which IP or VPN (`echo $SSH_CLIENT`, `who am i`). Write it down in the plan.
2. **Keep a second session open** — open a second SSH session before the change and keep it until a fresh login succeeds after the change.
3. **Allow-list first** — before enabling fail2ban, a firewall default-deny or a new SSH rule, add the owner's current IP / VPN range / jump host to the allow-list (`ignoreip` for fail2ban, `ufw allow from {ip} to any port {ssh-port}`).
4. **Test a new login** from a third session before closing the second one.
5. **Have a timed revert** for risky firewall changes (e.g. `at now + 5 minutes` job that restores the previous ruleset, cancelled after a successful test).
6. **Out-of-band access** — know where the provider console / rescue mode is (record in the server's `AGENTS.md`). If you cannot name it, do not proceed.

If the owner's key or IP gets banned or rejected: stop, do not retry in a loop (it extends the ban), tell the owner immediately with the exact error.

## 5. Read-only commands that are always allowed

`uptime`, `df -h`, `free -h`, `ss -tlnp`, `docker ps`, `docker logs --tail`, `docker stats --no-stream`, `systemctl status`, `journalctl -u {unit} --since`, `nginx -t`, `crontab -l`, `ufw status`, `fail2ban-client status`, `cat` of configs (never of `.env` or key files — refer to key names only).
