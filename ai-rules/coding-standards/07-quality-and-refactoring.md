# 07 — Code Quality Checklist and Refactoring

> **Type:** RULE (Sections 1–2) + GUIDE (Section 3) (read-only)
> **Read when:** before every commit (Section 1); when you find code that violates the standards, or the owner asks for a refactor or audit (Section 2); when planning or explaining a refactor (Section 3).

This file covers **code quality** only. Whether a task may be called done (tests, evidence, UAT, Definition of Done) is decided by `testing/qa-gate.md`; security items before merge are in `security/part-i-security-pre-merge-checklist.md`. The three lists do not repeat each other.

## 1. Pre-commit code quality checklist

Run through this list for every file you created or changed. Any unchecked item MUST be fixed before committing, or recorded with a reason in `dev-docs/ai/TECHNICAL_DEBT.md` when fixing it is out of scope.

### Structure

- [ ] No file over its hard limit; no function over 50 lines; nesting <= 3 ([01](./01-file-size-limits.md))
- [ ] Code lives in the right module folder ([09](./09-project-structure.md))
- [ ] Routes grouped per module with prefix, name and middleware; no closures; APIs under `/api/v1` ([02](./02-route-organization.md))
- [ ] Controllers are thin; validation in Request/validator; logic in services; queries in repositories / query objects ([04](./04-separation-of-concerns.md))
- [ ] Pages compose components; no duplicated forms; shared UI reused ([03](./03-view-ui-organization.md))

### Correctness and safety

- [ ] Inputs validated server-side; outputs escaped; no string-built SQL
- [ ] Authorization checked at route **and** record level (no IDOR)
- [ ] Multi-step writes in a transaction; side effects queued where slow
- [ ] Errors handled per [14](./14-logging-and-errors.md): domain exceptions, no swallowed errors, no stack traces to users
- [ ] No secrets, tokens or personal data in code, logs, fixtures or commit message

### Data model (when migrations changed)

- [ ] UUIDv7 / ULID primary and foreign keys; no auto-increment entity IDs
- [ ] Audit columns, soft delete (business entities), FK constraints, indexes ([10](./10-database-standards.md))
- [ ] Migration is reversible and backward-compatible if the app is live

### Feature and UI (when user-facing)

- [ ] CRUD complete per [11](./11-feature-standards.md) (list/search/filter/paginate, create, edit, detail, soft delete with confirm, restore)
- [ ] UI follows the template / design system and [12](./12-ui-ux-standards.md); UI text in `UI_LANGUAGES`, non-technical

### Hygiene

- [ ] No debug output (`dd`, `console.log`, `print`), commented-out code, unused imports
- [ ] No magic numbers/strings; enums/constants used
- [ ] New `.env` keys added to `.env.example` with placeholders
- [ ] Linter, formatter and static analysis pass (`LINT_CMD`) ([08](./08-tools-detect-code-smells.md))
- [ ] Comments explain **why**, not **what**
- [ ] JSON endpoints follow [13](./13-api-standards.md)

## 2. Enforcement

### 2.1 New code

All new code MUST meet the coding standards (01–14) from the first commit. "We will clean it up later" is not allowed for new files.

### 2.2 Existing code you touch (boy-scout rule)

| Situation | Action |
|---|---|
| Small smell in the function / file you are changing (magic number, nesting, missing Form Request, inline query, unused import, console error) | **Fix it proactively** in the same batch. Mention it in the closing report. |
| You add code to a file that is over its hard limit | Extract at least the part you touch into the correct layer/file first, then add your change. |
| Same bug or smell pattern exists in other places of the module | Fix all occurrences in the module when the fix is mechanical and low-risk; otherwise list them. |
| Structural smell beyond your task (god controller, missing layer, wrong folder layout, auto-increment IDs on live tables, missing soft delete) | **Do not refactor now.** Record it in `dev-docs/ai/TECHNICAL_DEBT.md` (location, smell, impact, proposed fix, effort) and list it under Next steps in the closing report. |
| Refactor needs a structure change, DB migration on live data, or touches many modules | Ask the owner first with plan + rollback + verification (`AGENTS.md` Section 2.2). |

Keep refactors in **separate commits** from feature changes (`refactor(hr): extract EmployeeContractService`), so they can be reviewed and reverted independently.

### 2.3 When the owner asks for a refactor or audit

1. Inventory: list files over limits ([08](./08-tools-detect-code-smells.md) quick checks), anti-patterns ([06](./06-anti-patterns-and-review.md)) and data-model gaps ([10](./10-database-standards.md)) per module.
2. Prioritise: security/data risks first, then the most-changed modules, then size.
3. Plan small batches, each with tests green and behaviour unchanged (Section 3).
4. Track in `TECHNICAL_DEBT.md`; update status per batch.

### 2.4 Project overrides

A project MAY relax a limit or a convention (e.g. "controllers up to 700 lines in the legacy module until Q3") only through an entry in `dev-docs/ai/STANDING_RULES.md` naming the overridden file. Agents MUST NOT relax standards on their own.

### 2.5 Reporting

The closing report of each batch states:

- smells fixed proactively (one line each)
- new `TECHNICAL_DEBT.md` entries (IDs)
- any standard you could not meet and why

## 3. Refactoring examples

### Example 1 — God controller (3,500 lines, 40+ methods)

**Before:** one `EmployeeController` handling regular staff, daily workers, contract renewals, exits, attachments, exports and PDF letters. Validation, queries, uploads and mail inline.

**After (Laravel, module-first):**

```
app/Modules/Hr/
├── Http/
│   ├── Controllers/
│   │   ├── EmployeeController.php            # resource CRUD             ~150 lines
│   │   ├── DailyWorkerController.php         # daily worker CRUD         ~120
│   │   ├── EmployeeContractController.php    # renew / end contract      ~100
│   │   ├── EmployeeExitController.php        # exit workflow             ~100
│   │   ├── EmployeeAttachmentController.php  # upload / preview / delete ~100
│   │   └── EmployeeExportController.php      # Excel export / import     ~80
│   ├── Requests/{StoreEmployeeRequest, UpdateEmployeeRequest, RenewContractRequest, ...}.php
│   └── Resources/EmployeeResource.php
├── Services/
│   ├── EmployeeService.php                   # create / update / delete / restore ~250
│   ├── EmployeeContractService.php           # renewal rules              ~150
│   ├── EmployeeDocumentService.php           # attachments, letters from templates
│   └── EmployeeImportService.php             # import with validation report
├── Repositories/EmployeeRepository.php       # filters, search, pagination
├── Events/EmployeeCreated.php
├── Listeners/SendWelcomeNotification.php     # queued
└── Jobs/GenerateEmployeeLetter.php           # queued, idempotent
```

**Result:** one 3,500-line file → ~15 files, none over 300 lines, each with one responsibility, each testable in isolation.

### Example 2 — Validation and query in controller

```php
// Before
public function store(Request $request)
{
    $request->validate(['name' => 'required', 'email' => 'required|email|unique:employees', /* 40 more */]);
    if (Employee::where('national_id', $request->national_id)->exists()) { /* ... */ }
    $employee = new Employee($request->all());
    $employee->save();
    Mail::to($employee->email)->send(new WelcomeMail($employee));
    return redirect('/hr/employees/'.$employee->id);
}

// After
public function store(StoreEmployeeRequest $request): RedirectResponse
{
    $employee = $this->employees->create(CreateEmployeeData::fromRequest($request));
    return redirect()->route('hr.employees.show', $employee);
}
// StoreEmployeeRequest: rules incl. soft-delete-aware unique; EmployeeService: transaction + event;
// listener queues the welcome notification; route by name, not URL string.
```

### Example 3 — Type switch → strategy

```ts
// Before: grows with every new leave type
function calculateLeaveDays(type: string, req: LeaveRequest) {
  if (type === 'annual') { /* 40 lines */ }
  else if (type === 'sick') { /* 30 lines */ }
  else if (type === 'maternity') { /* 35 lines */ }
}

// After
const calculators: Record<LeaveType, LeaveCalculator> = {
  annual: new AnnualLeaveCalculator(),
  sick: new SickLeaveCalculator(),
  maternity: new MaternityLeaveCalculator(),
};
const days = calculators[req.type].calculate(req);
```

### Example 4 — Routes in one file → per-module groups

**Before:** `web.php` with 900 lines, closures, mixed modules, unnamed routes.

**After:** `web.php` (~30 lines) requires `routes/modules/{hr,assets,finance,settings}.php`; each module file has one group with prefix, name prefix and permission middleware; closures replaced by controller methods; `php artisan route:cache` succeeds. See [02](./02-route-organization.md).

### Example 5 — Page with 1,200 lines → composed page

**Before:** `employees/form.vue` with every field, upload logic and API calls.

**After:** `pages/hr/employees/[id]/edit.vue` (30 lines) → `features/hr/components/EmployeeForm.vue` (150) → sections `EmployeeFormPersonal.vue`, `EmployeeFormEmployment.vue`, `EmployeeFormDocuments.vue`; data via `useEmployee()`; validation schema in `features/hr/schemas.ts`. See [03](./03-view-ui-organization.md).

### How to refactor safely

1. Write or confirm characterization tests for the current behaviour (at least the main routes).
2. Refactor in small commits, one extraction per commit, tests green after each.
3. Keep public behaviour identical: same routes, names, responses. Behaviour changes go in a separate batch.
4. Record the plan and progress in `TECHNICAL_DEBT.md`; mark items done as you go.
5. Large refactors (structure changes, many modules) need owner approval first (Section 2).

---

Back to [index](./CODING_STANDARDS.md)
