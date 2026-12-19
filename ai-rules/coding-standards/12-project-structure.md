# 12 — Project Structure (Module-First)

> **Type:** RULE (read-only)
> **Read when:** creating a new project or module, adding files to a repo whose layout you have not checked yet, or planning a restructure.

## 1. Principles

1. **Module-first (feature-first).** Code is grouped by business module (`hr`, `assets`, `finance`, `settings`), then by layer inside the module. A developer working on one module should find almost everything in one folder.
2. **Framework-idiomatic.** Use the framework's conventional layout as the base; add module grouping on top of it. Do not invent a new architecture per project.
3. **One structure per project.** Choose the layout once, record it in `dev-docs/architecture/` and `STANDING_RULES.md`, and follow it in every module. A new module MUST copy the shape of the reference module.
4. **Shared kernel is small.** Only truly cross-module code lives outside modules (auth, users, roles/permissions, master data, settings, audit, notifications, base UI). Everything else belongs to a module.
5. **Tests mirror the source tree** (`tests/Feature/Hr/...`, `internal/hr/*_test.go`, `features/hr/__tests__/`).
6. **Changing the existing structure of a project requires owner approval** (`AGENTS.md` Section 2.2). For an existing project that is not module-first, follow its current layout for new code and record the target layout in `TECHNICAL_DEBT.md`.

## 2. Naming conventions

| Item | Convention | Example |
|---|---|---|
| Module name | singular or plural noun, consistent across the project; kebab-case in URLs/folders, PascalCase in namespaces | `leave-requests` / `LeaveRequests` |
| Folders | Framework convention (PascalCase in Laravel `app/`, kebab-case in JS, lowercase in Go/Python) | `app/Modules/Hr`, `features/leave-requests`, `internal/hr` |
| Classes / types / components | PascalCase, suffix by role | `EmployeeController`, `EmployeeService`, `EmployeeForm.vue` |
| Files (JS/TS non-component) | kebab-case or framework convention, one style per repo | `employee.service.ts`, `use-employees.ts` |
| Go / Python files | `snake_case` | `employee_service.go`, `employee_service.py` |
| DB tables / columns | `snake_case`, tables plural | `leave_requests.approved_by` ([13](./13-database-standards.md)) |
| Routes | `{module}.{resource}.{action}` | `hr.employees.index` ([02](./02-route-organization.md)) |
| Permissions | `{module}.{resource}.{action}` | `hr.employees.update` |
| Translation keys | `{module}.{resource}.{key}` | `hr.employees.title` |
| Env keys | `UPPER_SNAKE`, prefixed by integration | `MAIL_HOST`, `SSO_CLIENT_ID` |
| Branches / commits | `workflow/01-git-branching.md`, `workflow/02-commits.md` | `feat(hr): add leave approval` |

## 3. Example trees

### 3.1 Laravel modular monolith (`apps/`)

```
apps/
├── app/
│   ├── Modules/
│   │   ├── Hr/
│   │   │   ├── Http/{Controllers,Requests,Resources,Middleware}/
│   │   │   ├── Models/
│   │   │   ├── Services/            # or Actions/
│   │   │   ├── Repositories/        # or Queries/
│   │   │   ├── Data/                # DTOs
│   │   │   ├── Enums/
│   │   │   ├── Events/  Listeners/  Jobs/  Policies/
│   │   │   ├── Exports/  Imports/   # Excel templates and import logic
│   │   │   ├── Routes/{web.php,api.php}   # if routes are module-owned
│   │   │   └── HrServiceProvider.php
│   │   └── Assets/ ...
│   ├── Shared/                      # shared kernel
│   │   ├── Auth/  Audit/  Settings/  MasterData/  Notifications/  Support/
│   └── Providers/
├── database/
│   ├── migrations/                  # prefix file names by module where useful
│   ├── factories/
│   └── seeders/{Production,Demo}/   # see 13 §7
├── resources/views/{layouts,components/ui,hr,assets}/
├── lang/{en,id}/{hr.php,assets.php}
├── routes/{web.php,api.php,modules/,api/v1/}
├── tests/{Feature,Unit}/{Hr,Assets,Shared}/
├── deploy/                          # see §5
├── .env.example
└── README.md
```

A lighter, equally acceptable Laravel variant keeps the framework folders and adds a module sub-folder in each (`app/Http/Controllers/Hr/`, `app/Services/Hr/`, `app/Models/Hr/`). Choose one; do not mix.

### 3.2 Nuxt / Next front-end (`frontend/` or `apps/`)

```
frontend/
├── app/ (Nuxt 4) or src/ (Next)
│   ├── pages/ | app/                # routing only, thin pages
│   ├── layouts/
│   ├── components/ui/               # design-system / template components
│   ├── features/
│   │   ├── hr/{components,composables|hooks,api.ts,schemas.ts,types.ts}
│   │   └── assets/ ...
│   ├── composables/ | lib/          # cross-feature utilities (auth, http client, formatting)
│   ├── stores/                      # small global state
│   ├── i18n/{en,id}/
│   └── assets/                      # styles, fonts, images (self-hosted)
├── public/                          # favicon, logo, robots.txt
├── tests/ (or co-located *.spec.ts mirroring features/)
├── deploy/
└── README.md
```

### 3.3 Node API (`backend/`)

```
backend/
├── src/
│   ├── modules/hr/{hr.routes.ts, employee.controller.ts, employee.service.ts,
│   │              employee.repository.ts, employee.schema.ts, employee.types.ts}
│   ├── shared/{auth,audit,settings,master-data,notifications,errors,http}/
│   ├── config/                      # typed, validated config
│   ├── db/{schema|prisma, migrations, seeds/{production,demo}}
│   └── main.ts
├── test/ mirroring src/modules
└── deploy/
```

NestJS: same idea with `src/modules/hr/hr.module.ts`.

### 3.4 Go service

```
backend/
├── cmd/api/main.go                  # wiring only
├── internal/
│   ├── hr/{handler.go, routes.go, service.go, repository.go, model.go, *_test.go}
│   ├── assets/ ...
│   ├── platform/{config,db,http,log,auth,audit}/   # shared kernel / infrastructure
├── migrations/
├── seeds/{production,demo}/
├── deploy/
└── go.mod
```

### 3.5 Python (Django / FastAPI)

```
backend/
├── config/ (Django settings, urls)    | app/main.py (FastAPI)
├── apps/ | app/modules/
│   ├── hr/{models.py, services.py, selectors.py, views.py|router.py, serializers.py|schemas.py, urls.py, tests/}
│   └── assets/ ...
├── shared/{auth,audit,settings,master_data,notifications}/
├── migrations / alembic/
├── deploy/
└── pyproject.toml
```

## 4. Shared kernel vs module code

| Belongs in the shared kernel | Belongs in a module |
|---|---|
| Users, authentication, SSO, roles, permissions, active-role switcher | Module entities and workflows |
| Master data used by several modules (people/staff, organisational units, positions, locations) | Module-only reference lists |
| Settings store and admin UI framework | Module settings (registered into the shared settings store) |
| Audit trail, notifications, file storage, document templates, import/export engine | Module import/export definitions, document templates content |
| Base UI components, layouts, design tokens | Module components |

A module MUST NOT duplicate a shared concept (e.g. its own staff table). It references the shared one ([13](./13-database-standards.md) §9).

## 5. What lives where

| Location | Contains |
|---|---|
| Code repo (`{apps}`) | Source, tests, migrations, seeders (no real personal data), `.env.example`, lint/format config, repo `README.md` |
| `{apps}/deploy/` | Deploy material that must ship with the code: Docker/compose files, nginx/supervisor/systemd/cron snippets, deploy scripts, a short `deploy/README.md` for DevOps. No secrets. |
| `{apps}/storage/` or equivalent | Runtime files, git-ignored |
| Project root output folders | All documentation (`planning/`, `dev-docs/`, `prod-docs/`, `reports/`) |

**Never in a code repo:** project documentation (architecture, module docs, operations guides, reports, UAT notes), database dumps and backups, files from `referensi-data/` or `old_apps/`, real personal data (seed files with real people), `.env` files, keys and certificates, screenshots and test artefacts, large binaries that are not application assets.

---

Back to [index](./CODING_STANDARDS.md)
