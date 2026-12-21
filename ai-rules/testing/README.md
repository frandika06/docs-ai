# Testing

> **Type:** RULE (read-only) + TEMPLATE (Section 7) → output: `dev-docs/testing.md`
> **Read when:** before writing or running tests; before every commit (touched-area tests) and every push/release (full suite); when setting up a test environment.

Self-UAT, role testing, browser validation, test accounts and load tests: [uat.md](./uat.md).
Status words, Definition of Done and when a task may be called done: [qa-gate.md](./qa-gate.md).

## 1. When to run what

| Moment | MUST run | Command source |
|---|---|---|
| During work | tests for the code you are changing | `TEST_CMD` + filter |
| Before every commit | lint + tests for touched modules + self-UAT for user-facing changes | `LINT_CMD`, `TEST_CMD` (filtered) |
| Before push / release | **full** test suite, lint, build, browser check of changed screens | `TEST_CMD`, `LINT_CMD`, `BUILD_CMD` |
| After deploy | smoke test on the target environment | `workflow/03-release-sop.md` |
| After a bug fix | regression test that fails without the fix; search the same pattern elsewhere | — |

Commands come from `dev-docs/ai/PROJECT_CONFIG.md` (`TEST_CMD`, `LINT_CMD`, `BUILD_CMD`). If a command is missing or wrong, propose the correct value to the owner and record it there; do not improvise a different command each session.

A failing test is never skipped, deleted or weakened to make a batch pass. Fix the code, or, if the test is wrong, fix the test and say why in the commit body.

## 2. Test pyramid

Many fast unit tests, a solid layer of feature/integration tests through real HTTP and the real database engine, few browser end-to-end tests for critical flows.

| Layer | What it proves | Laravel | Node (Nuxt / Next / Express) | Go | Python (Django / FastAPI) |
|---|---|---|---|---|---|
| Unit | domain logic, services, validators | Pest / PHPUnit | Vitest / Jest | `go test` | pytest |
| Feature / integration | routes, auth, permissions, DB writes, queues, mail fakes | Pest feature tests (`actingAs`, HTTP calls) | Vitest/Jest + supertest or framework test utils | `httptest` + test DB | Django test client / FastAPI `TestClient` + pytest |
| Browser / E2E | critical user flows per role, console errors, layout | Playwright (or Dusk) | Playwright | Playwright | Playwright |
| Static | style, types, dead code | Pint, PHPStan/Larastan | ESLint, `tsc --noEmit` | `go vet`, staticcheck | ruff, mypy |

Minimum per feature: success path, validation failure, unauthorised role (403), unauthenticated (401/redirect), and the side effects (audit trail row, soft delete instead of hard delete, notification queued).

## 3. Test database and data safety

1. **Same engine as production.** Tests run on the same database engine and major version as production (`LOCAL_DB_ENGINE`). Do not substitute SQLite for MariaDB/MySQL/PostgreSQL: it hides real behaviour (UUID types, JSON, collation, constraints).
2. **Separate test database**, e.g. `{app}_test`, configured in the test environment file (`.env.testing`, `phpunit.xml`, `pytest.ini`, test config). Never point tests at the local development database.
3. **Never wipe local real data.** Before running anything that migrates fresh, truncates or refreshes the database (`RefreshDatabase`, `migrate:fresh`, `flush`, `reset`), confirm the target database name is the test database. If the local dev database holds data the owner imported (copies, reference data), treat it as precious: back it up to `backup/` before any destructive local operation, and ask first.
   - An environment flag is not proof. Flags such as `--env=testing` or `APP_ENV` silently fall back to `.env`, and so to the dev database, when the test environment file does not exist. Print the resolved database name with the same command and environment first, or set the database name inline for that command.
   - Cleanup, sync or comparison scripts that match IDs (`DELETE … WHERE id NOT IN (…)`) MUST be re-read after any ID or schema change, e.g. integer to UUID. Run them in a transaction, after a full dump of the database they touch.
4. Seeders/factories generate fake data only. No real personal data in fixtures.
5. Use only this project's databases on a shared database server (`collaboration/README.md`).

## 4. Local environment and ports

- Use `LOCAL_URL` from `PROJECT_CONFIG.md` for manual and browser checks (the project's real local host: Valet, Herd, Docker, etc.).
- MUST NOT run `kill $(lsof -ti :PORT)` or kill processes you did not start. Ports are shared with other projects and agents.
- If a process is needed (asset watcher, worker), start it, record its PID, stop only that PID when done.
- Do not start heavy services (containers, VMs) just to run tests unless the project requires them.

## 5. Flaky tests

- A test that fails intermittently is recorded in `dev-docs/testing.md` (Known flaky tests) with symptom and suspected cause, and fixed as technical debt.
- Re-running once to confirm flakiness is allowed; marking a test as skipped requires the owner's approval and a `TECHNICAL_DEBT.md` entry.

## 6. Evidence

Report what ran and the result (counts, failures) in the closing report and task report, using the table and status words in [qa-gate.md](./qa-gate.md) Section 5. "Tests pass" without output from this session is not evidence.

## 7. Template: project testing notes

Create `dev-docs/testing.md` on first test work. Keep it short and current.

~~~~markdown
# Testing — {Project Name}

## Commands (mirror of PROJECT_CONFIG)

| Purpose | Command |
|---|---|
| All tests | {TEST_CMD} |
| One module | {e.g. TEST_CMD --filter=Hris} |
| One file | {…} |
| Browser tests | {e.g. npx playwright test} |
| Coverage | {…} |

## Test environment

- Test database: {name, engine/version} — configured in {file}
- Required services: {Redis, mail sandbox, queue …}
- Setup: {commands}

## Structure and conventions

| Path | Contents |
|---|---|
| {tests/Unit} | {…} |
| {tests/Feature} | {…} |
| {tests/Browser or e2e/} | {…} |

Naming: {file and test naming}. Patterns: {DB reset strategy, factories, fakes for mail/queue/HTTP, auth helpers}.

## Known flaky tests

| Test | Symptom | Suspected cause | Since |
|---|---|---|---|

## Coverage targets

| Area | Target | Current |
|---|---|---|
| {auth, permissions, money calculations} | {90 %} | {…} |
~~~~
