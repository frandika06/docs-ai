# Part E — Secure Coding, Dependencies, Rate Limits and Security Testing

> **Type:** RULE (read-only)
> **Read when:** writing code, adding or upgrading a dependency, setting up CI scans, planning a security self-assessment.

## 1. Secure coding rules

| Rule | Detail |
|---|---|
| No dynamic execution | No `eval`, `new Function`, `assert` with strings, `create_function`, `exec`/`system` with user input, template rendering of user-supplied templates |
| Secure randomness | Tokens, IDs, OTPs from a CSPRNG (`random_bytes`, `crypto.randomBytes`/`randomUUID`, `crypto/rand`, `secrets`). Never `rand`, `mt_rand`, `Math.random` for security. |
| Constant-time compare | Compare secrets/signatures with `hash_equals`, `crypto.timingSafeEqual`, `subtle.ConstantTimeCompare`, `hmac.compare_digest` |
| Cryptography | Use framework/library primitives (AES-GCM, libsodium). No home-made crypto, no ECB, no MD5/SHA-1 for security. TLS 1.2+ for all outbound calls; never disable certificate verification. |
| Numbers and money | Validate ranges; use integer minor units or decimal types for money; guard against overflow in quantities |
| Webhooks | Verify signatures (HMAC + timestamp tolerance), idempotency keys, replay protection |
| Outbound integrations | Treat third-party API responses as untrusted input (validate schema, timeouts, size limits) |
| Logging | Never log secrets, tokens, passwords, full card numbers or national ID numbers; mask PII (Part K). Security events go to Part Q logging. |
| Fail closed | On authorisation/validation errors, deny; never default to allow |

## 2. Dependency and supply chain policy (OWASP A03:2025)

1. Adding a **new** dependency (package, CDN, external script, SaaS SDK) requires owner approval: name, purpose, licence, maintenance status, alternatives considered (`AGENTS.md` 2.2).
2. Prefer the framework's built-in feature over a new package.
3. Lock files (`composer.lock`, `package-lock.json`/`pnpm-lock.yaml`, `go.sum`, `poetry.lock`/`uv.lock`) are committed; installs in CI/production use the lock (`npm ci`, `composer install --no-dev`).
4. Pin exact versions for anything loaded at runtime from outside the bundle.
5. Run the dependency audit before adding/upgrading and before every release. Critical/high findings block a release unless the owner accepts the risk in writing (recorded in `KNOWN_ISSUES.md` with a due date).
6. Review changelogs before major upgrades; check maintainer reputation and typosquatting for unfamiliar packages. **Verify that a package really exists on the official registry before adding it**: AI tools invent plausible package names that attackers then register (slopsquatting, Part S §1).
7. Remove unused dependencies.
8. **Abandoned packages**: a dependency with no release for 2 years, an archived repository or a single unresponsive maintainer is recorded in `TECHNICAL_DEBT.md` with a replacement plan. Do not add new ones.
9. **Official sources only**: install from the official registry of each ecosystem; no packages from personal forks, gists or unknown mirrors without owner approval. Avoid running install scripts of unfamiliar packages (`npm ci --ignore-scripts` when the project allows it).
10. **SBOM**: generate a Software Bill of Materials (CycloneDX or SPDX, e.g. `cyclonedx-npm`, `cyclonedx-php-composer`, `syft`) for every release and keep it with the release report.
11. **Build integrity**: production builds come from a tagged commit; release artifacts carry a SHA-256 checksum verified on the server; nobody edits code on a server (see `workflow/03-release-sop.md`).
12. **CI and tooling**: when CI exists, pin third-party actions/images to a version or digest, give pipeline tokens least privilege, and never expose secrets to pull requests from forks. Developer tools, editor extensions and agent tools are dependencies too: add them only with owner approval.

| Stack | Audit command |
|---|---|
| PHP | `composer audit` |
| Node | `npm audit --omit=dev` / `pnpm audit --prod` |
| Go | `govulncheck ./...` |
| Python | `pip-audit` |
| Containers | `trivy image {image}:{tag}` (Part M) |

## 3. Rate limiting (all APIs)

- Every API route has a limit (`RATE_LIMIT_API`, default 60/min/user); public endpoints `RATE_LIMIT_PUBLIC` (default 30/min/IP). Auth endpoints follow Part C.
- Expensive operations (exports, reports, bulk actions, AI/LLM calls, file conversion) get stricter, dedicated limits and/or queues.
- Enforce maximum page size, request body size, upload size and query timeouts (OWASP API4: unrestricted resource consumption).
- Business flows that can be abused in bulk (voucher claims, registrations, bookings) need per-account limits and bot protection (OWASP API6).

## 4. Static and dynamic testing

| Check | When | Example tools |
|---|---|---|
| Secret scan | Every commit/push (Part A) | gitleaks |
| SAST / linters with security rules | Every push to `dev` (CI) or before release | PHPStan/Larastan, Psalm taint, Semgrep, ESLint security plugin, gosec, Bandit |
| Dependency audit | Before release; weekly when CI exists | Section 2 table |
| DAST baseline | Before go-live and after major changes, **against local or staging only** | OWASP ZAP baseline scan |
| Header/TLS check | Before go-live | `curl -I`, testssl.sh |

## 5. Penetration testing (gray-box self-assessment)

- Scope: **only applications the owner owns or operates**, in local or staging, or production with the owner's explicit approval and an agreed window.
- You MUST NOT scan, probe or test third-party systems, shared infrastructure or other tenants without **written authorisation** from their owner. If a target's ownership is unclear, stop and ask.
- Method: gray box — authenticated as each role with test accounts, source code available. Cover the OWASP Top 10 and API Top 10 categories and ASVS Level 2 requirements relevant to the app; record evidence (request/response, screenshot path in `.artifacts/`).
- Never run destructive payloads, denial-of-service or data-modifying tests against production. Use synthetic test data.
- Output: a security assessment report from `reports-templates/README.md` (findings with severity, evidence, recommendation, status), mapped to standards via Part R. Findings become tasks; retest after fixes.

---
Back to [Security Baseline](./README.md)

## 6. Exceptional conditions (OWASP A10:2025)

Unexpected states (errors, timeouts, missing or partial data, resource exhaustion) MUST leave the system safe and consistent.

1. **Fail closed**: on any error during authentication, authorisation, validation, payment or permission checks, deny. Never fall back to "allow" or to a default role.
2. **One global handler** per app maps exceptions to a consistent error response (status, error code, user-safe message, request ID). Users never see stack traces, SQL, file paths or library versions; details go to logs (Part Q).
3. **No swallowed errors**: every `catch` either handles the condition, rethrows a domain error, or logs with context. Empty catch blocks are forbidden (`coding-standards/06-anti-patterns-and-review.md`).
4. **Atomicity**: multi-step writes run in a transaction; on failure everything rolls back. Side effects that cannot roll back (emails, payments, external calls) run after commit or through a queue with idempotency keys.
5. **External calls**: always set timeouts; retry only idempotent operations, with exponential backoff and a cap; use a circuit breaker or fallback for critical integrations (`integrations/`). Treat a third-party response as untrusted input.
6. **Missing and partial data**: validate presence and type of every field you depend on, including from your own database and queues; handle `null`, empty collections and unexpected enum values explicitly.
7. **Resource limits**: bound memory, file size, page size, recursion and execution time; release files, locks and connections in `finally`/`defer`/`using` blocks.
8. **Async work**: unhandled promise rejections and job failures are caught and logged; failed jobs go to a dead-letter / failed-jobs table with retry and alerting, never silently dropped.
9. **Startup and configuration**: the app refuses to start with missing or invalid security-relevant configuration (app key, DB credentials, `APP_ENV`), instead of starting with insecure defaults.
10. **Test it**: include failure-path tests (timeout, invalid payload, dependency down, permission error) for every critical flow.
