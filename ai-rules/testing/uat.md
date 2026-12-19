# User Acceptance Testing (Self-UAT, Roles, Browser, Load)

> **Type:** RULE (read-only) + TEMPLATES (Sections 3, 4, 7) → outputs: `dev-docs/ai/TEST_ACCOUNTS.md`, `dev-docs/modules/{module}/rbac-matrix.md`, `reports/audit/YYYY-MM-DD-load-test.md`
> **Read when:** after implementing any user-facing change; before saying "done", "tested" or "passed"; before a release or a peak usage event.

## 1. Self-UAT per batch

Every batch that changes behaviour a user or API client can observe MUST be self-tested before commit.

| Check | Requirement |
|---|---|
| Where | `LOCAL_URL` (or staging when the owner asks). Never production unless approved for a smoke test |
| Success case | the main flow works end to end with valid data |
| Failure cases | invalid input, missing required fields, duplicate, unauthorised role, expired session, empty states |
| Side effects | database rows (UUID keys, soft delete), audit trail entry, files stored privately, jobs queued, notifications sent to the right recipient, cache invalidated |
| UI | browser validation (Section 5) |
| API | real requests (curl / HTTP client / Postman collection in `dev-docs/postman/`), status codes, error format, throttling |

Record results in the task report UAT table (`reports-templates/task-report-template.md`, Section 5). Any ❌: stop, fix, re-verify.

**"Passed" only with evidence** produced in this session: command output, response excerpt, screenshot path, test run summary. Otherwise write "not verified" and say why.

## 2. UAT per role

Authorisation bugs hide in the roles nobody tested. For any feature touching access control:

1. Identify every role that can reach the feature (from `planning/` and the permission seeders).
2. Fill or update the RBAC matrix (Section 4) for the module.
3. Log in as **each** role using its test account and verify: allowed actions work; forbidden actions are hidden in the UI **and** rejected by the server (403), including direct URL / API calls and other users' record IDs (IDOR).
4. Record one row per role in the UAT table.

## 3. Test accounts

- One account per role, per non-production environment, documented in `dev-docs/ai/TEST_ACCOUNTS.md`.
- **Passwords are never in that file.** They live in `{apps}/.env` (seeder input) or `prod-docs/credentials/`. The file names the key or credential file only.
- The owner's personal accounts and real users' accounts MUST NOT be used for testing.
- Test accounts use addresses/numbers controlled by the developer (or a mail sandbox). They are disabled or removed in production at go-live (`workflow/03-release-sop.md` Section 4).

Template → `dev-docs/ai/TEST_ACCOUNTS.md`:

~~~~markdown
# Test Accounts — {Project Name}

| Environment | Role | Login (username / email) | Password location | Notes |
|---|---|---|---|---|
| local | Super Admin | superadmin@example.test | `.env: SEED_SUPERADMIN_PASSWORD` | |
| local | {Module Admin} | {…} | `.env: {KEY}` | scope: {module} |
| staging | {Staff} | {…} | `prod-docs/credentials/staging-test-accounts.md` | |
~~~~

## 4. RBAC matrix

Template → `dev-docs/modules/{module}/rbac-matrix.md` (one per module; summarise in `MODULE_MAP.md`):

~~~~markdown
# RBAC Matrix — {Module}

| Action / screen | Super Admin | {Module Admin} | {Staff} | {Viewer} | Guest | Verified on |
|---|---|---|---|---|---|---|
| View list | ✅ | ✅ | ✅ own unit | ✅ | ❌ | {YYYY-MM-DD} |
| Create | ✅ | ✅ | ✅ | ❌ | ❌ | |
| Edit | ✅ | ✅ | ✅ own records | ❌ | ❌ | |
| Delete (soft) | ✅ | ✅ | ❌ | ❌ | ❌ | |
| Export | ✅ | ✅ | ❌ | ❌ | ❌ | |
| Settings | ✅ | ❌ | ❌ | ❌ | ❌ | |
~~~~

## 5. Browser validation

Use Playwright (or an equivalent headless browser) for every changed screen:

| Check | Requirement |
|---|---|
| Viewports | mobile (~375 px), tablet/small laptop (1024 px), desktop (1366–1440 px) |
| Console | **zero** errors (including CSP violations) and no failed network requests on load and on the tested interactions |
| Layout | no horizontal overflow, no overlapping or clipped elements, readable tables (scroll or stacked on mobile) |
| Flows | the success and failure cases from Section 1, per role from Section 2 |
| Exports | generated PDF / DOCX / XLSX files opened and checked: layout, fonts, page breaks, totals, no placeholders, correct data for the role |
| Screenshots | saved to `.artifacts/{YYYY-MM-DD}/{module}-{case}-{viewport}.png`; reference paths in the report |

Never save screenshots in the project root or a code folder. Browser profiles and session files go to `.private/`.

## 6. Notifications in non-production

- Email, SMS, chat and push notifications from local/staging go **only** to developer-controlled contacts or a mail sandbox. Never to real users, clients or the owner's personal contacts unless the owner asks for a specific test.
- Verify the recipient override is active before triggering bulk notifications.

## 7. Load testing before peak events

Before a known peak (exams, registration periods, announcements, payroll), when the owner asks or `STANDING_RULES.md` requires it:

1. Agree target and window with the owner. Prefer staging with production-like data volume; production only with explicit approval, off-peak.
2. Model realistic scenarios (login, the peak flow, read-heavy pages) with a tool such as k6, Locust or JMeter.
3. Ramp gradually; stop immediately on error-rate or latency breach.
4. Write a short report → `reports/audit/YYYY-MM-DD-load-test.md`:

~~~~markdown
# Load Test — {System} — {YYYY-MM-DD}

| Item | Value |
|---|---|
| Target / environment | {URL, staging/production (approved YYYY-MM-DD)} |
| Expected peak | {n concurrent users / requests per minute, source} |
| Scenario | {flows and mix} |
| Tool | {k6 / Locust / JMeter} |

| Stage | Users | Duration | p95 latency | Error rate | Server CPU / RAM / DB |
|---|---|---|---|---|---|

Verdict: {ready / ready with actions / not ready}
Bottlenecks found: {…}
Actions before the event: 1. {…}
~~~~

## 8. After a bug fix

1. Add a regression test that fails without the fix.
2. Search the codebase for the same pattern (same query, same missing check, same component) in other modules.
3. Fix in scope, or list the other occurrences in the closing report's Next steps.
