# Permissions — {Module Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/{module}/permissions.md`
> Module slice of the project-wide matrix in `dev-docs/architecture/auth-and-access.md`. Update when a permission or role access changes.

| Permission | Purpose | Roles | Object rule |
|---|---|---|---|
| `{module}.view` | list and detail | {…} | {all / own unit / own records} |
| `{module}.create` | | | |
| `{module}.update` | | | {only while status = draft} |
| `{module}.delete` | soft delete | | |
| `{module}.restore` | restore soft-deleted | | |
| `{module}.export` | export | | PII masked unless `{permission}` |

## Sensitive actions

| Action | Extra protection | Audited |
|---|---|---|
| {approve / bulk update / export} | {confirmation, reason, re-auth} | ✅ |

Policy class: `{path}`. Tests: `{tests path}`.
