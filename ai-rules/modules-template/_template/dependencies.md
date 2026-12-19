# Dependencies — {Module Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/{module}/dependencies.md`
> Update when this module starts or stops depending on another module, integration or shared component.

## Uses

| Depends on | What is used | Notes |
|---|---|---|
| `{module}` | {service / model / event} | {through service, not direct table access} |

## Used by

| Module | What it uses |
|---|---|
| `{module}` | {…} |

## External services

| Service | Integration doc | Fallback when unavailable |
|---|---|---|
| {…} | `dev-docs/integrations/{service}.md` | {…} |

## Shared infrastructure

| Component | Path |
|---|---|
| {notifications, audit, settings} | {…} |
