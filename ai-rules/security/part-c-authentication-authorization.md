# Part C — Authentication, Sessions, Lockout and Throttling

> **Type:** RULE (read-only)
> **Read when:** building or changing login, registration, password reset, OTP/MFA, sessions, remember-me or API tokens.

SSO/OIDC integration: Part F. Roles and permissions: Part G.

## 1. Lockout and throttling

| Control | Rule |
|---|---|
| Login lockout | After `LOGIN_MAX_ATTEMPTS` (default **5**) failures, block for `LOGIN_LOCKOUT_SECONDS` (default **60**). Count **per account and per IP** separately. |
| Escalation | Repeated lockouts escalate (e.g. 60 s → 5 min → 15 min → owner-defined cap); reset after a successful login. Notify the account owner after repeated lockouts. |
| Mandatory throttling | Login, register, password reset request, password reset submit, OTP/MFA verify, email verification resend, search, every API route, contact/public forms. Defaults: `RATE_LIMIT_API`, `RATE_LIMIT_PUBLIC`. |
| Response | HTTP `429` with `Retry-After`; a friendly message showing when to retry. Never reveal whether the account exists. |
| Storage | Counters in a shared store (Redis/database), not process memory, so limits hold across workers. |

Values are tunable in `PROJECT_CONFIG.md`; the controls MUST NOT be removed.

## 2. Login page and account enumeration

- The login page MUST be neutral: no list of roles, no role selector before authentication, no hints about which user types exist.
- Failure messages are identical for unknown account, wrong password and locked account ("Invalid credentials" / "Too many attempts, try again in N seconds").
- Password reset and registration respond the same whether or not the email exists ("If the account exists, we sent a link").
- Response time SHOULD be similar for existing and non-existing accounts (hash a dummy password on unknown users).
- A test-accounts helper panel MAY appear on non-production login pages only (`workflow/04-staging.md`).
- Users without any access after login land on a friendly "no access" page, not an error or an empty dashboard.

## 3. Passwords

| Item | Rule |
|---|---|
| Hashing | `argon2id` (preferred) or `bcrypt` cost ≥ 12. Never reversible encryption, never MD5/SHA-x alone. |
| Length | Minimum `PASSWORD_MIN_LENGTH` (default **12**), maximum ≥ 64; allow all printable characters and spaces. |
| Composition | No forced character-class rules; no periodic forced expiry (rotate on suspicion of compromise). |
| Breached check | Reject passwords found in breach corpora (k-anonymity range API or a local list) when available; always reject common/contextual passwords (app name, username). |
| Reset tokens | Random ≥ 128 bits, single use, expire ≤ 60 min, stored hashed, invalidated on password change. |
| Change | Requires current password (or recent re-authentication); invalidates other sessions. |

## 4. MFA (`MFA`)

| Value | Behaviour |
|---|---|
| `optional` (default) | Users MAY enrol (TOTP or WebAuthn/passkeys preferred over SMS). **Admin roles in production MUST still use MFA** unless the identity provider enforces it (Part F). |
| `required` | All users enrol at first login. |
| `off` | Not allowed for admin roles in production. |

Recovery codes: one-time, stored hashed. MFA reset by an admin is a sensitive operation (Part H).

## 5. Sessions

| Item | Rule |
|---|---|
| Idle timeout | `SESSION_IDLE_MINUTES` (default 30) |
| Absolute timeout | `SESSION_ABSOLUTE_HOURS` (default 12); re-login required |
| Regeneration | New session ID on login, privilege change, role switch and impersonation start/stop |
| Logout | Server-side invalidation + `Clear-Site-Data` (Part B) |
| Revocation | Users can see and revoke their sessions/devices; all sessions revoked on password change or account disable |
| Remember-me | Optional, separate long-lived token, rotated on use, revoked on logout; not available for admin roles in production |
| Cookies | Part B Section 4 |

## 6. API tokens

- Short-lived access tokens (≤ 15 min for JWT) + rotating refresh tokens with reuse detection; or opaque tokens with server-side revocation.
- JWT: verify signature, `alg` allow-list (never `none`), `exp`, `iss`, `aud`. Do not put PII in the payload.
- Personal/API keys: shown once, stored hashed, scoped, with expiry and last-used timestamp; revocable.
- Tokens are never stored in `localStorage` for browser apps when an HttpOnly cookie session is possible.

## 7. Framework examples

| Stack | Lockout / throttling | Hashing |
|---|---|---|
| Laravel | `RateLimiter::for('login', ...)` keyed by `email|ip` + per-IP limiter; Fortify/Breeze `LoginRateLimiter` tuned to config | `Hash` with argon2id driver |
| Node | `rate-limiter-flexible` (Redis) with consecutive-fail-by-username-and-IP pattern | `argon2` package |
| Go | `golang.org/x/time/rate` or Redis counter middleware | `golang.org/x/crypto/argon2` |
| Django / FastAPI | `django-axes` / `slowapi` + Redis | Django `Argon2PasswordHasher` / `argon2-cffi` |

---
Back to [Security Baseline](./README.md)
