# Authentication and Access — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/architecture/auth-and-access.md`
> How users sign in, what they may do, and how actions are recorded. Required by `security/part-f-authentication-flow.md`, `security/part-g-guards-roles-permissions.md` and `security/part-h-sensitive-operations.md`.
> Parameters are referenced by `PROJECT_CONFIG.md` key name, not copied, so there is one source of truth. No secrets: client IDs/secrets by `.env` key name only.
> Update (T2): when an auth method, role, permission, guard, impersonation rule, or audit mechanism changes.

## 1. Authentication methods

| Method | Used by | Environments | Implementation | Notes |
|---|---|---|---|---|
| Local (email/username + password) | {roles} | {all / non-production only} | {package / guard} | password policy: `PASSWORD_MIN_LENGTH` + breached-password check |
| SSO (OIDC) | {roles} | {all} | {library}; keys `.env`: `{OIDC_CLIENT_ID}`, `{OIDC_CLIENT_SECRET}`, `{OIDC_ISSUER}` | {back-channel logout yes/no; SSO-only in production yes/no} |
| MFA | {admin roles} | production | {TOTP / WebAuthn} | `MFA` |
| API tokens | {clients} | {…} | {…} | scope, expiry, revocation |

Flow (login → session → logout), including SSO callback validation (state, nonce, issuer, audience) and account linking rules:

```text
{Login page} → {IdP or local check} → {account active? locked?} → {session created, ID regenerated} → {active role chosen} → {dashboard}
```

## 2. Session, throttling and lockout

| Control | Config key | Value in this project | Where enforced |
|---|---|---|---|
| Login attempts per account + IP | `LOGIN_MAX_ATTEMPTS` | {see PROJECT_CONFIG} | {middleware / limiter name} |
| Lockout duration (escalating) | `LOGIN_LOCKOUT_SECONDS` | | |
| Idle timeout | `SESSION_IDLE_MINUTES` | | |
| Absolute timeout | `SESSION_ABSOLUTE_HOURS` | | |
| API / public rate limits | `RATE_LIMIT_API`, `RATE_LIMIT_PUBLIC` | | |
| Cookie flags | — | `Secure`, `HttpOnly`, `SameSite={Lax/Strict}` | |

Login errors are neutral (no hint whether the account or the password was wrong; no role information on public pages).

## 3. Roles and permissions

Permission naming: `{module}.{action}` (e.g. `leave.approve`). Checks run server-side on every route and object (policies), never only in the UI.

| Role | Description | Scope |
|---|---|---|
| Super Admin | platform owner; full access, separate from any staff identity | all |
| {Module Admin} | {…} | `{module}` |
| {Staff} | {…} | own records |

### Permission matrix

| Permission | Super Admin | {Module Admin} | {Staff} | Notes |
|---|---|---|---|---|
| `{module}.view` | ✅ | ✅ | own | |
| `{module}.create` | ✅ | ✅ | ✅ | |
| `{module}.update` | ✅ | ✅ | own, while draft | |
| `{module}.delete` | ✅ | ✅ | ❌ | soft delete |
| `{module}.export` | ✅ | ✅ | ❌ | PII masked unless `{permission}` |
| `settings.manage` | ✅ | ❌ | ❌ | |

Source of truth in code: `{seeder / config file path}`. Keep this matrix in sync with it.

## 4. Multiple roles, role switcher, impersonation

| Item | Rule in this project |
|---|---|
| Multiple roles per user | {allowed / not} |
| Active-role switcher | {permissions come from the active role only / union of roles} |
| Impersonation ("log in as") | who may: {Super Admin only}; cannot impersonate: {other Super Admins}; visible banner; one-click exit |
| Impersonation audit | start/stop and every action recorded with both the real and the impersonated user |
| Sensitive actions while impersonating | {blocked: password/MFA change, permission changes, exports} |

## 5. Sensitive operations

| Operation | Extra protection |
|---|---|
| Change password / MFA / email | re-authentication, notification to the user |
| Role or permission change | `{permission}`, audit entry, notification |
| Bulk delete / data correction | confirmation, reason field, backup or reversible design |
| Export of personal data | permission + audit entry + masked by default |
| Integration credential changes | {…} |

## 6. Audit trail

| Item | Value |
|---|---|
| Storage | {table `audit_logs` / package / external log store} |
| Fields | actor id, real actor id (impersonation), active role, action, entity type + id, before/after (PII masked), IP, user agent, request id, timestamp (UTC) |
| Events | auth (login, failed login, lockout, logout), CRUD + restore, permission changes, impersonation, exports, settings changes |
| Retention | `AUDIT_RETENTION_DAYS`; purge job: `{command, schedule}` |
| Tamper resistance | {append-only: app DB user has INSERT/SELECT only on audit table; no update/delete routes; hash chain per row or periodic export to write-once storage} |
| Who can read | {Super Admin, auditor role}; reading the audit log is itself not editable |
| Clock source | server time synced via NTP; stored in UTC, displayed in `TIMEZONE` |

## 7. Verification

| Check | How | Last result |
|---|---|---|
| Each role can reach only its menus and routes | RBAC test suite + browser per role (`dev-docs/ai/TEST_ACCOUNTS.md`) | {date / pass} |
| Object-level access (other users' records) | feature tests returning 403/404 | |
| Lockout after `LOGIN_MAX_ATTEMPTS` | automated test | |
| Audit entries written and not editable | test + DB grant check | |
