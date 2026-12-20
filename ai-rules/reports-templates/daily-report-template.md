# Daily Report — {Name / Role} — {YYYY-MM-DD}

> **Type:** TEMPLATE → output: `reports/daily/YYYY-MM/YYYY-MM-DD.md` (catch-up reports: one file per missed day, each with its true date)
> **Read when:** the owner asks for a daily report, a log-book entry, or reports for days that were missed ("susulan").
> Built from facts only: commit logs (`dev-docs/ai/commit-logs/YYYY-MM-DD.md`), task reports, `TASKS.md`, meeting notes and the owner's own notes. Never invent activities to fill a day.

## Rules

1. **True dates.** Each day's report lists only work done on that day. Catch-up reports are written later but keep the original date and say so in the header (`Written on YYYY-MM-DD as a catch-up`). Do not move work between days or periods without an explicit owner instruction (`reports-templates/README.md`).
2. **Audience language.** Daily reports usually go to a supervisor or client: plain language, no file paths, hashes or internal tool names unless the template of the institution asks for them.
3. **Days without development work** (meetings, coordination, support, documents) are reported from the owner's notes or meeting notes. If there is no source for a day, ask the owner instead of guessing.
4. **One source of truth.** Monthly reports are compiled from the daily reports and task reports of that month (`monthly-report-rules.md`); keep wording consistent.
5. If the institution has its own form (log-book, e-kinerja), fill the institution's fields from this file; keep this file as the source.

## Template

```markdown
# Daily Report — {YYYY-MM-DD} ({weekday})

| Item | Value |
|---|---|
| Name / role | {…} |
| Project / activity | {…} |
| Location / mode | {office / remote} |
| Written on | {YYYY-MM-DD}{ — catch-up} |

## Activities

| # | Time | Activity | Result / output | Evidence |
|---|---|---|---|---|
| 1 | {09:00–11:30} | {Developed the leave-request export feature} | {Export to Excel available for HR admins} | {task report link / document name} |
| 2 | {13:00–14:00} | {Coordination meeting with the HR team} | {Agreed approval flow, 3 decisions} | {meeting notes} |

## Issues and follow-up

- {issue} → {follow-up, who, when}

## Plan for the next working day

- {…}
```
