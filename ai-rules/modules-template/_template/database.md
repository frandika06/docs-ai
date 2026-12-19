# Database — {Module Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/{module}/database.md`
> Tables owned by this module. Conventions: `coding-standards/13-database-standards.md` (UUID keys, soft delete, audit columns). Update when a migration, seeder or factory changes.

## Tables

### `{table}`

| Column | Type | Null | Index | Notes |
|---|---|---|---|---|
| `id` | uuid | no | PK | `ID_STRATEGY` |
| `{field}` | {type} | {yes/no} | {…} | {PII?} |
| `created_at`, `updated_at` | timestamp | | | |
| `created_by`, `updated_by`, `deleted_by` | uuid | yes | | audit columns |
| `deleted_at` | timestamp | yes | | soft delete |

## Migrations

| Migration | Table | Change | Reversible |
|---|---|---|---|
| `{YYYY_MM_DD_HHMMSS_create_{table}_table}` | `{table}` | create | ✅ |

## Seeders and factories

| Class | Environments | Content |
|---|---|---|
| `{Module}ReferenceSeeder` | all | reference data |
| `{Module}DemoSeeder` | local, staging | synthetic data only |
| `{Model}Factory` | tests | {…} |
