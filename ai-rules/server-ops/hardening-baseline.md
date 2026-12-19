# Server Hardening Baseline

> **Type:** RULE (read-only)
> **Read when:** onboarding a server, periodic review (at least quarterly), after an incident, before go-live of a new host.

This checklist is the minimum for every server with ownership `ours`. For `client`/`vendor` servers, assess read-only and send findings to the owner. Record status per server in `prod-docs/shared/hardening-status.md` (one table, one column per server) and details in `prod-docs/servers/{server}/docs/operations/security.md`.

Every item that changes SSH, firewall or fail2ban follows the anti-lockout procedure in [shared-host-rules.md](./shared-host-rules.md) Section 4 and needs approval for that operation.

## 1. Checklist

| # | Area | Control | Check (read-only) | Status |
|---|---|---|---|---|
| H1 | SSH | Key-only login (`PasswordAuthentication no`, `KbdInteractiveAuthentication no`) | `sudo sshd -T \| grep -E 'passwordauth\|kbdinteractive'` | ✅ / ❌ |
| H2 | SSH | No direct root login (`PermitRootLogin no` or `prohibit-password` with a documented reason) | `sudo sshd -T \| grep permitrootlogin` | |
| H3 | SSH | Authorised keys reviewed; each key has an owner recorded | `sudo cat /home/*/.ssh/authorized_keys` → compare with `prod-docs/credentials/` key list | |
| H4 | Updates | Security updates automatic or applied at least monthly; reboot-required tracked | `apt list --upgradable`; `ls /var/run/reboot-required` | |
| H5 | Firewall | Default deny inbound; allow-list only (80/443 public, SSH restricted to known IPs/VPN) | `sudo ufw status verbose` / `sudo nft list ruleset` | |
| H6 | Firewall | Docker-published ports are not bypassing the firewall unintentionally (bind to `127.0.0.1` unless public) | `docker ps --format '{{.Ports}}'`; `ss -tlnp` | |
| H7 | Brute force | fail2ban (or equivalent) on SSH and auth endpoints; owner IP/VPN in `ignoreip` | `sudo fail2ban-client status sshd` | |
| H8 | Ports | Only documented ports listen on public interfaces; DB/Redis/admin panels never public | `ss -tlnp` vs `docs/architecture/network-topology.md` | |
| H9 | Users | No unused accounts; sudo limited to named people/agents | `getent passwd`, `getent group sudo` | |
| H10 | Docker | Images pinned to versions (no `latest` in production); containers run as non-root where possible; `restart: unless-stopped`; resource limits set | `docker inspect`; compose files | |
| H11 | Docker | Docker daemon log rotation configured (`max-size`, `max-file`) | `cat /etc/docker/daemon.json` | |
| H12 | Docker | Container inventory current: every running container maps to an app in `apps/{app}.md`; unknown containers reported | `docker ps -a` | |
| H13 | Docker | Image/build-cache cleanup scheduled for **dangling** images only, keeping the images needed for rollback | `docker system df` | |
| H14 | Logs | logrotate for app and nginx logs; journald size capped (`SystemMaxUse`); retention meets `AUDIT_RETENTION_DAYS` for audit logs | `journalctl --disk-usage`; `/etc/logrotate.d/` | |
| H15 | TLS | Certificates auto-renew; TLS 1.2+ only; HSTS on production domains | `certbot certificates`; `openssl s_client` | |
| H16 | Secrets | `.env` files mode 600, owned by the app user; no secrets in compose files, shell history or world-readable paths | `stat -c '%a %U' {APP_DIR}/.env` | |
| H17 | Backups | Two layers + restore test per [backup-strategy.md](./backup-strategy.md) | last backup age, last restore test date | |
| H18 | Monitoring | Uptime, resources, cert expiry and backup age monitored per [monitoring.md](./monitoring.md) | alert test | |
| H19 | Time | NTP sync on; timezone matches `TIMEZONE` in `PROJECT_CONFIG.md` (or UTC, documented) | `timedatectl` | |
| H20 | Disk | Disk usage < 80 %; `/var/lib/docker` and `{BACKUP_DIR}` growth understood | `df -h`; `du -sh` | |

## 2. Cleaning a server (hygiene)

Allowed after approval and a backup of anything you remove:
- `docker image prune` (dangling only) — not `-a` on a shared host
- `docker builder prune --filter until=168h`
- `journalctl --vacuum-time={N}d` within the retention policy
- deleting rotated logs older than the retention policy
- removing old backups only by the retention rule, never the newest good one

Report freed space before/after (`df -h`).

## 3. Output

- `prod-docs/shared/hardening-status.md` — matrix H1–H20 × servers, last review date
- Findings with risk ≥ Medium go to `dev-docs/ai/TASKS.md` and the next report's "Next steps"
