# ADR {NNN} — {Decision Title}

> **Type:** TEMPLATE → output: `dev-docs/decisions/{NNN}-{slug}.md` (e.g. `001-modular-monolith.md`; numbers are sequential and never reused)
> Architecture Decision Record for a technical choice that is hard to reverse: framework or core library, architecture pattern, database strategy, auth approach, rendering model, deployment method, baseline exceptions.
> Client/stakeholder business decisions go to `planning/decisions-log.md`; owner working rules go to `dev-docs/ai/STANDING_RULES.md`.
> Never edit an accepted ADR's decision; write a new ADR that supersedes it and update the old one's status.

| Item | Value |
|---|---|
| Status | {Proposed / Accepted / Deprecated / Superseded by ADR-{NNN}} |
| Date | {YYYY-MM-DD} |
| Decided by | {owner / owner + team} |
| Related | {REQ-xxx, DEC-xxx, TASK-xxx, ADR-xxx} |

## Context

{The situation and the problem. Why decide now. Constraints: technical, business, time, team, security baseline.}

## Options considered

| Option | Pros | Cons |
|---|---|---|
| A — {…} | {…} | {…} |
| B — {…} | {…} | {…} |

## Decision

{What was chosen and how it will be implemented. One paragraph.}

## Consequences

- Positive: {…}
- Trade-offs: {…}
- Risks and mitigations: {…}
- Follow-up tasks: {TASK-xxx}
