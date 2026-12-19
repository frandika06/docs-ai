# Requests Log — {Project Name}

> **Type:** TEMPLATE → output: `planning/requests-log.md`
> Every stakeholder request — features, changes, complaints, data fixes — recorded the moment it reaches the agent (chat, meeting summary, message forwarded by the owner). Answers "who asked for what, when, and where is it now".
> Rules: one row per request; never delete rows; newest at the top; link the task (`TASKS.md`) and the release that delivered it. A request that changes scope also needs a row in `planning/decisions-log.md` once the owner or client decides.

## Status values

| Status | Meaning |
|---|---|
| `NEW` | recorded, not yet assessed |
| `ACCEPTED` | will be done; task created |
| `HOLD` | waiting for someone (state who in Notes) |
| `REJECTED` | will not be done (reason in Notes) |
| `DONE` | delivered on `dev`/staging |
| `RELEASED` | in production (fill Release) |

## Requests

| ID | Date | Who (name / role) | Request | Source | Status | Task | Release | Notes |
|---|---|---|---|---|---|---|---|---|
| REQ-002 | {YYYY-MM-DD} | {Head of Finance} | {Export monthly report as PDF} | `planning/meetings/{YYYY-MM-DD}-{topic}.md` | ACCEPTED | TASK-014 | — | |
| REQ-001 | {YYYY-MM-DD} | {Owner} | {…} | chat | RELEASED | TASK-009 | v1.2.0 | |

Source examples: `chat`, `email {date}`, `meeting {file}`, `referensi-data/{file}`, `phone call (reported by owner)`.
