# Module Breakdown — {Product Name}

> **Type:** TEMPLATE → output: `planning/modules.md`
> Modules, dependencies and build order. For `fullstack`, fill the **Repo** column (`backend` / `frontend` / `both`) on every row. Once built, the living map is `dev-docs/ai/MODULE_MAP.md`.

## 1. Module list

| # | Module | Purpose | Repo | Priority | Depends on |
|---|---|---|---|---|---|
| 1 | `core` (auth, users, roles, settings, audit) | foundation | {apps / both} | P0 | — |
| 2 | `{module}` | {…} | {…} | P0 | core |

Priority: **P0** first release, **P1** important, **P2** nice to have.

## 2. Module detail

### {Module}

| Item | Value |
|---|---|
| Repo | {apps / backend / frontend / both} |
| Route prefix | `/{module}` (web) · `/api/v1/{module}` (API) |
| Middleware | `{auth, permission:{module}.*}` |
| Roles with access | {…} |
| Source material | {`referensi-data/...`, REQ-xxx} |

| Capability | Included |
|---|---|
| List with search, filters, pagination | ✅ |
| Detail / create / edit | ✅ |
| Delete (soft) + restore for admins | ✅ |
| Import (template + example file) / export | {✅ / ❌ reason} |
| Notifications | {…} |
| Audit trail | ✅ |

Backend: models {…}, services {…}. Frontend: pages {…}, components {…}. External: {integrations}.

## 3. Dependency graph

```text
core ◀── {module A} ◀── {module B}
{module A} (frontend) ──▶ {module A} (backend API)
```

## 4. Build order

| Phase | Module | Repo | Why this order |
|---|---|---|---|
| 1 | core | both | everything depends on it |
| 2 | {module} | backend | {…} |
| 2 | {module} | frontend | in parallel once the API contract is frozen |

---

**Approved by owner on:** {YYYY-MM-DD}
