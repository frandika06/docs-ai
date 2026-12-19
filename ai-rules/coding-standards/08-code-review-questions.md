# 08 — Code Review Questions

> **Type:** GUIDE (read-only)
> **Read when:** self-reviewing a diff before commit, reviewing another agent's or developer's work, or auditing an existing codebase.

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
| 10 | Does every new table follow [13](./13-database-standards.md) (UUID, audit columns, soft delete, constraints)? | No |
| 11 | Is the change covered by tests that would fail if the behaviour broke? | No |
| 12 | Does the UI look and behave like the rest of the app and the reference module? | No |
| 13 | Would this still perform with 100x the current data (pagination, indexes, N+1)? | No |
| 14 | Are secrets or personal data exposed in code, logs, responses or exports? | Yes |
| 15 | Is there a simpler way that the framework already provides? | Yes |
| 16 | Does the change follow framework conventions and the project's `STANDING_RULES.md`? | No |

When reviewing an existing codebase (adoption / audit), summarize findings per module with severity (high / medium / low) in `dev-docs/ai/TECHNICAL_DEBT.md` and propose a refactor order. Do not start a large refactor without the owner's approval (`AGENTS.md` Section 2.2).

---

Back to [index](./CODING_STANDARDS.md)
