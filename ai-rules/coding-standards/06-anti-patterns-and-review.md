# 06 — Anti-Patterns and Review Questions

> **Type:** RULE (read-only)
> **Read when:** reviewing code (your own diff, another agent's work, or an existing codebase), before committing, or when touching legacy code.

Each item below is forbidden in new code. When found in code you touch, apply [07-quality-and-refactoring.md](./07-quality-and-refactoring.md) Section 2.

## 1. Structure

| Anti-pattern | Symptom | Fix |
|---|---|---|
| **God controller** | Controller with dozens of actions or over its hard limit in [01](./01-file-size-limits.md), validation + queries + mail + PDF in one method | Split per resource; Form Requests; services; jobs |
| **Fat model** | Model holds workflows, reports, salary calculation | Services / actions; model keeps relations, casts, scopes |
| **Helpers dumping ground** | `helpers.php` / `utils.ts` with unrelated functions | Topic classes / modules (`MoneyFormatter`, `DateRange`) |
| **Copy-paste module** | New module made by duplicating another and editing names | Extract shared base / components; reuse shared kernel |
| **Layer skipping** | Controller calls repository of another module, view queries the DB | Go through the owning module's service |
| **Logic in routes** | Closures, queries or redirects with logic in route files | Controller methods ([02](./02-route-organization.md)) |
| **Logic in views** | Queries, permission rules, calculations inside templates | Prepare data in the controller / view model |
| **Circular module dependencies** | Module A imports B and B imports A | Event, shared kernel, or move the concept |

## 2. Code-level

| Anti-pattern | Fix |
|---|---|
| Deep nesting (> 3 levels) | Guard clauses / early return |
| Magic numbers and strings (`status == 3`, `'approved'` scattered) | Enums / constants (`LeaveStatus::Approved`) |
| Boolean flag parameters (`save($data, true, false)`) | Separate methods or an options object |
| Long parameter lists (> 4) | DTO |
| Swallowed exceptions (`catch (e) {}`) | Handle, rethrow as a domain error, or log with context |
| `dd()`, `console.log`, `var_dump`, `print` left in code | Remove; use the logger |
| Commented-out code blocks | Delete; git keeps history |
| Dead code, unused imports, unused routes | Delete |
| `any` / untyped data in typed languages | Proper types / generics |
| String-built SQL with user input | Parameter binding / query builder |
| Reading `env()` / `process.env` outside config | Config layer |
| Business values in `.env` (quotas, fees, labels) | Settings / master data ([11](./11-feature-standards.md)) |
| Hard-coded URLs, emails, phone numbers, institution names | Config / settings / route names |
| TODO without owner or ticket | Record in `TECHNICAL_DEBT.md` or `TASKS.md`, reference the ID |

## 3. Data

| Anti-pattern | Fix |
|---|---|
| Auto-increment integer IDs exposed in URLs / APIs | UUIDv7 / ULID primary keys ([10](./10-database-standards.md)) |
| Hard delete of business records | Soft delete + restore + audit |
| N+1 queries | Eager loading; query count assertions in tests |
| Unbounded queries (`all()`, `SELECT *` without limit) on growing tables | Pagination, chunking, cursors |
| Money as float | Decimal or integer minor units |
| Local time stored in DB | Store UTC, display in `TIMEZONE` |
| Duplicate master data (two staff tables, two unit lists) | One source of truth, referenced by modules |
| Mass assignment without allow-list | Explicit `fillable` / DTO mapping |
| Missing FK constraints or indexes on FKs | Explicit constraints and indexes |

## 4. Front-end

| Anti-pattern | Fix |
|---|---|
| New ad-hoc component when the template / design system already has one | Reuse the existing component |
| Inline styles, random colours, one-off spacing | Design tokens / template classes ([12](./12-ui-ux-standards.md)) |
| Inline `<script>` and `onclick=""` handlers | Bundled modules (CSP) |
| CDN scripts / fonts | Self-hosted assets |
| Client-only permission checks | Backend enforces; UI only reflects |
| `fetch` calls scattered in components | Module API client + composable / hook |
| Loading all rows then filtering in the browser for large data | Server-side pagination / filtering |
| Console errors or warnings left in the page | Fix before commit (zero console errors) |
| Fixing a UI bug on one page while the same pattern is broken elsewhere | Fix the shared component / all occurrences |

## 5. Process

| Anti-pattern | Fix |
|---|---|
| Large refactor mixed into a feature commit | Separate batches and commits |
| "Fix" that hides the symptom (catch-all, `try/except: pass`, disabling validation) | Find and fix the root cause |
| Disabling a lint / static-analysis rule to make CI green | Fix the code; justified suppressions are line-level with a reason |
| Adding a dependency for one small function | Write the function or use what the stack already ships |

## 6. Review questions

Answer each question for the diff. A "bad" answer means: fix it, or record it in `TECHNICAL_DEBT.md` with a reason.

| # | Question | Bad answer |
|---|---|---|
| 1 | Would a new developer find this code where they expect it (module folder, layer)? | No |
| 2 | Does each class / function do one thing that its name describes? | No |
| 3 | Is any file, function or class over its limit ([01](./01-file-size-limits.md))? | Yes |
| 4 | Is there business logic or a query in a controller, route, view or model? | Yes |
| 5 | Is validation done server-side in a Request / validator / schema? | No |
| 6 | Can a user reach or change a record they do not own by changing an ID? | Yes |
| 7 | Is anything that should be configurable hard-coded (labels, quotas, emails, feature switches)? | Yes |
| 8 | Is the same logic or UI duplicated elsewhere and should be shared? | Yes |
| 9 | Are failure cases handled (invalid input, missing record, external service down, timeout)? | No |
| 10 | Does every new table follow [10](./10-database-standards.md) (UUID, audit columns, soft delete, constraints)? | No |
| 11 | Is the change covered by tests that would fail if the behaviour broke? | No |
| 12 | Does the UI look and behave like the rest of the app and the reference module? | No |
| 13 | Would this still perform with 100x the current data (pagination, indexes, N+1)? | No |
| 14 | Are secrets or personal data exposed in code, logs, responses or exports? | Yes |
| 15 | Is there a simpler way that the framework already provides? | Yes |
| 16 | Does the change follow framework conventions and the project's `STANDING_RULES.md`? | No |

When reviewing an existing codebase (adoption / audit), summarize findings per module with severity (high / medium / low) in `dev-docs/ai/TECHNICAL_DEBT.md` and propose a refactor order. Do not start a large refactor without the owner's approval (`AGENTS.md` Section 2.2).

---

Back to [index](./CODING_STANDARDS.md)
