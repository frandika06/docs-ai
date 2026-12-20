# Part I — Security Pre-Merge and Pre-Release Checklist

> **Type:** RULE (read-only)
> **Read when:** before every push of `dev`, before every merge to `main` / release (`workflow/03-release-sop.md`), and at go-live.

Mark each item `PASS`, `FAIL` or `n/a` (with reason) in the task/release report (`testing/qa-gate.md`). Any `FAIL` blocks the release unless the owner accepts the risk in writing (recorded in `KNOWN_ISSUES.md`).

## 1. Every push (diff-level)

- [ ] Secret scan clean on the outgoing range (`gitleaks` or grep fallback, Part A)
- [ ] No personal data in the diff (fixtures, seeders, tests, screenshots, logs)
- [ ] No `.env`, keys, dumps or build output staged; `.env.example` updated for new keys
- [ ] No `eval`/dynamic execution, no debug statements (`dd`, `console.log` of data, `var_dump`)
- [ ] New dependency / CDN / external script approved by the owner (Part E)
- [ ] Error paths fail closed; no empty `catch`; external calls have timeouts; multi-step writes are transactional (Part E §6)
- [ ] New tables: UUID primary key, soft delete (business entities), audit trail wired (Part H, `coding-standards/10-database-standards.md`)
- [ ] New routes: authentication + permission check (deny by default), throttling present (Parts C, G)
- [ ] New inputs: server-side validation; uploads follow Part D
- [ ] Tests for the touched security behaviour pass (authorisation denied cases included)

## 2. Every release (application-level)

**Configuration**
- [ ] Production: debug off, generic error pages, `APP_ENV=production` (or equivalent)
- [ ] Security headers present; CSP per `CSP_MODE`, no `'unsafe-eval'` (Part B)
- [ ] Assets self-hosted, or SRI on every external tag if `CDN_ALLOWED=true`
- [ ] Non-production hosts send `X-Robots-Tag: noindex, nofollow`
- [ ] CORS limited to `CORS_ORIGINS`; cookies `Secure`/`HttpOnly`/`SameSite`
- [ ] HTTPS enforced; HSTS on production

**Authentication and access**
- [ ] Login lockout and throttling active with the configured values (verified by a failing-login test)
- [ ] Login page neutral (no roles, no account-existence hints)
- [ ] MFA enforced for admin roles in production (Part C / F)
- [ ] Role matrix in `dev-docs/architecture/` matches the code (Part G)

**Data**
- [ ] Audit trail records create/update/delete/login/permission/export for changed modules
- [ ] `PII_FIELDS` masked in UI and exports; national ID numbers not displayed, searchable or exported without permission (Part K)
- [ ] Migrations reviewed, reversible or backed up; backup taken before deploy (Part L)

**Verification**
- [ ] Browser check of changed screens: **zero console errors** including CSP violations (`testing/uat.md` Section 5)
- [ ] Dependency audit: no unaccepted critical/high findings (Part E)
- [ ] Lock files committed and used for the build; SBOM generated and stored with the release report; release artifact checksum recorded (Part E §2)
- [ ] SAST/lint with security rules pass

## 3. Go-live (first production release) — in addition

- [ ] Gray-box self-assessment done against staging and findings fixed or accepted (Part E Section 5)
- [ ] Test accounts and test-accounts panel disabled; seed passwords rotated
- [ ] Backups scheduled, encrypted, offsite copy configured, one restore tested (Part L)
- [ ] Security monitoring and alerts active (Part Q)
- [ ] Token expiry dates recorded (Part A)
- [ ] Standards mapping reviewed for the security readiness report (Part R)

## 4. Quick commands

```bash
gitleaks detect --redact --log-opts="origin/main..dev"
curl -sI https://{host}/ | grep -iE 'content-security|strict-transport|x-frame|x-content|referrer|permissions|x-robots'
composer audit; npm audit --omit=dev; govulncheck ./...; pip-audit
```

---
Back to [Security Baseline](./README.md)
