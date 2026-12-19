# 04 — Separation of Concerns (Layered Architecture)

> **Type:** RULE (read-only)
> **Read when:** writing any backend code, designing a module, or deciding where a piece of logic belongs.

## 1. Request flow

```
HTTP request
   │
   ▼
Route ── middleware: auth, permission, throttle
   │
   ▼
Controller / Handler ─── thin: map request → DTO, call one service method, map result → response
   │
   ├── Request / Validator ─── input shape + rules (runs before the controller body)
   │
   ▼
Service / Action / Use case ─── business rules, transactions, orchestration, authorization of the business action
   │
   ├── Repository / Query object ─── persistence and queries
   │        │
   │        ▼
   │      Model / Entity ─── data shape, relations, casts, simple accessors
   │
   ├── Events → Listeners ─── side effects that must not block or fail the main action
   └── Jobs (queue) ─── slow or retryable work: mail, notifications, exports, document generation, sync
   │
   ▼
Resource / Transformer / Presenter ─── output shape (hides internal fields)
```

## 2. Responsibilities

| Layer | MUST | MUST NOT |
|---|---|---|
| **Route** | Group, prefix, name, middleware | Contain logic or closures |
| **Controller / handler** | Receive the validated request, build a DTO, call **one** service method, return a response / redirect / view | Query the DB, contain business rules, call external APIs, send mail, write files, loop over records |
| **Request / validator** | Validate type, format, length, existence (`exists`), uniqueness (soft-delete aware), authorize the request when the framework supports it | Change data, call services |
| **DTO** | Carry typed, validated input between layers (immutable where possible) | Contain behaviour beyond simple factories (`fromRequest`) |
| **Service / action** | Apply business rules, wrap multi-step writes in a **transaction**, dispatch events/jobs, check business-level permissions (e.g. "only the approver may approve") | Read `$_REQUEST` / `req` / HTTP headers, return HTTP responses, render views |
| **Repository / query object** | Encapsulate queries, eager loading, pagination, filtering, scopes | Contain business decisions, call external services |
| **Model / entity** | Define table, relations, casts, fillable/guarded, simple accessors, soft delete + UUID traits | Contain workflows, send mail, call other services |
| **Event / listener** | React to facts that already happened (`EmployeeCreated`) | Be required for the main action to be correct |
| **Job** | Do one retryable unit of work; idempotent; small payload (IDs, not models) | Assume it runs once or immediately |
| **Resource / transformer** | Decide which fields leave the system; mask PII per `PII_FIELDS` | Run queries per item (N+1) |
| **Integration client** | Wrap one external system (timeouts, retries, error mapping, logging without secrets) | Leak vendor types into services |

### Repository: when is it required?

- **Required** when a query is reused, complex (joins, reports, filters), or when the module is large.
- **Optional** for trivial single-model CRUD in frameworks with a rich ORM (Laravel Eloquent, Django ORM): the service MAY use the model directly, but query logic still MUST NOT live in controllers. Use model scopes or a query object once the same query appears twice.
- Pick one convention per project and record it in `STANDING_RULES.md`. Do not mix styles inside one module.

## 3. Cross-cutting rules

1. **Dependency injection.** Classes receive collaborators via the constructor. No `new Service()` inside methods, no service locators in business code.
2. **Transactions belong to services.** A use case that writes to more than one table runs in one transaction. Events/jobs that must see committed data are dispatched **after commit**.
3. **Authorization happens twice:** route middleware (can the user reach this module/action?) and policy / service check (can the user act on *this* record? — ownership, unit scope). This prevents IDOR (OWASP API1).
4. **Errors:** services throw domain exceptions (`LeaveQuotaExceeded`); a single exception handler maps them to HTTP responses. Never return raw exception messages or stack traces to users.
5. **Logging:** structured, with `request_id`, never secrets or full PII.
6. **Configuration:** read config through the framework config layer, never `env()` / `process.env` deep in business code. Business values (quotas, rates, labels) come from settings / master data, not from `.env` (see [14-feature-standards.md](./14-feature-standards.md)).
7. **Audit:** create / update / delete / restore / sensitive actions write to the audit trail (see [13-database-standards.md](./13-database-standards.md)), via a model observer, listener or service — consistently per project.
8. **Module boundaries:** a module calls another module through its public service (or an event), never by reaching into its repositories or tables directly. Shared concepts live in the shared kernel ([12-project-structure.md](./12-project-structure.md)).

## 4. Minimal example (Laravel)

```php
final class EmployeeController extends Controller
{
    public function __construct(private readonly EmployeeService $employees) {}

    public function store(StoreEmployeeRequest $request): RedirectResponse
    {
        $employee = $this->employees->create(CreateEmployeeData::fromRequest($request));

        return redirect()->route('hr.employees.show', $employee)
            ->with('success', __('hr.employees.created'));
    }
}

final class EmployeeService
{
    public function __construct(private readonly EmployeeRepository $repository) {}

    public function create(CreateEmployeeData $data): Employee
    {
        return DB::transaction(function () use ($data) {
            $employee = $this->repository->create($data->toArray());
            EmployeeCreated::dispatch($employee->id);   // event implements ShouldDispatchAfterCommit
            return $employee;
        });
    }
}
```

Per-framework equivalents: [05-framework-specific-guidelines.md](./05-framework-specific-guidelines.md).

---

Back to [index](./CODING_STANDARDS.md)
