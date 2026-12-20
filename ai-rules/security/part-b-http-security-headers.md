# Part B — HTTP Security Headers, CSP and Cookies

> **Type:** RULE (read-only)
> **Read when:** starting a project, adding any script/style/font/iframe, fixing CSP console errors, setting up a new environment.

Set headers in the application middleware **or** the reverse proxy — one place, documented in the repo README. You MUST enable them without being asked.

## 1. Required headers

| Header | Value | Environments |
|---|---|---|
| `Content-Security-Policy` | Per `CSP_MODE` (Section 2) | All |
| `Strict-Transport-Security` | `max-age=31536000; includeSubDomains` (add `preload` only with owner approval) | Production (and staging on HTTPS) |
| `X-Content-Type-Options` | `nosniff` | All |
| `X-Frame-Options` | `DENY` (or `SAMEORIGIN` if the app frames itself) — plus CSP `frame-ancestors` | All |
| `Referrer-Policy` | `strict-origin-when-cross-origin` | All |
| `Permissions-Policy` | `camera=(), microphone=(), geolocation=()` — enable only what the app uses | All |
| `Cross-Origin-Opener-Policy` | `same-origin` (`same-origin-allow-popups` if OAuth/payment popups are used) | All |
| `Cross-Origin-Resource-Policy` | `same-origin` | All |
| `X-Robots-Tag` | `noindex, nofollow` | Every non-production host (`SEARCH_INDEXING`); plus `robots.txt` disallow-all |
| `Cache-Control` | `no-store` | Authenticated pages and API responses containing personal data |
| `Clear-Site-Data` | `"cache", "cookies", "storage"` | Logout response |

Also:
- Remove version disclosure: `Server` tokens off, no `X-Powered-By`, no framework banners. Public products SHOULD NOT reveal the backend stack or vendor/model names in UI, errors or headers.
- `Cross-Origin-Embedder-Policy: require-corp` MAY be added only when it does not break the UI.
- Do not use `X-XSS-Protection` (deprecated); set it to `0` if a scanner insists.
- Redirect HTTP → HTTPS at the edge. When a proxy/CDN sits in front, use end-to-end TLS (origin certificate, "full/strict" verification), never plain HTTP to the origin.

## 2. Content Security Policy (`CSP_MODE`)

| Mode | Meaning |
|---|---|
| `strict` | Scripts only via nonce or hash (`'strict-dynamic'` allowed). No `'unsafe-inline'` for scripts. |
| `strict-compatible` (default) | As strict as the UI allows **with zero console errors**. Nonces/hashes preferred; `'unsafe-inline'` for `style-src` MAY be accepted when a UI library requires it, recorded in `STANDING_RULES.md`. |

Rules for both modes:
1. `'unsafe-eval'` MUST NOT appear in production. If a library needs it, replace the library or use its CSP-safe build (ask first).
2. `default-src 'self'`; `object-src 'none'`; `base-uri 'self'`; `form-action 'self'`; `frame-ancestors 'none'` (or `'self'`).
3. Every external origin is listed explicitly — never `https:` or `*` in `script-src`/`connect-src`.
4. A CSP that breaks the UI is a bug. Verify every changed screen in a real browser: **zero CSP violations and zero console errors** (`testing/uat.md` Section 5).
5. Roll out new policies with `Content-Security-Policy-Report-Only` first on staging, then enforce.
6. Inline event handlers (`onclick="..."`) and `javascript:` URLs are not allowed in new code; move them into script files.

Baseline (adjust origins per project):
```
default-src 'self'; script-src 'self' 'nonce-{RANDOM}'; style-src 'self'; img-src 'self' data: blob:;
font-src 'self'; connect-src 'self'; object-src 'none'; base-uri 'self'; form-action 'self';
frame-ancestors 'none'; upgrade-insecure-requests
```
The nonce MUST be random per response (≥128 bits) and injected by the framework, never hardcoded.

## 3. Third-party assets (`CDN_ALLOWED`)

- `CDN_ALLOWED=false` (default): all JS, CSS, fonts and icons are **self-hosted** (installed via the package manager and bundled, or vendored with a pinned version). No runtime loads from public CDNs.
- `CDN_ALLOWED=true`: every external `<script>`/`<link>` MUST carry `integrity` (SRI, sha384+) and `crossorigin="anonymous"`, pinned to an exact version, and the origin listed in CSP.
- Adding any new external script, tracker, widget or font provider requires owner approval (`AGENTS.md` 2.2), regardless of this flag. Exceptions that cannot use SRI (e.g. CAPTCHA, maps, payment widgets) are listed in `STANDING_RULES.md`.

```bash
# SRI hash for a pinned file
curl -s https://cdn.example.com/lib@1.2.3/lib.min.js | openssl dgst -sha384 -binary | openssl base64 -A
```

## 4. Cookies

| Attribute | Value |
|---|---|
| `Secure` | Always in production/staging |
| `HttpOnly` | Session and auth cookies |
| `SameSite` | `Lax` default; `Strict` for admin-only apps; `None` only with `Secure` and a documented cross-site need |
| Prefix | `__Host-` for session cookies when the app owns the whole host |
| Scope | No `Domain` attribute unless subdomain sharing is required (SSO setups) |

## 5. CORS

- Allowed origins come from `CORS_ORIGINS` — an explicit list. Never `*` together with credentials; never reflect the request `Origin` blindly.
- Allow only the methods and headers the API uses.

## 6. Framework examples

| Stack | Where |
|---|---|
| Laravel | Middleware appending headers + `Vite::useCspNonce()` (or `spatie/laravel-csp`); `config/session.php` cookie flags; `config/cors.php` |
| Node / Express | `helmet()` with an explicit CSP directive set and per-request nonce |
| Nuxt / Next | `nuxt-security` module / Next `middleware.ts` generating a nonce and CSP header |
| Go | Middleware setting headers before `next.ServeHTTP` |
| Django / FastAPI | `SecurityMiddleware` + `django-csp` / Starlette middleware |
| Nginx | `add_header ... always;` in the server block (remember `add_header` inheritance rules) |

Check: `curl -sI https://{host}/ | grep -iE 'content-security|strict-transport|x-frame|x-content|referrer|permissions|x-robots'`.

---
Back to [Security Baseline](./README.md)
