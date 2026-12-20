# Feature Spec — Multi-level leave approval

| Item | Value |
|---|---|
| Class | L |
| Status | Draft — waiting for owner approval |
| Approval | — |
| Source | REQ-017; owner on 2026-03-04: "Plan number 2 in detail first." |
| Module(s) | `leave`, `org` (departments, reporting lines) |
| Repo(s) | apps |

## 1. Goal

Leave longer than 3 days needs approval from the supervisor **and** the department head; HR sees the final status. Today only the supervisor approves.

## Inventory and analysis

- Approval today: one `approved_by` column on `leave_requests`; logic in `LeaveApprovalService::approve()` (210 lines, no tests for rejection).
- Reporting lines: `employees.supervisor_id` exists; department heads are not modelled (`departments` has no head column).
- 1,240 historical requests; all single-level. They must stay readable.
- Notifications: e-mail on approve/reject via queued `LeaveDecisionMail`.

## 2. Scope

**In scope:** configurable approval levels per leave type and duration; department head role; approval history per request; notifications per level.
**Out of scope:** delegation while an approver is on leave (proposed for phase 3), mobile app.

## 3. Roles and permissions

| Role | Can | New permission |
|---|---|---|
| Supervisor | approve/reject level 1 | `leave.approvals.approve-level1` |
| Department head | approve/reject level 2 | `leave.approvals.approve-level2` |
| HR admin | configure rules, view all | `leave.approval-rules.manage` |

## 4. Acceptance criteria

| ID | Criterion | Type |
|---|---|---|
| AC-1 | 5-day annual leave: supervisor approves → status "Waiting for department head"; head approves → "Approved"; employee notified at each step | success |
| AC-2 | 2-day leave: supervisor approval is final (rule: ≤ 3 days = 1 level) | success |
| AC-3 | Rejection at any level ends the flow with the reason shown to the employee | failure |
| AC-4 | A supervisor cannot approve level 2, nor requests outside their reporting line (403) | authorisation |
| AC-5 | Every decision writes an approval history row and an audit trail row | data |
| AC-6 | Historical single-level requests display unchanged | data |

## 5. Data changes

| Table | Change | Notes |
|---|---|---|
| `approval_rules` | new | UUIDv7 PK, leave type, min days, levels; soft delete; audit columns |
| `leave_approvals` | new | UUIDv7 PK, `leave_request_id` FK, level, approver, decision, reason, decided_at; append-only |
| `departments` | add `head_employee_id` (UUID FK, nullable) | backfilled by HR in the UI |
| `leave_requests` | add `current_level`, `status` values `waiting_level_2` | old rows: `current_level = 1`, status unchanged |

Migration rollback: drop new tables and columns; old approval column is kept until phase 2 is stable.

## 10. Options, phases, risks and rollout

| Option | Pros | Cons |
|---|---|---|
| A — Rule table + approval history (recommended) | Configurable by HR, clear history, fits audit needs | More work now (≈ 4 batches) |
| B — Hard-coded second level for > 3 days | 1 batch | Every policy change needs a developer; no history per level |

| Phase | Scope | ACs | Status |
|---|---|---|---|
| 1 | Data model, rule table, department heads, migration of existing data | AC-5, AC-6 | Planned |
| 2 | Two-level flow, notifications, UI for approvers | AC-1–AC-4 | Planned |
| 3 | Delegation during approver absence (optional) | — | Proposed |

Risks: department heads missing in data → HR fills them before phase 2 goes live; payroll closing freeze (`RELEASE_FREEZE` 25–31 March) → release after 1 April.

## 11. Assumptions and open questions

- Assumption: the 3-day threshold applies to all leave types — to be confirmed by HR.
- Question: should HR be able to override a stuck approval? Recommendation: yes, with mandatory reason and audit row.
