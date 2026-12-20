# Part Q — Security Logging, Monitoring and Alerting

> **Type:** RULE (read-only)
> **Read when:** adding logging, building alerts or dashboards, preparing go-live, investigating suspicious activity.

Business audit trail: Part H. Operational monitoring documents: `operations/` templates → `prod-docs/`.

## 1. Security event logging

Log these events (structured JSON, UTC or `TIMEZONE`-aware timestamps, `request_id`):

| Category | Events |
|---|---|
| Authentication | Login success/failure, lockout, MFA failure, password reset requests, token refresh reuse |
| Authorization | Access denied (403) on protected resources, impersonation, role switches |
| Input / abuse | Validation failures at unusual rates, rate-limit hits (429), CAPTCHA failures, CSP violation reports |
| Application | Unhandled exceptions (5xx), webhook signature failures, integration auth failures |
| Infrastructure | SSH logins, sudo use, firewall/fail2ban bans, service restarts, deploys, config changes |

Rules:
- Never log secrets, tokens, passwords, session IDs or full PII (Part A, Part K).
- Protect logs from tampering (ship to a separate host/service or restrict write/delete); keep for at least 90 days online and per `AUDIT_RETENTION_DAYS` for security-relevant logs.
- Synchronise clocks (NTP) on every server.
- Rotate logs so disks do not fill.

## 2. Alerts

| Alert | Example trigger |
|---|---|
| Brute force | Failed logins above threshold per IP/account; lockout bursts |
| Privilege | New Super Admin, role/permission changes, impersonation in production |
| Data egress | Unusual export volume or frequency |
| Availability | Health check down, 5xx rate spike, queue backlog, disk > 80 % (warning) / > 90 % (critical), memory pressure — thresholds per `server-ops/monitoring.md` |
| Certificates and tokens | TLS certificate or access token expiring: < 21 days warning, < 7 days critical |
| Backups | Backup job failed or did not run (Part L) |
| Integrity | Unexpected file changes in web roots, new system users, new cron entries, new SSH keys |
| Vulnerabilities | New critical advisory for a component in use (Part J) |

## 3. Alert hygiene (anti-spam)

Alerts that fire too often get ignored. Every alert channel MUST:
1. **Deduplicate** — one notification per incident key (e.g. `alert + host + target`) until it resolves; send a recovery message.
2. **Throttle** — cooldown per key (e.g. 30 minutes) and a cap per channel per hour; group bursts into a digest.
3. **Grade** — severity levels (Part J); only Critical/High page immediately; Medium/Low go to a daily digest.
4. **Be actionable** — include what, where, since when, and a link or command to investigate; no secret values.
5. **Be reviewed** — noisy alerts are tuned, not muted forever; record changes in `prod-docs/`.

## 4. Tools (examples)

| Need | Options |
|---|---|
| Uptime / health | Uptime Kuma, Prometheus Blackbox, provider health checks |
| Metrics + alerts | Prometheus + Alertmanager (grouping, inhibition, repeat interval), Grafana |
| Logs | Loki, ELK/OpenSearch, a managed log service |
| Host intrusion | fail2ban, auditd, Wazuh, file-integrity monitoring |
| Errors | Sentry or a self-hosted equivalent (scrub PII before sending) |
| Notifications | Chat bots or email with dedup/throttle in the alert router, not in each script |

---
Back to [Security Baseline](./README.md)
