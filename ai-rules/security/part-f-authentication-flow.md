# Part F — Authentication Flow and SSO / OIDC Integration

> **Type:** RULE (read-only)
> **Read when:** integrating an identity provider (SSO, OIDC, OAuth, SAML, social login), or documenting the project's authentication flow.

## 1. Document the flow

Every project documents its authentication in `dev-docs/architecture/` (e.g. `dev-docs/architecture/auth-and-access.md`, together with Part G's matrix). Cover:

| Item | Example answer |
|---|---|
| Identity source | Local accounts / SSO (OIDC) / both (local only for break-glass) |
| Mechanism | Session cookie / opaque token / JWT; storage of sessions |
| Guards | `web` (staff), `admin` (platform), `api` (tokens) |
| MFA | Where enforced (app or identity provider) |
| Logout | Local logout, RP-initiated logout, back-channel logout endpoint |
| Account provisioning | Just-in-time on first SSO login / pre-provisioned / synced from HR master data |
| Account linking | Matching key (`sub` + issuer, never email alone) |

```
[Login] → [IdP authorize (PKCE, state, nonce)] → [Callback: verify code/ID token] → [Map sub → local user]
        → [Load roles/permissions] → [Regenerate session] → [Landing page or "no access" page]
```

## 2. SSO / OIDC rules

1. Follow the **identity provider's own integration guide** for this organisation (endpoints, scopes, claims, logout). Store it in `referensi-data/` or `dev-docs/integrations/`; do not guess.
2. Use Authorization Code flow with PKCE. Validate `state` (CSRF) and `nonce` (replay). Never use the implicit flow.
3. Validate the ID token: signature via the IdP's JWKS, `iss`, `aud`, `exp`, `iat`, `nonce`; allow-list signing algorithms.
4. Identify users by `iss` + `sub`. Email is an attribute, not an identifier; do not auto-link accounts by email without verified ownership.
5. Register exact redirect URIs per environment; no wildcards. Client secrets live in `.env` (Part A).
6. Request the minimum scopes.
7. Implement **back-channel logout** (or front-channel if the IdP offers only that): when the IdP session ends, terminate the local sessions for that `sid`/`sub`. Also support RP-initiated logout.
8. When SSO is the identity source, production MUST be **SSO-only**: no local password login for normal users. A local break-glass Super Admin account (Part G) MAY exist, protected by MFA, IP restriction or VPN, and audited.
9. Non-production MAY allow local test-account login (`workflow/04-staging.md`), clearly bannered.
10. Roles come from the application (Part G) unless the owner decides the IdP's groups/claims are the source; if so, document the mapping and handle missing claims as "no access".
11. Disabled/deleted users at the IdP lose access at the next token refresh or session check; long sessions MUST re-validate periodically.
12. Social login: same rules; verify email ownership before granting access to existing accounts.

## 3. SSO go-live checklist

- [ ] Redirect URIs registered for production only on the production client
- [ ] Back-channel logout tested (IdP logout ends the app session)
- [ ] Local password login disabled for normal users in production
- [ ] Break-glass account documented in `prod-docs/credentials/` and tested
- [ ] "No access" page for authenticated users without a role
- [ ] Clock sync (NTP) on servers — token validation depends on it

## 4. Framework examples

| Stack | Library |
|---|---|
| Laravel | Socialite + an OIDC provider package, or a maintained OIDC client; custom route for back-channel logout (exclude from CSRF, verify logout token) |
| Node / Nuxt / Next | `openid-client`, Auth.js (NextAuth), `nuxt-auth-utils` |
| Go | `coreos/go-oidc` + `golang.org/x/oauth2` |
| Python | Authlib, `mozilla-django-oidc` |

---
Back to [Security Baseline](./README.md)
