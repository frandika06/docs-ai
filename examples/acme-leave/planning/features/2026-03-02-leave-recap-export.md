# Feature Spec — Monthly leave recap export

| Item | Value |
|---|---|
| Class | M |
| Status | Done |
| Approval | Requested by owner on 2026-03-02 ("HR needs a monthly leave recap they can download as Excel") |
| Source | REQ-014 |
| Module(s) | `leave` → `dev-docs/modules/leave/` |
| Repo(s) | apps |

## 1. Goal

HR admins download one Excel file per month with every approved, rejected and cancelled leave request, instead of copying rows from the screen.

## 2. Scope

**In scope:** export from the existing leave list, filtered by month and department; Excel (.xlsx) with Indonesian headers.
**Out of scope:** PDF version, scheduled e-mail of the recap (listed as a next step).

## 4. Acceptance criteria

| ID | Criterion | Type |
|---|---|---|
| AC-1 | HR admin picks March 2026 and "All departments" → downloads `rekap-cuti-2026-03.xlsx` with one row per request of that month | success |
| AC-2 | Month in the future → validation message, no file | failure |
| AC-3 | Employee and supervisor roles do not see the button; direct URL returns 403 | authorisation |
| AC-4 | National ID column is masked (`3171********0001`) unless the user has `leave.recap.export-unmasked` | data |
| AC-5 | Each export writes an audit trail row `leave.recap.exported` with month and filter | data |

## 6. Routes

| Method | Path | Name | Permission |
|---|---|---|---|
| GET | `/leave/recap/export` | `leave.recap.export` | `leave.recap.export` |

## 9. Test plan

| AC | Test | Layer |
|---|---|---|
| AC-1, AC-2 | `tests/Feature/Leave/RecapExportTest` | feature |
| AC-3 | `tests/Feature/Leave/RecapExportAuthorisationTest` | feature |
| AC-4, AC-5 | `tests/Feature/Leave/RecapExportTest::masks_national_id`, `::writes_audit_row` | feature |
| AC-1 | browser check as `hr-admin` at 3 widths | browser |

## 12. Result

| AC | Status | Evidence |
|---|---|---|
| AC-1 | PASS | feature test + `.artifacts/2026-03-03/recap-download.png` |
| AC-2 | PASS | feature test (422, message shown) |
| AC-3 | PASS | 2 tests; button hidden for `employee`, `supervisor` |
| AC-4 | PASS | feature test; opened file manually, column masked |
| AC-5 | PASS | feature test; `audit_logs` row checked |

Commits: `a1b2c3d`, `d4e5f6a`. Remaining work: none.
