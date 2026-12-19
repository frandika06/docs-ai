# Decisions Log — {Project Name}

> **Type:** TEMPLATE → output: `planning/decisions-log.md`
> Decisions made by the client or stakeholders (scope, business rules, priorities, data, UI wording, schedules). Prevents re-litigating settled questions and proves who agreed to what.
> Not the same as: `dev-docs/decisions/` (technical ADRs made inside the team) or `dev-docs/ai/STANDING_RULES.md` (the owner's permanent instructions to agents). If a stakeholder decision becomes a permanent working rule, add it to `STANDING_RULES.md` as well.
> Rules: one row per decision; never delete — supersede with a new row and set the old one to `SUPERSEDED by DEC-xxx`; newest at the top.

## Decisions

| ID | Date | Decided by | Decision | Context / options considered | Source | Affects | Status |
|---|---|---|---|---|---|---|---|
| DEC-002 | {YYYY-MM-DD} | {Client project lead} | {Leave approval needs one approver, not two} | {two-level approval slowed requests; option B rejected} | `planning/meetings/{file}.md` | {module `leave`, REQ-004} | ACTIVE |
| DEC-001 | {YYYY-MM-DD} | {Owner} | {…} | {…} | chat | {…} | SUPERSEDED by DEC-002 |

Status values: `ACTIVE`, `SUPERSEDED by DEC-xxx`, `REVOKED`.
