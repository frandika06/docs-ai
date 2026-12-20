# Production Readiness — {Project Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/production-readiness.md`
> The handover document between development (`dev-docs/`) and operations (`prod-docs/`). Written by the development agent before the first production deploy and updated at each major release. It must let a different person or agent set up and run production without reading `dev-docs/`.
> Secret values never appear here: list `.env` key names only; values are in `prod-docs/credentials/`.
> The go-live gate itself is [workflow/03-release-sop.md](../workflow/03-release-sop.md) Section 4; this document supplies the facts that gate needs.

## 1. Application

| Item | Value | Source |
|---|---|---|
| Project / app name | {acme-hr} | `PROJECT_CONFIG.md` |
| Project type | {monolith \| fullstack} | `PROJECT_CONFIG.md` |
| Repositories | {apps → git remote} | `repository-access.md` |
| Stack and versions | {e.g. PHP 8.3, Laravel 12, MariaDB 11, Redis 7, Node 22 (build only)} | `dev-docs/ai/PROJECT_CONTEXT.md` |
| Current version | v{X.Y.Z} | `dev-docs/CHANGELOG.md` (Current version) |
| Production URL(s) | {https://app.example.com} | `PROJECT_CONFIG.md` |
| Timezone | {TIMEZONE} | `PROJECT_CONFIG.md` |
| Deploy method | {A git pull \| B artifact \| C image} | `deployment/README.md` |

## 2. Server requirements

| Resource | Minimum | Recommended | Notes |
|---|---|---|---|
| CPU | {2 vCPU} | {4 vCPU} | |
| RAM | {4 GB} | {8 GB} | queue workers × memory limit |
| Disk | {40 GB} | {100 GB} | uploads growth {N GB/month}, backups on-host |
| OS | {Ubuntu 24.04 LTS} | | |

| Software | Version | Purpose |
|---|---|---|
| {nginx} | {1.26} | reverse proxy, TLS |
| {php-fpm / node / container runtime} | {…} | runtime |
| {mariadb / postgresql} | {…} | database (same engine and major version as local/staging) |
| {redis} | {…} | cache, queue, sessions |
| {supervisor / systemd} | | queue workers |

## 3. Network

| Port | Exposure | Purpose |
|---|---|---|
| 443 | public | HTTPS |
| 80 | public | redirect to HTTPS, ACME challenge |
| {22} | allow-list only (owner IP / VPN) | SSH |
| {3306 / 5432 / 6379} | localhost or private network only | database / cache |

Outbound needed: {git host or none (methods B/C), registry, SMTP, SSO provider, third-party APIs}.

## 4. Environment keys (names only)

| Key | Required | Example / format | Value stored in |
|---|---|---|---|
| `APP_ENV` | yes | `production` | server `.env` |
| `APP_DEBUG` | yes | `false` | server `.env` |
| `APP_URL` | yes | `https://app.example.com` | server `.env` |
| `DB_HOST` / `DB_DATABASE` / `DB_USERNAME` / `DB_PASSWORD` | yes | | `prod-docs/credentials/{app}-db.md` |
| `{SSO_CLIENT_ID}` / `{SSO_CLIENT_SECRET}` | {yes} | | `prod-docs/credentials/{sso}.md` |
| `APP_IMAGE_TAG` | method C | `v{X.Y.Z}` | server `.env` |

Every key in `{apps}/.env.example` MUST appear here. `.env` on the server: mode 600, owned by the app user.

## 5. Runtime components

| Component | Required | Config shipped in | Ops doc |
|---|---|---|---|
| Web (nginx vhost) | yes | `{apps}/deploy/nginx/{app}.conf` | `prod-docs/docs/operations/deployment.md` |
| Queue workers | {yes/no} | `{apps}/deploy/supervisor/` | `prod-docs/docs/operations/queue-workers.md` |
| Scheduler / cron | {yes/no} | `{apps}/deploy/cron/` | `prod-docs/docs/operations/scheduler.md` |
| Backup | yes | `{apps}/deploy/backup/` | `prod-docs/docs/operations/backup.md` |
| Health endpoint | yes | app route `/health` | `prod-docs/docs/operations/health-check.md` |
| Monitoring | yes | — | `prod-docs/docs/operations/monitoring.md` |
| TLS renewal | yes | — | `prod-docs/docs/operations/ssl-renewal.md` |
| Log rotation | yes | `{apps}/deploy/logrotate/` | `prod-docs/docs/operations/log-rotation.md` |

Templates for these ops docs: `ai-rules/operations/`.

## 6. First deployment steps

1. Server prepared and hardened (`ai-rules/server-ops/hardening-baseline.md`), access registered in `prod-docs/docs/operations/ssh-access.md`.
2. Repository/registry access set up per `ai-rules/deployment/git-remote.md` (method A) or artifact/image path ready (B/C).
3. `.env` created from `.env.example` by the owner (or by the agent with permission, values from `prod-docs/credentials/`).
4. Deploy the tag per `ai-rules/deployment/README.md` Section 3; run migrations (`--force` only here); production seeders contain reference data only.
5. Install runtime components from Section 5; start workers; enable scheduler.
6. Smoke test: `/health` returns the deployed version; login; key flows; error log clean.
7. Backup job runs once and one restore is tested; monitoring and alerts confirmed.
8. Complete the go-live gate in `workflow/03-release-sop.md` Section 4.

## 7. Handover

| Item | Where |
|---|---|
| Server documentation | `prod-docs/` (copied to the server per `ai-rules/prod-docs-templates/README.md`) |
| Credentials | `prod-docs/credentials/` (never copied to servers, never sent by chat) |
| Deploy / rollback | `prod-docs/docs/operations/deployment.md` |
| Known issues and debt | `dev-docs/ai/KNOWN_ISSUES.md`, `TECHNICAL_DEBT.md` |

| Role | Name | Contact | Escalate for |
|---|---|---|---|
| Owner / developer | {name} | {contact} | app bugs, releases |
| Server operator | {name} | {contact} | host, network, backups |
| Client / system owner | {name} | {contact} | business decisions, downtime approval |

---
Last updated: {YYYY-MM-DD} · Version covered: v{X.Y.Z}
