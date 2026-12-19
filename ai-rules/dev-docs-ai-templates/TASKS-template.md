# TASKS — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/TASKS.md`
> Active work only. Keep `TODO`, `IN_PROGRESS`, `HOLD`, and `DONE` from the last 7 days; move older `DONE` rows to `TASKS-ARCHIVE.md` (template: `ai-rules/dev-docs-ai-templates/TASKS-ARCHIVE-template.md`).
> Update (T1): whenever a task is created, started, put on hold, or finished. Stakeholder requests get a task here and a row in `planning/requests-log.md`.

## Status and priority

| Status | Meaning | Required fields |
|---|---|---|
| `TODO` | not started | — |
| `IN_PROGRESS` | being worked on now | — |
| `HOLD` | cannot continue until someone acts | `waiting_for` (person/role/event), `since` (date) |
| `DONE` | finished and verified | completion date, commit/release |

Priority: **P0** blocks release or production · **P1** this milestone · **P2** should do · **P3** nice to have.

Autopilot assumptions are marked `ASSUMPTION:` in Notes so the owner can review them.

## Active

| ID | Priority | Status | Task | Repo | Request | Notes |
|---|---|---|---|---|---|---|
| TASK-014 | P1 | IN_PROGRESS | {Export monthly report as PDF} | {apps} | REQ-002 | |
| TASK-013 | P2 | TODO | {…} | {…} | — | |

## On hold

| ID | Priority | Task | waiting_for | since | Follow-up |
|---|---|---|---|---|---|
| TASK-011 | P1 | {Integrate payroll API} | {vendor: API credentials} | {YYYY-MM-DD} | {owner asked again on YYYY-MM-DD} |

## Done (last 7 days)

| ID | Task | Completed | Commit / release |
|---|---|---|---|
| TASK-010 | {…} | {YYYY-MM-DD} | `{hash}` / v{x.y.z} |

## Suggested next (from analysis)

| Priority | Task | Why |
|---|---|---|
| P2 | {…} | {found while working on …} |

## Milestone

**{Milestone name}** — definition of done:
- [ ] {criterion}
- [ ] {criterion}
