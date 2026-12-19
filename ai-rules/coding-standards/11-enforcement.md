# 11 — Enforcement

> **Type:** RULE (read-only)
> **Read when:** deciding whether to refactor something you found, or how to report code that violates these standards.

## 1. New code

All new code MUST meet the coding standards (01–15) from the first commit. "We will clean it up later" is not allowed for new files.

## 2. Existing code you touch (boy-scout rule)

| Situation | Action |
|---|---|
| Small smell in the function / file you are changing (magic number, nesting, missing Form Request, inline query, unused import, console error) | **Fix it proactively** in the same batch. Mention it in the closing report. |
| You add code to a file that is over its hard limit | Extract at least the part you touch into the correct layer/file first, then add your change. |
| Same bug or smell pattern exists in other places of the module | Fix all occurrences in the module when the fix is mechanical and low-risk; otherwise list them. |
| Structural smell beyond your task (god controller, missing layer, wrong folder layout, auto-increment IDs on live tables, missing soft delete) | **Do not refactor now.** Record it in `dev-docs/ai/TECHNICAL_DEBT.md` (location, smell, impact, proposed fix, effort) and list it under Next steps in the closing report. |
| Refactor needs a structure change, DB migration on live data, or touches many modules | Ask the owner first with plan + rollback + verification (`AGENTS.md` Section 2.2). |

Keep refactors in **separate commits** from feature changes (`refactor(hr): extract EmployeeContractService`), so they can be reviewed and reverted independently.

## 3. When the owner asks for a refactor or audit

1. Inventory: list files over limits ([09](./09-tools-detect-code-smells.md) quick checks), anti-patterns ([06](./06-anti-patterns.md)) and data-model gaps ([13](./13-database-standards.md)) per module.
2. Prioritise: security/data risks first, then the most-changed modules, then size.
3. Plan small batches, each with tests green and behaviour unchanged ([10](./10-refactoring-examples.md)).
4. Track in `TECHNICAL_DEBT.md`; update status per batch.

## 4. Project overrides

A project MAY relax a limit or a convention (e.g. "controllers up to 700 lines in the legacy module until Q3") only through an entry in `dev-docs/ai/STANDING_RULES.md` naming the overridden file. Agents MUST NOT relax standards on their own.

## 5. Reporting

The closing report of each batch states:

- smells fixed proactively (one line each)
- new `TECHNICAL_DEBT.md` entries (IDs)
- any standard you could not meet and why

---

Back to [index](./CODING_STANDARDS.md)
