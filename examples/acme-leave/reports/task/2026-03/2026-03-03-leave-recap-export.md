---
date: 2026-03-03
title: Monthly leave recap export for HR
repo: apps
category: fullstack
module: leave
branch: dev
commits: [a1b2c3d, d4e5f6a]
status: committed
requested_by: owner
---

# Monthly leave recap export for HR

## 1. Description

Added an Excel export of leave requests per month and department to the leave list. Only HR admins see the export button. National ID numbers are masked unless the user has the unmasked-export permission, and every export is recorded in the audit trail. The export runs through the existing export service, so it shares the header style and file naming of other exports.

## 2. Purpose and benefit

- HR no longer copies rows from the screen to prepare the monthly recap.
- Personal data stays masked by default; each download is traceable.

## 3. Files changed

**apps**
- `app/Modules/Leave/Http/Controllers/LeaveRecapExportController.php` — new single-action controller
- `app/Modules/Leave/Http/Requests/LeaveRecapExportRequest.php` — month and department validation
- `app/Modules/Leave/Exports/LeaveRecapExport.php` — sheet layout, masking
- `routes/modules/leave.php` — `leave.recap.export` route under the `leave.recap.export` permission
- `resources/views/livewire/leave/index.blade.php` — export button and month picker
- `tests/Feature/Leave/RecapExportTest.php`, `RecapExportAuthorisationTest.php` — 7 tests

## 4. Code snapshots

### 4.1 Masking the national ID

File: `apps/app/Modules/Leave/Exports/LeaveRecapExport.php`

After:
```php
'national_id' => $user->can('leave.recap.export-unmasked')
    ? $row->employee->national_id
    : Mask::nationalId($row->employee->national_id),
```

## 5. Verification and UAT

Environment: `https://acme-leave.test` · Accounts: `hr-admin`, `supervisor`, `employee` (from `TEST_ACCOUNTS.md`)

| # | Test | Type | Result | Evidence |
|---|---|---|---|---|
| 1 | AC-1 March 2026 export downloads with one row per request | success | PASS | `RecapExportTest` + `.artifacts/2026-03-03/recap-download.png` |
| 2 | AC-2 future month rejected with message | failure | PASS | `RecapExportTest::rejects_future_month` (422) |
| 3 | AC-3 employee and supervisor get no button and 403 on the URL | RBAC | PASS | `RecapExportAuthorisationTest` (2 tests) |
| 4 | AC-4 national ID masked without permission | data | PASS | feature test + file opened manually |
| 5 | AC-5 audit row `leave.recap.exported` written | data | PASS | feature test; row checked in `audit_logs` |
| 6 | Leave module tests | automated | PASS | `php artisan test --filter=Leave` → 48 passed |
| 7 | Browser check at 375 px, 1024 px, 1440 px | UI | PASS | 3 screenshots in `.artifacts/2026-03-03/`, 0 console errors |
| 8 | Workspace check | automated | PASS | `bash ai-rules/tools/check.sh` → 0 fail, 0 warn |

Side effects checked: audit trail row, no file stored on disk (streamed download).

Task status: `DONE`.

## 6. Documentation updated

- T1: commit log 2026-03-03, `CURRENT_STATE.md`, `TASKS.md`
- T2: `dev-docs/modules/leave/routes.md`, `permissions.md`; `dev-docs/CHANGELOG.md` `[Unreleased]` → Added
- T3: not applicable (not released)
