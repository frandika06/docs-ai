# KNOWN_ISSUES — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/KNOWN_ISSUES.md`
> Open problems, so the next agent does not debug the same thing twice. Keep open issues plus those resolved in the last 14 days; move older resolved rows to `RESOLVED.md` (template: `ai-rules/dev-docs-ai-templates/RESOLVED-template.md`). An issue that needs more than a paragraph gets its own file `dev-docs/ai/issues/YYYY-MM-DD-{slug}.md`.
> Update (T2): when an issue is found, changes status, or is resolved.
> Never paste secrets, tokens or personal data in reproduction steps.

## Open

| ID | Found | Repo | Area | Issue | Impact | Status | Workaround |
|---|---|---|---|---|---|---|---|
| ISS-007 | {YYYY-MM-DD} | {apps} | `{module}` | {…} | {LOW / MED / HIGH / CRITICAL} | {INVESTIGATING / WORKAROUND / WAITING_FIX / HOLD} | {…} |

For `HOLD`, write `waiting_for` and `since` in the Workaround column.

## Resolved (last 14 days)

| ID | Resolved | Fix | Commit |
|---|---|---|---|
| ISS-005 | {YYYY-MM-DD} | {…} | `{hash}` |

After fixing a bug, search for the same pattern in other modules and note the result here.

## Unverified

- Assumption (from code reading): {e.g. "no automated backup verification exists"}
