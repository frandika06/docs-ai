# MODULE_MAP — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/MODULE_MAP.md`
> Map from business module to code location. One table for all repos; the **Repo** column says where each part lives (`apps` for monolith; `backend` / `frontend` / `mobile` / `sites/{site}` otherwise). Paths are relative to the repo.
> Update (T2) when: a module is added, moved, renamed, or its state changes; shared infrastructure changes.

## 1. Modules

| Module | Repo | State | Routes | Controllers / handlers | Models | Services | Views / pages | Docs |
|---|---|---|---|---|---|---|---|---|
| `{module}` | apps | {Planned / In progress / Beta / Production / Deprecated} | `routes/{module}.php` | `app/Modules/{Module}/Http/Controllers/` | `app/Modules/{Module}/Models/` | `app/Modules/{Module}/Services/` | `resources/views/modules/{module}/` | `dev-docs/modules/{module}/` |
| `{module}` | backend | | `{…}` | `{…}` | `{…}` | `{…}` | — | |
| `{module}` | frontend | | `{pages/…}` | — | — | `{api client, store}` | `{components/…}` | |

State: **Planned** no code · **In progress** being built · **Beta** feature-complete, not production-ready · **Production** live and stable · **Deprecated** scheduled for removal.

## 2. Shared infrastructure

| Area | Repo | Path | Notes |
|---|---|---|---|
| Auth, guards, SSO | {…} | {…} | |
| Roles and permissions | {…} | {…} | |
| Audit trail | {…} | {…} | |
| Settings / master data | {…} | {…} | |
| Notifications | {…} | {…} | |
| Base classes, helpers | {…} | {…} | |
| Layouts and UI components | {…} | {…} | |
