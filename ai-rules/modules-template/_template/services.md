# Services — {Module Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/{module}/services.md`
> Business logic lives here. Update when a service, business rule or transaction boundary changes.

## Registry

| Service / action | Path | Responsibility |
|---|---|---|
| `{Service}` | `{app/Modules/{Module}/Services/…}` | {…} |

## Methods

| Method | Purpose | Side effects |
|---|---|---|
| `{create()}` | {…} | {audit entry, event, queued notification} |

## Business rules

| Rule | Enforced in | Source |
|---|---|---|
| IF {condition} THEN {result} | `{method}` | {`referensi-data/…`, DEC-xxx} |

## Transactions

| Method | Scope | Rolls back on |
|---|---|---|
| `{method()}` | {whole method / part} | {exception types} |

## Settings used

| Setting / master data | Where configured | Default |
|---|---|---|
| `{setting}` | {admin settings page} | {…} |
