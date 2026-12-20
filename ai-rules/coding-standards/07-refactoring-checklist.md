# 07 — Pre-Commit Quality Checklist

> **Type:** RULE (read-only)
> **Read when:** before every commit (step 5 of the work loop in `AGENTS.md`).

Run through this list for every file you created or changed. Any unchecked item MUST be fixed before committing, or recorded with a reason in `dev-docs/ai/TECHNICAL_DEBT.md` when fixing it is out of scope.

## Structure

- [ ] No file over its hard limit; no function over 50 lines; nesting <= 3 ([01](./01-file-size-limits.md))
- [ ] Code lives in the right module folder ([12](./12-project-structure.md))
- [ ] Routes grouped per module with prefix, name and middleware; no closures; APIs under `/api/v1` ([02](./02-route-organization.md))
- [ ] Controllers are thin; validation in Request/validator; logic in services; queries in repositories / query objects ([04](./04-separation-of-concerns.md))
- [ ] Pages compose components; no duplicated forms; shared UI reused ([03](./03-view-ui-organization.md))

## Correctness and safety

- [ ] Inputs validated server-side; outputs escaped; no string-built SQL
- [ ] Authorization checked at route **and** record level (no IDOR)
- [ ] Multi-step writes in a transaction; side effects queued where slow
- [ ] Errors handled with specific exceptions; no swallowed errors; no stack traces to users
- [ ] No secrets, tokens or personal data in code, logs, fixtures or commit message

## Data model (when migrations changed)

- [ ] UUIDv7 / ULID primary and foreign keys; no auto-increment entity IDs
- [ ] Audit columns, soft delete (business entities), FK constraints, indexes ([13](./13-database-standards.md))
- [ ] Migration is reversible and backward-compatible if the app is live

## Feature and UI (when user-facing)

- [ ] CRUD complete per [14](./14-feature-standards.md) (list/search/filter/paginate, create, edit, detail, soft delete with confirm, restore)
- [ ] UI follows the template / design system and [15](./15-ui-ux-standards.md); UI text in `UI_LANGUAGES`, non-technical
- [ ] Verified in a browser at mobile, 1024 px and desktop; zero console errors

## Hygiene

- [ ] No debug output (`dd`, `console.log`, `print`), commented-out code, unused imports
- [ ] No magic numbers/strings; enums/constants used
- [ ] New `.env` keys added to `.env.example` with placeholders
- [ ] Linter, formatter and static analysis pass (`LINT_CMD`) ([09](./09-tools-detect-code-smells.md))
- [ ] Tests added/updated for the change and passing (`TEST_CMD`)
- [ ] Comments explain **why**, not **what**
- [ ] JSON endpoints follow [16](./16-api-standards.md); exceptions and logs follow [17](./17-logging-and-errors.md)
- [ ] Before calling the task done: QA gate (`testing/qa-gate.md`) — every acceptance criterion `PASS` with evidence

---

Back to [index](./CODING_STANDARDS.md)
