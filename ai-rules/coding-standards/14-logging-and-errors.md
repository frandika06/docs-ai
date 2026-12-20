# 14 — Logging and Error Handling

> **Type:** RULE (read-only)
> **Read when:** writing a `try/catch`, an exception class, a job, an external integration or a log statement; setting up a new app; investigating a production error.

Application code handles errors in one consistent way and leaves logs that let someone else find the cause without reproducing the problem. This file covers the application side. Security events and alerting: `security/part-q-security-monitoring-alerting.md`. Exceptional conditions (fail closed, atomicity, timeouts): `security/part-e-code-security-standards.md` Section 6. Log files on servers (rotation, retention): `operations/` and `server-ops/monitoring.md`.

Parameters from `PROJECT_CONFIG.md`: `LOG_FORMAT` (default `json`), `LOG_LEVEL_PRODUCTION` (default `info`), `LOG_RETENTION_DAYS` (default `90`), `PII_FIELDS`.

## 1. Error handling layers

| Layer | Does | Does not |
|---|---|---|
| Domain / service | Throws **named domain exceptions** (`InvoiceAlreadyPaid`, `QuotaExceeded`) with a stable error code | Return `false`/`null` to signal failure; catch and hide |
| Integration client | Wraps third-party errors in its own exception (`PaymentGatewayUnavailable`) with timeout/retry policy | Leak vendor exceptions or raw responses upward |
| Controller / handler | Lets exceptions bubble up; handles only expected, local cases | Build error responses by hand; `catch (Exception $e) { return back(); }` |
| Global handler (one per app) | Maps exceptions to HTTP status + error code + safe message + `request_id` (`13-api-standards.md` Section 4); renders branded error pages for web; logs once | Show stack traces, SQL or paths to users |
| Jobs / workers | Retry with backoff for transient errors; move to failed-jobs / dead-letter after the cap; log and alert | Swallow failures; retry forever |

Rules:
1. **No empty catch blocks** and no catch-all that only logs and continues as if nothing happened. Catch only what you can handle.
2. **Log once, where handled.** Do not log the same exception at every layer.
3. Keep the original exception as the cause when wrapping (`previous`, `%w`, `from e`, `cause`).
4. Validation errors are expected outcomes, not exceptions to log as errors.
5. Errors in authentication, authorisation, payment and permission checks **fail closed** (deny).

## 2. User-facing errors

1. Branded error pages for web apps: 403, 404, 419 (session expired), 429, 500, 503 (maintenance), using the project's layout, in the UI language(s), with a way back and the `request_id` shown as a short reference for support.
2. Messages are short, human and actionable ("Your session expired. Please sign in again."). Never technical details.
3. Forms keep the user's input after a validation error (except passwords).
4. Debug mode is **off** outside local development (`APP_DEBUG=false` or equivalent). The app refuses to start in production with debug on.

## 3. Log format and content

1. **Structured logs** (`LOG_FORMAT: json`) in staging and production; human-readable format MAY be used locally.
2. Every entry has: `timestamp` (UTC, ISO 8601), `level`, `message`, `request_id`, `app`, `env`, and where available `user_id` (UUID), `module`, `event`, `duration_ms`.
3. `message` is a constant sentence; variable data goes into context fields (`"Invoice payment failed"` + `{"invoice_id": "…", "gateway": "…"}`), so logs can be searched and grouped.
4. **Correlation:** the `request_id` from the incoming request (`X-Request-Id`) is attached to every log line, passed to queued jobs, and sent to internal services and integrations that accept it.
5. Event names follow `{module}.{entity}.{action}` (`billing.invoice.paid`), the same naming as audit trail events.

## 4. Levels

| Level | Use for | Example |
|---|---|---|
| `debug` | Developer detail; off in production | query timing while investigating |
| `info` | Normal business events worth counting | `billing.invoice.paid`, job finished |
| `notice` / `warning` | Unexpected but handled; may need attention | retry succeeded after timeout, deprecated endpoint used, slow query |
| `error` | An operation failed and the user or a job was affected | unhandled exception, job moved to failed |
| `critical` / `alert` | The system or a core function is down; someone must act now | database unreachable, payment gateway down, disk full |

`error` and above feed alerting per Part Q. A log level that fires constantly without action is fixed (lower level or fix the cause), not ignored.

## 5. Never log

- Passwords, password hashes, tokens, API keys, session IDs, cookies, authorization headers, OTPs, private keys, full card numbers
- Full request or response bodies of auth, payment or upload endpoints
- Personal data listed in `PII_FIELDS` in clear text: mask it (`08123****890`, `j***@example.com`) or log only the record UUID
- Contents of `.env` or configuration dumps

Log redaction is configured centrally (processor / formatter / middleware), not left to each call site.

## 6. Logs are not the audit trail

| | Application logs | Audit trail |
|---|---|---|
| Purpose | Operate and debug | Accountability: who changed what, when, from where |
| Storage | Log files / log service, rotated | Database, append-only (`10-database-standards.md`) |
| Retention | `LOG_RETENTION_DAYS` | `AUDIT_RETENTION_DAYS` |
| Readers | Developers, DevOps | Admins, auditors, through the app UI |

Business changes MUST be written to the audit trail even if they are also logged.

## 7. Observability basics (every deployed app)

1. Health endpoint (`/health` or `/up`): cheap liveness, plus a readiness check of database, cache and queue; no secrets or versions in the output (`operations/` health-check template).
2. Failed jobs are visible (admin page or dashboard) and alert above a threshold.
3. Slow requests and slow queries above a threshold are logged at `warning` with `duration_ms`.
4. Error tracking (Sentry, GlitchTip, Bugsnag or equivalent) SHOULD be configured in staging and production, with PII scrubbing on and the release version tagged. Adding the service is a new dependency: ask first (`AGENTS.md` Section 2.2).
5. Log storage and rotation follow `operations/` (log rotation) so disks never fill.

## 8. Commit hygiene

Before every commit, remove: `dd()`, `dump()`, `var_dump`, `print_r`, `console.log`, `print()`, `fmt.Println` debugging, `debugger;` statements, and temporary log lines. Intentional logs go through the project logger, never `echo`/`console.log`.

## 9. Tests

Critical flows include failure-path tests: dependency timeout, invalid payload, permission error, job failure. Assert the user-facing result (status, error code, message) and, where it matters, that the error was logged or the job moved to failed. See `testing/qa-gate.md`.
