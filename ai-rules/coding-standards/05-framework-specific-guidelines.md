# 05 — Framework-Specific Guidelines

> **Type:** GUIDE (read-only)
> **Read when:** starting work in a stack for the first time in a project, or unsure of the idiomatic way to apply [04](./04-separation-of-concerns.md).

General rule: **follow the framework's conventions first**, then these standards. When they conflict, the framework convention wins for naming and file placement; these standards win for layering, security and data model. Record any project-level deviation in `STANDING_RULES.md`.

## 1. Laravel (PHP)

| Concern | Use |
|---|---|
| CRUD controllers | `Route::resource()` + resource controllers; single-action invokable controllers for workflow actions |
| Validation | Form Requests (`StoreEmployeeRequest`, `UpdateEmployeeRequest`), never `$request->validate()` with long rule arrays in controllers |
| Authorization | Policies + `authorize()` in Form Requests / `can` middleware; a permission package (e.g. spatie/laravel-permission) for dynamic permissions |
| Business logic | Services or single-purpose Actions (`app/Actions/Hr/CreateEmployee.php`) |
| DTOs | Readonly classes or `spatie/laravel-data` |
| Output | API Resources (`EmployeeResource`) for every JSON response |
| IDs | `HasUuids` (UUIDv7 ordered by default in Laravel 12+; `HasVersion7Uuids` on Laravel 11) or `HasUlids` — see [10](./10-database-standards.md) |
| Soft delete | `SoftDeletes` + `deleted_by` via observer |
| Side effects | Events + queued listeners; Jobs implement `ShouldQueue`, are idempotent, use `ShouldBeUnique` where needed |
| Queries | Eager loading (`with`), `Model::preventLazyLoading()` in non-production, scopes / query objects for reuse |
| Config | `config()` only; `env()` only inside `config/*.php` |
| Mass assignment | `$fillable` explicit; never `$guarded = []` |
| Tests | Pest or PHPUnit; feature tests per route, factories with realistic data |

```php
final class EmployeeController extends Controller
{
    public function __construct(private readonly EmployeeService $service) {}

    public function index(EmployeeIndexRequest $request): View
    {
        return view('hr.employees.index', [
            'employees' => $this->service->paginate(EmployeeFilter::fromRequest($request)),
        ]);
    }

    public function destroy(Employee $employee): RedirectResponse
    {
        $this->authorize('delete', $employee);
        $this->service->delete($employee);      // soft delete + audit
        return back()->with('success', __('common.deleted'));
    }
}
```

Livewire / Inertia: component classes and Inertia controllers are still "controllers" — they delegate to services.

## 2. Node.js — Express / Fastify

| Concern | Use |
|---|---|
| Structure | Feature modules: `src/modules/{module}/{module}.routes.ts, .controller.ts, .service.ts, .repository.ts, .schema.ts` |
| Language | TypeScript, `strict: true` |
| Validation | Zod / Joi / TypeBox schemas in a `validate()` middleware |
| Errors | `asyncHandler` or Express 5 native async errors; one error middleware mapping domain errors to HTTP |
| DB | Prisma / Drizzle / TypeORM / Knex in repositories only |
| Config | One typed config module validated at boot (fail fast on missing keys) |
| Security | `helmet`, rate limiter, CORS allow-list from config |

```ts
export const employeeController = {
  store: async (req: Request, res: Response) => {
    const employee = await employeeService.create(req.body as CreateEmployeeInput, req.user);
    res.status(201).json(toEmployeeResource(employee));
  },
};
```

## 3. NestJS

- One Nest module per domain module; controller → service → repository (custom provider or TypeORM/Prisma service).
- `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true })` globally; DTO classes with `class-validator`.
- Guards for auth/permissions, interceptors for response mapping / audit, exception filters for error mapping.
- URI versioning enabled (`/api/v1`).

## 4. Front-end — Nuxt / Next / Vue / React

| Concern | Use |
|---|---|
| Structure | `features/{module}/` for module code, `components/ui/` for shared UI, thin pages (see [03](./03-view-ui-organization.md)) |
| API access | One typed client per module (`features/hr/api.ts`); no `fetch` scattered in components |
| Server data | Nuxt `useFetch`/`useAsyncData`, Next server components / route handlers, TanStack Query on SPA |
| Forms | VeeValidate / React Hook Form + Zod schema |
| State | Pinia / Zustand only for cross-page UI state |
| Auth | HttpOnly cookie sessions preferred over tokens in `localStorage` |
| Env | Only public, non-secret values in client bundles (`NUXT_PUBLIC_*`, `NEXT_PUBLIC_*`) |
| Next.js | Server Actions / route handlers validate input and check auth exactly like controllers |
| Rendering | SSR/SSG for public pages (SEO), SPA/CSR acceptable for admin consoles |

## 5. Go

| Concern | Use |
|---|---|
| Layout | `cmd/{app}/main.go`, `internal/{module}/` (handler, service, repository, model), `internal/platform/` for db, http, config, logging |
| Routing | chi / Gin / Echo / Fiber; `RegisterRoutes` per module ([02](./02-route-organization.md)) |
| Dependencies | Constructor functions (`NewService(repo Repository) *Service`); interfaces defined by the consumer |
| Context | `context.Context` first parameter in every service and repository method; respect cancellation/timeouts |
| Errors | Wrap with `%w`; sentinel / typed domain errors mapped to HTTP in one place; never `panic` for control flow |
| Validation | `go-playground/validator` on request structs, or explicit `Validate()` methods |
| DB | `sqlc` / `pgx` / `sqlx` / GORM in repositories; migrations via goose / golang-migrate / atlas |
| Logging | `log/slog` structured JSON |

```go
func (h *Handler) CreateEmployee(w http.ResponseWriter, r *http.Request) {
    var req CreateEmployeeRequest
    if err := decodeAndValidate(r, &req); err != nil {
        httpx.Error(w, r, err)
        return
    }
    emp, err := h.svc.Create(r.Context(), req.ToInput(), auth.Actor(r.Context()))
    if err != nil {
        httpx.Error(w, r, err)   // maps domain errors, hides internals
        return
    }
    httpx.JSON(w, http.StatusCreated, toEmployeeResponse(emp))
}
```

## 6. Python — Django / FastAPI

| Concern | Django | FastAPI |
|---|---|---|
| Module | One Django app per domain module | One package per module: `router.py`, `schemas.py`, `service.py`, `repository.py`, `models.py` |
| Validation | Forms / DRF serializers | Pydantic v2 models |
| Business logic | `services.py` (functions or classes), not in views or `save()` | `service.py`, injected via `Depends` |
| Queries | Custom managers / querysets (`selectors.py`) | Repository with SQLAlchemy 2.0 sessions |
| Auth | Django auth + permissions / DRF permissions | Dependencies (`Depends(require_permission("hr.employees.view"))`) |
| Migrations | Django migrations | Alembic |
| IDs | `UUIDField(primary_key=True, default=uuid7)` (Python 3.14+ `uuid.uuid7`, or the `uuid6`/`uuid-utils` package) | SQLAlchemy `Uuid` column with the same default |
| Settings | `django-environ` / split settings; secrets from `.env` | `pydantic-settings` |

## 7. Mobile (React Native / Expo, Flutter)

- Same layering on the client: screens (thin) → hooks/view models → API client.
- Never ship secrets in the app bundle; all privileged actions go through the backend API.
- Store tokens in the platform secure store (Keychain / Keystore), not plain storage.

---

Back to [index](./CODING_STANDARDS.md)
