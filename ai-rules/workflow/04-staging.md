# 04 — Staging and Non-Production Environments

> **Type:** RULE (read-only)
> **Read when:** setting up or releasing to staging, demo or UAT environments.

## 1. Purpose

Staging lets stakeholders test (UAT) before production. It MUST behave like production and MUST NOT leak production data or be found by search engines.

## 2. Rules

1. **Parity** — same database engine and major versions as production; same build process; config differs only in URLs, credentials and mail/notification targets.
2. **Isolation** — separate database, storage, queues and credentials. Staging never writes to production systems or sends to real end users.
3. **No indexing** — `X-Robots-Tag: noindex, nofollow` header and `robots.txt` disallow-all on every non-production host. Optional HTTP basic auth or IP allow-list.
4. **Data** — demo/seed data or masked production data (`security/part-k-data-protection-privacy.md`). Raw production copies only with written owner approval for a defined purpose and period.
5. **Mail and notifications** — routed to a sandbox (e.g. a mail-trap service) or to the developer's own contacts only. Never to real users.
6. **Test accounts** — one per role, documented in `dev-docs/ai/TEST_ACCOUNTS.md` (outside git; passwords stored in `prod-docs/credentials/` or `.env`). A non-production login page MAY show a "test accounts" helper panel; production MUST NOT.
7. **Visible banner** — show an environment badge ("STAGING") in the UI.
8. **Release to staging** — same steps as `03-release-sop.md` without the production gate; backup only if staging holds UAT data worth keeping.

## 3. Server layout (when staging shares a host)

- One folder per app, e.g. `/opt/staging/{app}/`, containerised where possible.
- Do not touch production services on the same host (see `server-ops/README.md`).
- Document host, path, ports and reverse proxy in `prod-docs/docs/architecture/overview.md`.
