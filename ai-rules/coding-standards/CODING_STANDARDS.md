# Coding Standards — Index

> **Type:** RULE (read-only)
> **Read when:** at the start of any coding task, to pick the sections relevant to it. Do not read every file every time.

These standards make every project look like it was built by one disciplined team: modular folders per domain, grouped routes, layered code, safe data model, complete features and a consistent enterprise UI. They are part of the engineering baseline in `AGENTS.md` Section 2.6 and apply without being asked.

Project-specific deviations are allowed only through `dev-docs/ai/STANDING_RULES.md` (rules) or `dev-docs/ai/PROJECT_CONFIG.md` (parameters). Agents MUST NOT relax a standard on their own.

## Sections

| # | File | Type | Read when | Key rules |
|---|---|---|---|---|
| 01 | [01-file-size-limits.md](./01-file-size-limits.md) | RULE | Creating or growing a file; before commit | Controller <= 1000, service <= 800, model <= 300, page <= 500 lines (hard limits); function <= 50; nesting <= 3 |
| 02 | [02-route-organization.md](./02-route-organization.md) | RULE | Adding routes / endpoints / a module | One file per module; prefix + name + middleware groups; no closures; named resourceful routes; `/api/v1` |
| 03 | [03-view-ui-organization.md](./03-view-ui-organization.md) | RULE | Creating pages, components, layouts | Thin pages, one-responsibility components, shared `components/ui`, no logic or fetching in views |
| 04 | [04-separation-of-concerns.md](./04-separation-of-concerns.md) | RULE | Writing backend code; deciding where logic goes | Route → Controller → Request → Service → Repository → Model; DTOs; events/jobs; transactions in services |
| 05 | [05-framework-specific-guidelines.md](./05-framework-specific-guidelines.md) | GUIDE | First work in a stack in this project | Idiomatic patterns for Laravel, Node/Express/Nest, Nuxt/Next/Vue/React, Go, Python, mobile |
| 06 | [06-anti-patterns-and-review.md](./06-anti-patterns-and-review.md) | RULE + GUIDE | Reviewing code (own diff, others' work, audits); touching legacy code | God controller, fat model, magic values, N+1, auto-increment IDs, hard delete, AI-generated UI clutter; 16 review questions with "bad answer" column |
| 07 | [07-quality-and-refactoring.md](./07-quality-and-refactoring.md) | RULE + GUIDE | Before every commit; finding code that violates the standards; planning a refactor | Code-quality checklist (done-ness is in `testing/qa-gate.md`); boy-scout rule, `TECHNICAL_DEBT.md`, ask before big refactors; worked refactoring examples |
| 08 | [08-tools-detect-code-smells.md](./08-tools-detect-code-smells.md) | GUIDE | Setting up a repo; filling `LINT_CMD` | Formatter + linter + static analysis per stack; baselines; secret scanning |
| 09 | [09-project-structure.md](./09-project-structure.md) | RULE | New project or module; first edit in an unfamiliar repo | Module-first layout, naming conventions, shared kernel, `deploy/`, what never lives in a repo |
| 10 | [10-database-standards.md](./10-database-standards.md) | RULE | Any migration, model, seeder or schema change | UUIDv7/ULID keys (no auto-increment), soft delete, audit columns + audit trail, migration lifecycle, prod/demo seeders, UTC, money, master data |
| 11 | [11-feature-standards.md](./11-feature-standards.md) | RULE | Building a menu, module, import/export, documents, settings, notifications, integration | Complete CRUD, Excel import/export with templates, document templates, configurable over hard-coded, notifications, new-module checklist |
| 12 | [12-ui-ux-standards.md](./12-ui-ux-standards.md) | RULE | Building or changing any screen, email or public page | Template/design system first, anti AI slop, tables, forms, responsive check at 3 widths, accessibility, branding, neutral login, zero console errors |
| 13 | [13-api-standards.md](./13-api-standards.md) | RULE | Creating or changing any JSON endpoint, webhook or API contract | `/api/v1`, `data`/`meta` envelope, one error format with codes, mandatory pagination, whitelisted sort/filter, resources not models, idempotency keys, `X-Request-Id`, docs in the same batch |
| 14 | [14-logging-and-errors.md](./14-logging-and-errors.md) | RULE | Writing try/catch, exceptions, jobs, integrations, log statements | Domain exceptions + one global handler, no empty catch, log once, structured JSON logs with `request_id`, levels, never log secrets/PII, logs ≠ audit trail, branded error pages, debug off |

## Quick routing

| Task | Read |
|---|---|
| New project | 09, 10, 02, 04, 08, 12 |
| New module in an existing app | 09 §3, 11 §9, 10, 02, 12 |
| New CRUD menu | 11 §1, 02 §2, 03, 12 §4–5 |
| Migration / seeder | 10 |
| UI fix or new page | 12, 03 |
| Refactor / audit | 06, 07, 08, 10 |
| New API endpoint, AJAX endpoint or webhook | 13, 02 |
| Error handling, exceptions, jobs, logging | 14 |
| Before commit | 07, then `testing/qa-gate.md` |

## Related sections outside this folder

- Security baseline: `ai-rules/security/README.md`
- Self-UAT and browser verification: `ai-rules/testing/uat.md` (Section 5: browser validation); QA gate: `ai-rules/testing/qa-gate.md`
- Commits and branches: `ai-rules/workflow/02-commits.md`, `ai-rules/workflow/01-git-branching.md`
- Documentation tiers: `ai-rules/workflow/06-documentation-sync.md`
