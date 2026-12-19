# Security — {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/security.md`
> Security controls in place on this server and their evidence. The checklist is `ai-rules/server-ops/hardening-baseline.md` (H1–H20); application controls follow `ai-rules/security/README.md`. Never record secret values here.

## 1. Baseline status

| # | Control | Status | Evidence (command / date) | Notes |
|---|---|---|---|---|
| H1 | SSH key-only | ✅ / ❌ | `sshd -T` {YYYY-MM-DD} | |
| H2 | No direct root login | | | |
| H3 | Authorised keys reviewed | | | |
| H4 | Security updates | | | |
| H5 | Firewall default deny + allow-list | | | |
| H6 | Docker ports not bypassing firewall | | | |
| H7 | fail2ban, owner IP/VPN in `ignoreip` | | | |
| H8 | Only documented ports public | | | |
| H9 | No unused accounts; sudo limited | | | |
| H10–H13 | Docker hygiene (pinned images, non-root, limits, inventory, cleanup) | | | |
| H14 | Log rotation / journald cap | | | |
| H15 | TLS 1.2+, HSTS, auto-renew | | | |
| H16 | `.env` mode 600, no secrets in compose/history | | | |
| H17–H18 | Backups, monitoring | | | |
| H19–H20 | Time sync, disk headroom | | | |

## 2. Access

| Who | Account | Method | Sudo | Key fingerprint | Added | Review |
|---|---|---|---|---|---|---|
| owner | `{user}` | SSH key | yes | `SHA256:{…}` | {date} | {date} |
| deploy | `{deploy}` | SSH key (from workstation) / none | no | | | |

SSH config summary: port `{22}`, `PasswordAuthentication no`, `PermitRootLogin {no}`, `AllowUsers {…}`. Changes follow the anti-lockout procedure.

## 3. Network controls

See `architecture/network-topology.md` (firewall rules, fail2ban jails, listening ports).

## 4. Web layer

| Control | Setting | Where |
|---|---|---|
| Security headers | HSTS, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`, CSP (from app, `CSP_MODE`) | `/etc/nginx/snippets/security-headers.conf` |
| Rate limiting | `limit_req zone={zone} rate={10r/s} burst={20}` on login/API | vhost |
| Upload size | `client_max_body_size {UPLOAD_MAX_MB}m` | vhost |
| Non-production | `X-Robots-Tag: noindex, nofollow`, basic auth / IP allow-list | staging vhosts |
| Server tokens | `server_tokens off` | `nginx.conf` |

## 5. Containers

| Item | Status |
|---|---|
| Images pinned (no `latest`) | |
| Non-root user where possible | |
| `read_only` / `no-new-privileges` where possible | |
| Image scan ({trivy/grype}) last run | {YYYY-MM-DD}, findings → CVE playbook |

## 6. Secrets

| Secret | Lives in (server) | Documented in | Last rotated | Rotation trigger |
|---|---|---|---|---|
| DB password `{app}` | `{APP_DIR}/shared/.env` → `DB_PASSWORD` | `prod-docs/credentials/{app}-db.md` | {date} | staff change, leak |
| Deploy key / token | see `repository-access.md` | `prod-docs/credentials/git.md` | {date} | expiry |

## 7. Security events

| Date | Event | Action | Report |
|---|---|---|---|
| {YYYY-MM-DD} | {CVE-…, brute-force spike, suspicious login} | {patched / blocked / investigated} | `{path}` |

---
Last updated: {YYYY-MM-DD}
