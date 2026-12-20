# Part G — Roles, Permissions, Super Admin and Impersonation

> **Type:** RULE (read-only)
> **Read when:** adding roles or permissions, building admin features, handling users with several roles, adding impersonation.

Changing core auth/roles/permissions requires owner approval (`AGENTS.md` 2.2).

## 1. RBAC rules

1. **Deny by default.** Every route, action, API endpoint, query and UI element requires an explicit permission. Public routes are listed explicitly.
2. Check **permissions**, not role names: `can('invoice.approve', $invoice)`, never `if role == 'admin'`. Roles are bundles of permissions.
3. Enforce on the server for every request (controller/policy/middleware). Hiding a button is UX, not security.
4. **Object level**: verify the user may access *this* record (ownership, unit/department scope, tenant). Filter in the query, not after loading (OWASP API1, IDOR).
5. **Property level**: users may read/write only permitted fields (OWASP API3); use explicit resources/DTOs.
6. **Function level**: admin functions live under separate, permission-guarded route groups (OWASP API5).
7. Permission names follow `{module}.{resource}.{action}` (e.g. `hr.employees.view`, `hr.employees.export`); a module with a single resource MAY use `{module}.{action}` (e.g. `leave.export`), consistently within that module. New modules define their permissions in a seeder and in the matrix (Section 5).
8. Permission caches are invalidated on any role/permission change.
9. Users with no permission for a module see a locked/"no access" state, never partial data.

## 2. Super Admin

- **Super Admin** has all permissions (implemented as a single bypass check, e.g. `Gate::before`), but still passes through audit logging and cannot bypass Part H confirmations.
- The platform Super Admin identity MUST be **separate from any staff/employee identity**: a dedicated account, not a flag on a person's daily account. Staff who also administer the platform use two accounts.
- Super Admin count is minimal; MFA required in production; every assignment/removal is audited and SHOULD notify other Super Admins.
- The break-glass account for SSO-only production (Part F) is a Super Admin account under the same rules.

## 3. Multi-role users and role switcher

- A user MAY hold several roles. When roles imply different workspaces (e.g. staff vs. approver vs. unit admin), provide a **role switcher**: the user selects the active role; menus, dashboards and permissions reflect only the active role.
- Switching regenerates the session (Part C) and is audited.
- The default active role is the least privileged one, or the last used.
- The role switcher is shown only after login (never on the login page — Part C).

## 4. Impersonation ("login as")

| Rule | Detail |
|---|---|
| Who | Super Admin only (or a dedicated `user.impersonate` permission granted by the owner) |
| Whom | Never another Super Admin |
| Visibility | A persistent, unmistakable banner: "You are viewing as {user} — Stop impersonating" |
| Audit | Start, stop and every write action during impersonation are logged with both identities (`actor` = impersonator, `on_behalf_of` = target) |
| Limits | Time-limited (e.g. 30 min); sensitive actions (password/MFA change, payments, exports of PII) blocked while impersonating |
| Session | New session on start; original session restored on stop |

## 5. Project matrix (document in `dev-docs/architecture/`)

| Guard | Provider / model | Purpose |
|---|---|---|
| `{web}` | `{users}` | `{staff portal}` |

| Role | Key permissions | Data scope |
|---|---|---|
| Super Admin | `*` | all |
| `{role}` | `{module.action, ...}` | `{own / unit / tenant}` |

| Policy / gate | Model | Location |
|---|---|---|
| `{InvoicePolicy}` | `{Invoice}` | `{app/Modules/Invoice/Policies}` |

Update the matrix whenever a role, permission or policy changes (doc tier T2).

## 6. Framework examples

| Stack | Approach |
|---|---|
| Laravel | Policies + Gates; `spatie/laravel-permission`; `Gate::before` for Super Admin; impersonation via a maintained package or a custom guarded controller |
| Node / Nest | CASL or guard decorators with permission metadata |
| Go | Casbin or middleware with a permission map |
| Django / FastAPI | Django permissions + `django-guardian` for object level; FastAPI dependencies checking permissions |

---
Back to [Security Baseline](./README.md)
