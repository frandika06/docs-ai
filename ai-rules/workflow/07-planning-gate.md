# 07 — Planning Gate (Plan Before Code)

> **Type:** RULE (read-only)
> **Read when:** before writing code for any task; when the owner asks for a new feature, menu, module, endpoint, report or integration; when a task grows during work.

No code is written before the work is planned. The size of the plan follows the size of the change. The gate exists so that agents build what was agreed, with the data model, permissions, security and tests designed up front, instead of improvising while coding.

Parameter: `PLANNING_GATE` in `dev-docs/ai/PROJECT_CONFIG.md` (`strict` default, or `light`).

## 1. Classify the change first

| Class | Examples | Required before coding | Owner approval before coding |
|---|---|---|---|
| **S — small** | bug fix with known cause, text/label change, style fix, refactor inside one module with no behaviour change, test-only change, dependency patch update | Batch plan (max 6 bullets: what, files, risk, verification) in chat | No (Section 2.2 items in `AGENTS.md` still need approval) |
| **M — feature** | new screen, menu, endpoint, field, report, export, filter, notification; any behaviour change users will notice; any schema change | **Feature spec** (`planning-templates/feature-spec.md` → `planning/features/YYYY-MM-DD-{slug}.md`) | `strict`: yes · `light`: no, but the spec is still written first and shown in the closing report |
| **L — large** | new module, new role or permission model, auth/session change, new external integration, data migration, multi-module change, anything in `AGENTS.md` Section 2.2 | Feature spec + module docs (`dev-docs/modules/{module}/` with state `Planned`) + ADR in `dev-docs/decisions/` when an architectural choice is made | Yes, always (both modes) |

When unsure between two classes, choose the larger one. If an S task turns out to change behaviour or schema, stop and upgrade it to M.

## 2. What a feature spec must contain

Use `ai-rules/planning-templates/feature-spec.md`. Minimum content:

1. **Source** — request ID (`planning/requests-log.md`), user story (`planning/prd.md`), or the owner's words with date.
2. **Scope** — in scope and explicitly out of scope.
3. **Roles and permissions** — who can see and do what; new permission names (`{module}.{action}`).
4. **Acceptance criteria** — numbered `AC-1, AC-2, …`, each testable, including at least one failure case and one unauthorised case.
5. **Data changes** — tables, columns, indexes, relations; UUID keys, soft delete, audit columns and audit trail per `coding-standards/13-database-standards.md`; migration and rollback.
6. **Routes / API** — paths, methods, names, middleware; API responses per `coding-standards/16-api-standards.md`.
7. **UI** — screens, states (empty, loading, error), per `coding-standards/15-ui-ux-standards.md`.
8. **Security** — relevant `security/` parts, throttling, PII fields, upload rules.
9. **Test plan** — which test proves each `AC-n` (unit, feature, browser), per `testing/qa-gate.md`.
10. **Risks and rollout** — data migration, feature flag, backward compatibility, effect on other modules.

Keep it short: a typical M spec is one page. Do not copy content that already exists in planning; link to it.

## 3. Approval

1. Show the spec summary in chat (scope, ACs, data changes, risks) and ask for approval in one question.
2. Record approval in the spec header: `Approved by owner on YYYY-MM-DD (chat)`. An unapproved spec has status `Draft`.
3. Scope changes during work (new AC, extra table, new role) go back through approval before coding them.
4. Owner says "skip the spec, just do it" for one task: allowed for M, recorded in the spec header as `Spec waived by owner on YYYY-MM-DD`. For L, state the risk once and ask for confirmation.

## 4. Working modes

| Mode | Behaviour at the gate |
|---|---|
| Discussion | Specs may be drafted only if the owner asks. No code. |
| Execution | Classify → plan / spec → approval (per Section 1) → code. |
| Autopilot | Items in the owner's approved list (`TASKS.md` or the owner's message) count as approved scope. Still write the spec for M/L items before coding them, mark assumptions as `Assumption:` lines, and continue. Work discovered along the way that is not in the list is **not** approved: add it to Next steps instead of building it. |

## 5. Forbidden

- Writing code for an M/L change and producing the spec afterwards to match the code.
- Inventing requirements, roles or business rules not found in planning, `referensi-data/` or the owner's words. Ask, or mark as `Assumption:` and get it confirmed.
- Starting a new module without a `dev-docs/modules/{module}/` entry.
- Treating "continue" or "fix everything" as approval of an L change.

## 6. After the work

- The spec status becomes `Done` with links to the commits, or `Partially done` with what is left.
- The QA result for every `AC-n` is recorded per `testing/qa-gate.md`.
- `dev-docs/modules/{module}/` is updated to what was actually built (documentation tier T2, `workflow/06-documentation-sync.md`).
