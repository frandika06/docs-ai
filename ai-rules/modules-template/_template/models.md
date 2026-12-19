# Models — {Module Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/{module}/models.md`
> Update when a model, relation, scope, cast or accessor changes.

## Registry

| Model | Table | Connection | Path | Traits |
|---|---|---|---|---|
| `{Model}` | `{table}` | default | `{app/Modules/{Module}/Models/…}` | UUID, soft delete, auditable |

## Relations

| Model | Relation | Type | Related | Foreign key |
|---|---|---|---|---|
| `{Model}` | `{relation}()` | {belongsTo / hasMany / belongsToMany} | `{Related}` | `{fk}` |

## Attributes

| Attribute | Cast | Writable | PII | Notes |
|---|---|---|---|---|
| `{field}` | {date / enum / encrypted} | ✅ / ❌ | ✅ / ❌ | {masked in UI/exports if PII} |

Writable attributes are whitelisted (no mass assignment of `id`, ownership, status or audit fields).

## Scopes, accessors, events

| Name | Type | Purpose |
|---|---|---|
| `{scopeActive}` | scope | {…} |
| `{displayName}` | accessor | {…} |
| `{creating}` | model event / observer | {…} |
