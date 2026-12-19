# Modules Index — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/README.md` (index) and `dev-docs/modules/{module}/*.md` (from [`_template/`](./_template/))
> One folder per module, split by aspect so an agent reads only what the task needs. The module `README.md` is a short index, never the whole story.
> Update (T2): when a module is added, changes state, or one of its aspects changes in code.

## Split-per-aspect rule

| File | Content | Create when |
|---|---|---|
| `README.md` | state, purpose (1 paragraph), links, sources | always |
| `routes.md` | route groups, endpoints, middleware | module has routes |
| `controllers.md` | controllers/handlers, actions, request classes | module has controllers |
| `models.md` | models, relations, scopes, casts | module has models |
| `services.md` | services/actions, business rules, transactions | module has a service layer |
| `views.md` | pages, components, template mapping | module has UI |
| `database.md` | tables, migrations, seeders | module owns tables |
| `permissions.md` | permissions, role access, sensitive actions | module has its own permissions |
| `dependencies.md` | other modules, integrations, shared infrastructure | module depends on anything |

- Create only the files that apply; a small module may need just `README.md` + `routes.md`.
- One aspect per file. If an aspect grows large, split it (`services-approval.md`, `services-reporting.md`).
- Tables over prose. Paths relative to the repo; name the repo for `fullstack`.

## Index

| Module | Repo | State | Route prefix | Docs |
|---|---|---|---|---|
| `{module}` | {apps / backend + frontend} | {Planned / In progress / Beta / Production / Deprecated} | `/{prefix}` | [`{module}/README.md`](./{module}/README.md) |

Code locations: `dev-docs/ai/MODULE_MAP.md`.
