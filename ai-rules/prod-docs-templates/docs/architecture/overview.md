# Architecture Overview — {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/architecture/overview.md`
> What runs on this server, how requests and data flow, and how it is protected and recovered. Staging hosts sharing this server are listed too (see `workflow/04-staging.md` Section 3).

## 1. Summary

{2–4 sentences: what this server is for, which apps run here, containerised or not, what sits in front of it (load balancer, CDN, client proxy).}

## 2. Diagram

```
Internet ──► {LB / CDN / client proxy?} ──► nginx :443 (TLS) ──┬──► {app-a} :{port} ──► {db-a}
                                                              ├──► {app-b} :{port} ──► {db-b}
                                                              └──► {staging-a} :{port} (noindex)
                                        {redis} ◄── workers / scheduler
Backups: {BACKUP_DIR} ──► {offsite target}        Monitoring: {external uptime} ──► /health
```

## 3. Components

| Component | Type | Version | Runs as | Port (bind) | Depends on | Doc |
|---|---|---|---|---|---|---|
| nginx | reverse proxy | {1.26} | host service | 80, 443 (0.0.0.0) | certbot | `tech-stack/nginx.md` |
| `{app-a}` | app | v{X.Y.Z} | container `app-a` | {8080} (127.0.0.1) | db-a, redis | `tech-stack/{app-a}.md` |
| `{db-a}` | {MariaDB 11} | | container | 3306 (internal network) | volume `app-a-db` | `tech-stack/{db}.md` |
| `{redis}` | cache/queue | {7} | container | 6379 (internal) | | |

## 4. Host specs

| Item | Value |
|---|---|
| Provider / location | {cloud region / on-prem data centre} |
| CPU / RAM / disk | {…} |
| OS | {…} |
| Container runtime | {Docker 27 + Compose v2 / none} |

## 5. Data flow

1. {User → nginx (TLS) → app → DB}
2. {App → queue → worker → mail/SMTP}
3. {Scheduler → reports → storage}
4. {Integrations: SSO provider, payment, third-party APIs (names only)}

## 6. Deployment and environments

| App | Deploy method | Current version | Staging on this host? |
|---|---|---|---|
| `{app-a}` | {A / B / C} | v{X.Y.Z} | {yes: `/opt/staging/app-a`, noindex} |

Details: `operations/deployment.md`.

## 7. Security layers

Network (firewall allow-list, fail2ban) → TLS → nginx (headers, rate limits) → app (auth, throttling, CSP) → data (least-privilege DB users, encrypted backups). Details: `operations/security.md`.

## 8. Recovery

| Item | Value |
|---|---|
| Backups | {daily DB + files, offsite, monthly cold} — `operations/backup.md` |
| RPO / RTO target | {24 h / 4 h} |
| Rebuild from scratch | {steps or link: provision → hardening → deploy tag → restore DB/files} |
| Single points of failure | {single host, single DB} — accepted by {owner} on {date} |

---
Last updated: {YYYY-MM-DD}
