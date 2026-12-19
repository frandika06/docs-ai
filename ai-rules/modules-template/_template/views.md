# Views — {Module Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/{module}/views.md`
> Pages and components, and which UI template parts they use. Update when a page or component changes.

## Pages

| Page | File | Template / shared components | Roles |
|---|---|---|---|
| List | `{…/index}` | data table, filter dropdowns, status badges | {…} |
| Form | `{…/form}` | form controls, file upload | {…} |
| Detail | `{…/show}` | detail card, file preview modal, activity log | {…} |

## Template mapping

| UI need | Template component | Customised? |
|---|---|---|
| {status badge} | `{template path}` | {no / yes: what and why} |

## States covered

| Page | Loading | Empty | Error | No permission |
|---|---|---|---|---|
| List | ✅ | ✅ | ✅ | ✅ |

## Scripts

| File | Purpose | CSP notes |
|---|---|---|
| `{resources/js/modules/{module}.js}` | {…} | no inline handlers |
