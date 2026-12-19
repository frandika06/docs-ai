# Module: {Module Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/{module}/README.md`
> Short index for one module. Keep it under ~40 lines; details go to the aspect files.

| Item | Value |
|---|---|
| State | {Planned / In progress / Beta / Production / Deprecated} |
| Repo | {apps / backend + frontend} |
| Route prefix | `/{prefix}` · API `/api/v1/{prefix}` |
| Permissions | `{module}.*` — see [permissions.md](./permissions.md) |
| Depends on | {modules, integrations} |
| Requests | {REQ-xxx, …} |

## Purpose

{1–2 sentences: what the module does, who uses it, what problem it solves.}

## Sources

| Source | What it defines |
|---|---|
| `referensi-data/{folder}/{file}` | {e.g. approval flow, form layout} |
| `planning/prd.md` {US-xxx} | {…} |

## Aspects

- [routes.md](./routes.md) · [controllers.md](./controllers.md) · [models.md](./models.md) · [services.md](./services.md)
- [views.md](./views.md) · [database.md](./database.md) · [permissions.md](./permissions.md) · [dependencies.md](./dependencies.md)

Remove links to aspect files that do not exist.
