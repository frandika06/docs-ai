# Edge, CDN Proxy and DNS

> **Type:** RULE (read-only) + record template (Section 7) → output: `prod-docs/docs/operations/edge-and-dns.md`
> **Read when:** putting an application behind a proxy/CDN (Cloudflare or equivalent), changing DNS, certificates, cache or WAF rules, or debugging wrong client IPs, redirect loops or stale pages.

Examples use Cloudflare because it is common; the rules apply to any reverse proxy or CDN (Fastly, Akamai, CloudFront, a load balancer). Network baseline: `security/part-p-network-security.md`.

## 1. Changes need approval

DNS, proxy, SSL mode, WAF, cache and redirect rules are **production configuration** (`AGENTS.md` Section 9). Before any change: record the current value, state the rollback, get the owner's approval. If the owner must click in a dashboard, give exact step-by-step instructions instead.

## 2. TLS

1. Proxy SSL mode **Full (strict)**: the proxy verifies a valid certificate on the origin. Never "Flexible" (proxy → origin over plain HTTP), never "Full" without verification for production.
2. Origin certificate: a public certificate (e.g. Let's Encrypt with auto-renewal, `operations/_templates/ssl-renewal.md`) or the provider's origin certificate.
3. Always HTTPS: redirect HTTP → HTTPS once (at the edge **or** at the origin, not both in conflicting ways — redirect loops come from this), HSTS from the app or edge (`security/part-b-http-security-headers.md`).
4. Minimum TLS 1.2 at the edge.

## 3. Origin protection

1. The origin accepts HTTP(S) only from the proxy's published IP ranges (firewall or nginx allow-list), or through a tunnel (e.g. Cloudflare Tunnel) with no public port. Otherwise the WAF and rate limits can be bypassed by hitting the origin IP.
2. Do not leak the origin IP: no unproxied DNS records (A/AAAA) for the same host, no origin IP in email headers, public repos or error pages. Mail and admin hosts on the same IP are a common leak.
3. SSH and admin panels are never exposed through the public proxy; use VPN / allow-lists (`security/part-p` Section 4).

## 4. Real client IP

1. Behind a proxy, the TCP peer is the proxy. Take the client IP only from the provider's header (`CF-Connecting-IP` / `X-Forwarded-For`) **and only when the request comes from the proxy's IP ranges** (nginx `set_real_ip_from` + `real_ip_header`; framework "trusted proxies").
2. Rate limits, login lockout, audit trail IPs and logs depend on this. Test it: log in from a known IP and check the audit trail.

## 5. Cache

1. Cache static assets (hashed file names) at the edge with long TTL.
2. **Never cache** authenticated pages, API responses with user data, or anything with `Set-Cookie`. Bypass cache for `/admin`, `/api`, `/login` and session cookies.
3. After a release, purge only what changed (or rely on hashed asset names); record the purge in the release report.
4. Staging and preview hosts: no edge cache, `noindex` (`workflow/04-staging.md`).

## 6. WAF, bot and rate rules

1. Enable the provider's managed WAF rules for public apps; start in log/simulate mode for a few days, then block.
2. Edge rate limits for login, registration, password reset, search and public APIs complement application limits (`RATE_LIMIT_*`), never replace them.
3. Bot challenge on public forms via the provider's widget (Turnstile, reCAPTCHA, hCaptcha) verified server-side (`security/part-d`), with its origins added to the CSP.
4. Allow-list known integrations (payment callbacks, webhooks, SSO back-channel) so they are not challenged.

## 7. Record (template for `prod-docs/docs/operations/edge-and-dns.md`)

```markdown
# Edge and DNS — {domain}

| Item | Value |
|---|---|
| DNS provider / registrar | {…} (account owner: {role}; access: see prod-docs/credentials/{file}.md) |
| Proxy / CDN | {Cloudflare / none / …} |
| SSL mode | Full (strict) |
| Origin certificate | {Let's Encrypt auto-renew / origin cert, expires YYYY-MM-DD} |
| Origin protection | {firewall allow-list of proxy ranges / tunnel} |
| Real IP config | {nginx set_real_ip_from … / framework trusted proxies} |
| WAF | {managed rules: on (block) / simulate} |
| Cache rules | {static assets cached; bypass /admin, /api, /login, cookies} |
| Edge rate limits | {path → limit} |

## DNS records

| Host | Type | Value | Proxied | Purpose |
|---|---|---|---|---|
| {app.example.com} | A | {origin IP} | yes | application |

## Change log

| Date | Change | Previous value | By | Approved by |
|---|---|---|---|---|
```
