# Security Baseline

> **Type:** RULE (read-only)
> **Read when:** starting any project or feature; before touching auth, data, uploads, APIs, servers or releases. Then open only the Part you need.

## 1. Always on

This baseline applies to every project **without being asked**. You MUST build it in from the first commit, and when you find a gap in an existing project you MUST report it in the closing report's "Next steps" (or fix it if it is inside the current task's scope).

An owner instruction that would remove a baseline control MUST be confirmed once, with the risk stated in one sentence (`AGENTS.md` Section 0.2). Accepted exceptions are recorded in `dev-docs/ai/STANDING_RULES.md` with the reason.

## 2. Standards

| Standard | Level | Use |
|---|---|---|
| [OWASP Top 10](https://owasp.org/projects/top-ten) (2025 edition; map by category name if a newer edition exists) | MUST | Awareness and risk checklist: every web app is checked against all ten categories. OWASP calls it *a standard awareness document*, so testable requirements come from ASVS |
| OWASP API Security Top 10 — 2023 | MUST | Every HTTP/GraphQL/WebSocket API |
| OWASP ASVS 5.0 — Level 2 | MUST | Verification requirements; the target level for all business applications |
| ISO/IEC 27001:2022 Annex A | MUST | Organizational and technological controls the code and operations support |
| ISO/IEC 27701 (privacy extension) | SHOULD | PII handling, when the project processes personal data at scale |
| [OWASP Top 10 for LLM Applications 2025](https://genai.owasp.org/llm-top-10/) | MUST when `AI_FEATURES` is on; Part S §1 always | AI/LLM features, and the coding agent's own handling of untrusted content |
| Data protection law per `PRIVACY_LAW` (e.g. Indonesia UU PDP, EU GDPR) | MUST | Legal basis, data-subject rights, breach notification deadlines — [K §7](./part-k-data-protection-privacy.md) |

Coverage of each standard by Part: [part-r-standards-mapping.md](./part-r-standards-mapping.md).

## 3. Minimum controls every project ships with

- [ ] Secrets only in `.env` (code) and `prod-docs/credentials/` (docs); secret + PII scan before every commit/push — [A](./part-a-credential-management.md)
- [ ] Security headers incl. CSP (`CSP_MODE`), HSTS, `noindex` on non-production; assets self-hosted (`CDN_ALLOWED=false`) — [B](./part-b-http-security-headers.md)
- [ ] Login lockout (`LOGIN_MAX_ATTEMPTS` / `LOGIN_LOCKOUT_SECONDS`) and throttling on login, register, reset, OTP, search, API — [C](./part-c-authentication-authorization.md)
- [ ] Neutral login page: no role hints, no "account does not exist" — [C](./part-c-authentication-authorization.md)
- [ ] Server-side validation, output encoding, private uploads served through authorised routes — [D](./part-d-input-validation-output-sanitization.md)
- [ ] No `eval`/dynamic execution; dependency audit, lock files, SBOM per release; new dependency only with approval — [E](./part-e-code-security-standards.md)
- [ ] Exceptional conditions handled: fail closed, global error handler, transactions, timeouts, no swallowed errors — [E §6](./part-e-code-security-standards.md)
- [ ] RBAC deny-by-default with permission checks (not role-name checks); Super Admin separate from staff identity — [G](./part-g-guards-roles-permissions.md)
- [ ] UUID primary keys, soft delete, append-only audit trail — [H](./part-h-sensitive-operations.md), `coding-standards/10-database-standards.md`
- [ ] PII masked in UI/exports (`PII_FIELDS`); production data masked outside production — [K](./part-k-data-protection-privacy.md)
- [ ] Encrypted backups with a tested restore — [L](./part-l-backup-disaster-recovery-security.md)
- [ ] AI features (if any): server-side calls only, output treated as untrusted, PII not sent without approval, token/cost limits — [S](./part-s-ai-llm-security.md)
- [ ] Edge: TLS Full (strict) to the origin, origin not reachable around the proxy, real client IP from trusted proxies only — [P §5](./part-p-network-security.md), `deployment/edge-and-dns.md`
- [ ] Production: HTTPS only, debug off, generic error pages, zero browser console errors — [B](./part-b-http-security-headers.md), [I](./part-i-security-pre-merge-checklist.md)

## 4. Security parameters

Tunable values live in `dev-docs/ai/PROJECT_CONFIG.md` Section 4 (template: `ai-rules/dev-docs-ai-templates/PROJECT_CONFIG-template.md`):
`ID_STRATEGY`, `SOFT_DELETE`, `AUDIT_TRAIL`, `AUDIT_RETENTION_DAYS`, `LOGIN_MAX_ATTEMPTS`, `LOGIN_LOCKOUT_SECONDS`, `RATE_LIMIT_API`, `RATE_LIMIT_PUBLIC`, `PASSWORD_MIN_LENGTH`, `MFA`, `SESSION_IDLE_MINUTES`, `SESSION_ABSOLUTE_HOURS`, `CSP_MODE`, `CDN_ALLOWED`, `UPLOAD_MAX_MB`, `UPLOAD_STORAGE`, `PII_FIELDS`, `CORS_ORIGINS`, `SEARCH_INDEXING`, `PRIVACY_LAW`, `AI_FEATURES`, `AI_PROVIDERS`, `AI_MONTHLY_BUDGET`, `RATE_LIMIT_AI`, `AI_PII_ALLOWED`.

- A parameter MAY be tuned; the control MUST NOT be removed (e.g. lockout may become 10 attempts / 300 s, but cannot be switched off).
- If a key is missing from the project's config, use the default from the template.
- Record every non-default value with its reason in the config file's change log.

## 5. Parts

| Part | Topic | Read when |
|---|---|---|
| [A](./part-a-credential-management.md) | Credentials and secrets | Adding config/keys, handling a pasted secret, before commit/push, creating repos or tokens |
| [B](./part-b-http-security-headers.md) | HTTP headers, CSP, cookies, CDN/SRI | New project, adding scripts/styles/fonts, console CSP errors, new environment |
| [C](./part-c-authentication-authorization.md) | Authentication, sessions, lockout, throttling | Login, registration, password reset, MFA, sessions, API tokens |
| [D](./part-d-input-validation-output-sanitization.md) | Input validation, output encoding, uploads, public forms | Any form, endpoint, upload, search or public page |
| [E](./part-e-code-security-standards.md) | Secure coding, dependencies, rate limits, security testing, pentest | Writing code, adding a dependency, scheduling scans or a self-assessment |
| [F](./part-f-authentication-flow.md) | Auth flow and SSO/OIDC integration | Integrating an identity provider, documenting the auth flow |
| [G](./part-g-guards-roles-permissions.md) | RBAC, Super Admin, role switcher, impersonation | Adding roles/permissions, admin features, multi-role users |
| [H](./part-h-sensitive-operations.md) | Sensitive operations, audit trail, soft delete | Delete/export/bulk/permission changes, any business entity |
| [I](./part-i-security-pre-merge-checklist.md) | Pre-merge / pre-release checklist | Before every push of `dev` and every release |
| [J](./part-j-incident-response.md) | Incident response, CVE/advisory response | Suspected breach, leaked secret, published vulnerability |
| [K](./part-k-data-protection-privacy.md) | Privacy, PII, masking, test data | Personal data fields, exports, copying data between environments |
| [L](./part-l-backup-disaster-recovery-security.md) | Backup and disaster recovery | Setting up backups, restore tests, decommissioning |
| [M](./part-m-container-deployment-security.md) | Containers and deployment | Dockerfiles, compose, images, CI/CD |
| [N](./part-n-websocket-security.md) | WebSocket | Realtime features |
| [O](./part-o-graphql-security.md) | GraphQL | GraphQL APIs |
| [P](./part-p-network-security.md) | Network, SSH, firewall, VPN, TLS | Server setup, firewall/SSH changes, admin access |
| [Q](./part-q-security-monitoring-alerting.md) | Security logging, monitoring, alerting | Logging, alerts, dashboards |
| [R](./part-r-standards-mapping.md) | Standards mapping (OWASP, ASVS, ISO 27001, LLM Top 10) | Audits, compliance questions, security readiness reports |
| [S](./part-s-ai-llm-security.md) | AI / LLM features and agent safety (prompt injection, output handling, excessive agency, cost limits, slopsquatting) | Any AI feature; adding packages; reading untrusted content |

Related: `coding-standards/10-database-standards.md` (UUID, soft delete, audit tables), `testing/uat.md` (self-UAT, browser and console checks), `server-ops/README.md` (server hardening, CVE playbook), `reports-templates/README.md` (audit and security readiness reports).
