# 06 — Anti-Patterns

> **Type:** RULE (read-only)
> **Read when:** reviewing code, before committing, or when touching legacy code.

Each item below is forbidden in new code. When found in code you touch, apply [11-enforcement.md](./11-enforcement.md).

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
| Business values in `.env` (quotas, fees, labels) | Settings / master data ([14](./14-feature-standards.md)) |
| Hard-coded URLs, emails, phone numbers, institution names | Config / settings / route names |
| TODO without owner or ticket | Record in `TECHNICAL_DEBT.md` or `TASKS.md`, reference the ID |

## 3. Data

| Anti-pattern | Fix |
|---|---|
| Auto-increment integer IDs exposed in URLs / APIs | UUIDv7 / ULID primary keys ([13](./13-database-standards.md)) |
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
| Inline styles, random colours, one-off spacing | Design tokens / template classes ([15](./15-ui-ux-standards.md)) |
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

---

Back to [index](./CODING_STANDARDS.md)
