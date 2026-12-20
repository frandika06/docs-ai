# 02 — Route Organization

> **Type:** RULE (read-only)
> **Read when:** adding or changing routes / endpoints, creating a module, exposing an API.

## 1. Rules

1. **One module = one route file (or folder).** Routes are grouped by business module, never by HTTP method or by "everything in `web.php`".
2. The main route file (`web.php`, `routes/index.ts`, `router.go`) only **registers module route files**. It contains no endpoint definitions except the home page, health check and auth entry points.
3. Every module group declares, in this order: **prefix**, **name prefix**, **middleware** (auth, permission, throttle). Middleware is applied at group level, not repeated per route.
4. **No closures / inline handlers** in route files. Every route points to a controller / handler method. (Closures break route caching and hide logic.)
5. **Every route has a name** (`{module}.{resource}.{action}`) where the framework supports names. Code and views reference routes by name, never by hard-coded URL.
6. **Resourceful naming.** Plural nouns, kebab-case URLs, standard actions. Non-CRUD actions are sub-resources or explicit verbs on a single resource (`POST /leave-requests/{id}/approve`), never `GET /approveLeave?id=`.
7. **APIs are versioned:** `/api/v1/...`. A breaking change creates `/api/v2/...`; the old version stays until its consumers are migrated (record the deprecation in `dev-docs/integrations/`).
8. **Route parameters are UUIDs** (see [10-database-standards.md](./10-database-standards.md)); use route model binding / typed parsing so invalid IDs return 404, not 500.
9. **State-changing actions never use GET.** Use POST/PUT/PATCH/DELETE with CSRF protection for session-authenticated routes.
10. **Throttling** is declared on the group for login, public forms, search, exports and the whole API (values from `PROJECT_CONFIG.md`: `RATE_LIMIT_API`, `RATE_LIMIT_PUBLIC`).
11. **Authorization on every route group** (permission middleware / policy). A route without an explicit access decision is a defect.
12. Size: a module route file SHOULD stay <= 100 lines and MUST NOT exceed 200. Beyond that, split per sub-module.

## 2. URL and name conventions

| Action | Method | URL | Name |
|---|---|---|---|
| List | GET | `/hr/employees` | `hr.employees.index` |
| Create form (web) | GET | `/hr/employees/create` | `hr.employees.create` |
| Store | POST | `/hr/employees` | `hr.employees.store` |
| Detail | GET | `/hr/employees/{employee}` | `hr.employees.show` |
| Edit form (web) | GET | `/hr/employees/{employee}/edit` | `hr.employees.edit` |
| Update | PUT/PATCH | `/hr/employees/{employee}` | `hr.employees.update` |
| Soft delete | DELETE | `/hr/employees/{employee}` | `hr.employees.destroy` |
| Restore | POST | `/hr/employees/{employee}/restore` | `hr.employees.restore` |
| Import / export | POST / GET | `/hr/employees/import`, `/hr/employees/export` | `hr.employees.import`, `.export` |
| Workflow action | POST | `/hr/leave-requests/{leaveRequest}/approve` | `hr.leave-requests.approve` |
| Nested | GET | `/hr/employees/{employee}/documents` | `hr.employees.documents.index` |

API equivalents drop `create`/`edit` and live under `/api/v1/{module}/...` with names `api.v1.{module}.{resource}.{action}`.

## 3. Laravel (monolith)

```
routes/
├── web.php                 # registers module files only
├── api.php                 # registers API v1 module files only
├── auth.php
├── modules/
│   ├── hr.php              # group: prefix hr, name hr., middleware
│   ├── assets.php
│   └── settings.php
└── api/v1/
    ├── hr.php
    └── assets.php
```

For a modular monolith (`app/Modules/{Module}`, see [09-project-structure.md](./09-project-structure.md)) each module MAY own `Routes/web.php` and `Routes/api.php`, loaded by its service provider. Pick one approach per project and record it in `STANDING_RULES.md`.

```php
// routes/web.php
Route::middleware(['auth', 'verified'])->group(function () {
    require __DIR__.'/modules/hr.php';
    require __DIR__.'/modules/assets.php';
});

// routes/modules/hr.php
use App\Http\Controllers\Hr\EmployeeController;
use App\Http\Controllers\Hr\LeaveRequestController;

Route::prefix('hr')->name('hr.')->middleware('can:module.hr')->group(function () {
    Route::resource('employees', EmployeeController::class);
    Route::post('employees/{employee}/restore', [EmployeeController::class, 'restore'])
        ->withTrashed()->name('employees.restore');

    Route::resource('leave-requests', LeaveRequestController::class)->except(['edit', 'update']);
    Route::post('leave-requests/{leaveRequest}/approve', [LeaveRequestController::class, 'approve'])
        ->name('leave-requests.approve');
});

// routes/api.php
Route::prefix('v1')->name('api.v1.')->middleware(['auth:sanctum', 'throttle:api'])->group(function () {
    require __DIR__.'/api/v1/hr.php';
});
```

Run `php artisan route:list --path=hr` to verify names and middleware after changes; `php artisan route:cache` MUST succeed (fails on closures).

## 4. Node (Express / Fastify / NestJS)

```
src/
├── routes/index.ts          # mounts module routers only
└── modules/hr/
    ├── hr.routes.ts         # router for the module
    ├── employee.controller.ts
    └── ...
```

```ts
// src/routes/index.ts
const v1 = Router();
v1.use('/hr', authenticate, hrRouter);
v1.use('/assets', authenticate, assetsRouter);
app.use('/api/v1', apiLimiter, v1);

// src/modules/hr/hr.routes.ts
export const hrRouter = Router();
hrRouter.get('/employees', authorize('hr.employees.view'), employeeController.index);
hrRouter.post('/employees', authorize('hr.employees.create'), validate(createEmployeeSchema), employeeController.store);
hrRouter.get('/employees/:id', authorize('hr.employees.view'), employeeController.show);
hrRouter.put('/employees/:id', authorize('hr.employees.update'), validate(updateEmployeeSchema), employeeController.update);
hrRouter.delete('/employees/:id', authorize('hr.employees.delete'), employeeController.destroy);
```

NestJS: one module per domain, `@Controller({ path: 'hr/employees', version: '1' })`, guards at controller level, `app.enableVersioning()`.

## 5. Go (chi / Gin / Fiber / Echo)

```
internal/
├── http/router.go           # mounts module route registrars only
└── hr/
    ├── routes.go            # func RegisterRoutes(r chi.Router, h *Handler)
    └── handler.go
```

```go
// internal/http/router.go
r.Route("/api/v1", func(r chi.Router) {
    r.Use(mw.RateLimit(cfg.RateLimitAPI), mw.Authenticate)
    r.Route("/hr", func(r chi.Router) { hr.RegisterRoutes(r, hrHandler) })
})

// internal/hr/routes.go
func RegisterRoutes(r chi.Router, h *Handler) {
    r.With(mw.Can("hr.employees.view")).Get("/employees", h.ListEmployees)
    r.With(mw.Can("hr.employees.create")).Post("/employees", h.CreateEmployee)
    r.With(mw.Can("hr.employees.view")).Get("/employees/{id}", h.GetEmployee)
}
```

## 6. Python (Django / FastAPI)

| Framework | Pattern |
|---|---|
| Django | One `urls.py` per app with `app_name = "hr"`; project `urls.py` uses `path("hr/", include("hr.urls"))`; API via DRF routers under `api/v1/`. |
| FastAPI | One `APIRouter(prefix="/hr", tags=["hr"], dependencies=[Depends(require_auth)])` per module; mounted in `main.py` under `/api/v1`. |

## 7. Frontend routes (Nuxt / Next / Vue Router / React Router)

- File-based routing mirrors modules: `pages/hr/employees/index.vue`, `app/(admin)/hr/employees/page.tsx`.
- Route guards / middleware check auth and permission per module, but the backend remains the authority.
- Hidden menu ≠ protection: every page also enforces access server-side.

---

Back to [index](./CODING_STANDARDS.md)
