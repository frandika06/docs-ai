# 10 — Refactoring Examples

> **Type:** GUIDE (read-only)
> **Read when:** planning a refactor of an oversized or tangled file, or explaining a refactor plan to the owner.

## Example 1 — God controller (3,500 lines, 40+ methods)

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

## Example 2 — Validation and query in controller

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

## Example 3 — Type switch → strategy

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

## Example 4 — Routes in one file → per-module groups

**Before:** `web.php` with 900 lines, closures, mixed modules, unnamed routes.

**After:** `web.php` (~30 lines) requires `routes/modules/{hr,assets,finance,settings}.php`; each module file has one group with prefix, name prefix and permission middleware; closures replaced by controller methods; `php artisan route:cache` succeeds. See [02](./02-route-organization.md).

## Example 5 — Page with 1,200 lines → composed page

**Before:** `employees/form.vue` with every field, upload logic and API calls.

**After:** `pages/hr/employees/[id]/edit.vue` (30 lines) → `features/hr/components/EmployeeForm.vue` (150) → sections `EmployeeFormPersonal.vue`, `EmployeeFormEmployment.vue`, `EmployeeFormDocuments.vue`; data via `useEmployee()`; validation schema in `features/hr/schemas.ts`. See [03](./03-view-ui-organization.md).

## How to refactor safely

1. Write or confirm characterization tests for the current behaviour (at least the main routes).
2. Refactor in small commits, one extraction per commit, tests green after each.
3. Keep public behaviour identical: same routes, names, responses. Behaviour changes go in a separate batch.
4. Record the plan and progress in `TECHNICAL_DEBT.md`; mark items done as you go.
5. Large refactors (structure changes, many modules) need owner approval first ([11](./11-enforcement.md)).

---

Back to [index](./CODING_STANDARDS.md)
