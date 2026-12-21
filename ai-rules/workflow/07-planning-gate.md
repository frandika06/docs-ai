# 07 — Planning Gate (Plan Before Code)

> **Type:** RULE (read-only)
> **Read when:** before writing code for any task; when the owner asks for a new feature, menu, module, endpoint, report or integration; when a task grows during work.

No code is written before the work is planned. The size of the plan follows the size of the change. The gate exists so that agents build what was agreed, with the data model, permissions, security and tests designed up front, instead of improvising while coding. It must not add confirmation rounds that the owner would always answer with "yes".

Parameter: `PLANNING_GATE` in `dev-docs/ai/PROJECT_CONFIG.md` — `standard` (default) or `strict` (client or regulated projects where every feature needs sign-off).

## 1. Classify the change first

| Class | Examples | Required before coding | Wait for approval? |
|---|---|---|---|
| **S — small** | bug fix with known cause, text/label change, style fix, refactor inside one module with no behaviour change, test-only change, dependency patch update, a landing page section | Batch plan in chat (max 6 bullets: what, files, risk, verification) | No (`AGENTS.md` Section 2.2 items still need approval) |
| **M — feature** | new screen, menu, endpoint, field, report, export, filter, notification; public landing page for a module that replaced a standalone app; any behaviour change users will notice; any schema change | **Short feature spec** (Section 2) in `planning/features/` | `standard`: **no** — the owner's request or choice is the approval (Section 3). `strict`: yes |
| **L — large** | new module, new role or permission model, auth/session change, new external integration, data migration, multi-module or multi-phase work, anything in `AGENTS.md` Section 2.2 | **Inventory → analysis → plan**: full feature spec with options, recommendation and phases; module docs (`dev-docs/modules/{module}/`, state `Planned`); ADR in `dev-docs/decisions/` when an architectural choice is made | **Yes**, unless the owner already said to plan and then build (Section 3, rule 3) |

When unsure between two classes, choose the larger one. If an S task turns out to change behaviour or schema, stop and upgrade it to M.

## 2. The feature spec

Template: `ai-rules/planning-templates/feature-spec.md` → `planning/features/YYYY-MM-DD-{slug}.md` (date = day the plan was written). One folder for single features and multi-phase proposals, so the root of `planning/` stays clean.

| Section | M (short, ~15–30 lines) | L (full) |
|---|---|---|
| Source (request ID, user story, or the owner's words with date) | required | required |
| Scope in / out | required | required |
| Roles and permissions | if roles are affected | required |
| Acceptance criteria `AC-n` (testable; at least one failure case and one unauthorised case) | required | required |
| Data changes (UUID, soft delete, audit trail per `coding-standards/10-database-standards.md`; migration and rollback) | if schema changes | required |
| Routes / API (`coding-standards/13-api-standards.md`) | if routes change | required |
| UI states (`coding-standards/12-ui-ux-standards.md`) | if UI changes | required |
| Security (relevant `security/` parts, throttling, PII, uploads) | one line | required |
| Test plan: which test proves each `AC-n` (`testing/qa-gate.md`) | required | required |
| Options, recommendation, phases, risks and rollout | — | required |

Omit sections that do not apply instead of writing "n/a" everywhere. Do not copy content that already exists in planning; link to it. Keep it as small as the change: the goal is a clear agreement and a test plan, not a document for its own sake.

## 3. Approval

1. **The owner's request or choice is approval for S and M** in `standard` mode: a direct request ("add an export to the report page"), a pick from the numbered Next steps ("do 1–3", "do everything"), or "follow your best recommendation". Write the short spec, then build. Do not ask "shall I proceed?".
2. **L needs approval of the plan.** Show the summary in chat (options, recommendation, phases, ACs, data changes, risks) as one question, then stop. Record approval in the spec header: `Approved by owner on YYYY-MM-DD (chat)`. Until then the status is `Draft`.
3. **"Plan, then build" is approval in advance.** When the owner says "plan in detail, then build", "write the plan then do phase 1", or "plan then autopilot", write the plan and continue phase by phase without stopping. Record `Approved in advance by owner on YYYY-MM-DD (chat)`.
4. **`strict` mode:** M also waits for approval as in rule 2.
5. **Scope changes during work** (new AC, extra table, new role, new phase) that were not in the request or plan: build only what was agreed and list the rest under Next steps.
6. **Owner says "skip the spec, just do it":** allowed for M, recorded as `Spec waived by owner on YYYY-MM-DD`. For L, state the risk once and ask for confirmation.

## 4. Working modes

| Mode | Behaviour at the gate |
|---|---|
| Discussion | No spec, no files, no code — answer, compare options, recommend. Draft a spec only if the owner asks. |
| Analysis only | Inventory and analysis, written as a report; no code or data changes (`workflow/05-working-modes.md`). The report can become the "analysis" part of a later L spec. |
| Execution | Classify → plan or spec → approval only where Section 3 requires it → code. |
| Autopilot | Items in the owner's list (`TASKS.md` or the owner's message) count as approved scope. Write specs for M/L items before coding them, mark assumptions as `Assumption:` lines, use marked placeholders for missing data (`workflow/05-working-modes.md`), and continue. Work discovered along the way that is not in the list is **not** approved: add it to Next steps instead of building it. |

## 5. On hold

When the owner pauses a plan ("hold this, I need to confirm with the dean first"):

- Set the spec status to `On hold — waiting for {who / what decision} since YYYY-MM-DD`.
- Keep the spec in `planning/features/` — never in `dev-docs/temp/`, which is disposable.
- Mirror it in `TASKS.md` with status `HOLD`, `waiting_for` and `since` (`workflow/06-documentation-sync.md`).
- Mention open holds in the closing report's Next steps until they are resolved or cancelled.

## 6. Forbidden

- Writing code for an M/L change and producing the spec afterwards to match the code.
- Inventing requirements, roles or business rules not found in planning, `referensi-data/` or the owner's words. Ask, or mark as `Assumption:` and get it confirmed.
- Starting a new module without a `dev-docs/modules/{module}/` entry.
- Treating "continue" or "fix everything" as approval of an L change that was never planned.
- Asking for confirmation of something the owner has just requested or chosen (S/M in `standard` mode).

## 7. After the work

- The spec status becomes `Done` with links to the commits, or `Partially done` with what is left.
- The QA result for every `AC-n` is recorded per `testing/qa-gate.md`.
- `dev-docs/modules/{module}/` is updated to what was actually built (documentation tier T2, `workflow/06-documentation-sync.md`).
