# Data Migration Plan — {Source} → {Target}

> **Type:** TEMPLATE → output: `revamp/data-migration.md`
> Schema mapping, transformation rules, scripts and verification for moving legacy data. Sources are dumps in `backup/db/` (never in a repo) restored into a local or staging database; scripts live in the new repo (e.g. `{apps}/database/legacy/` or a one-off command) and read connection details from `.env` only.
> Personal data copied to local or staging MUST be masked unless the owner approves raw data for a stated purpose and period. Production runs happen only during the approved cutover.

## 1. Connections

| Label | Engine | `.env` keys | Role |
|---|---|---|---|
| Legacy | {…} | `LEGACY_DB_*` | source, read-only user |
| Target | {…} | `DB_*` | destination |

## 2. Order

Reference/master tables first, then transactional tables, then files.

| # | Legacy table | Target table | Rows | Strategy |
|---|---|---|---|---|
| 1 | `{roles}` | `roles` | {…} | map to seeded roles |
| 2 | `{users}` | `users` | {…} | transform + id mapping |
| 3 | `{transactions}` | `{…}` | {…} | transform |

## 3. ID mapping (integer → UUID)

Legacy integer keys are not reused as primary keys. For each migrated table:

| Item | Rule |
|---|---|
| New PK | generated per `ID_STRATEGY` (uuidv7 / ulid) at migration time |
| Mapping table | `legacy_id_map (source_system, legacy_table, legacy_id, new_id, migrated_at)` — kept until decommission + {retention} |
| Foreign keys | resolved through the mapping table, never by arithmetic |
| Legacy reference | optional `legacy_id` column for support lookups; not exposed in URLs |
| Re-runs | idempotent: existing mapping rows are reused, not duplicated |

## 4. Field mapping

### `{legacy_table}` → `{target_table}`

| Legacy column | Legacy type | Target column | Target type | Rule |
|---|---|---|---|---|
| `id` | int | `id` | uuid | new UUID; record in `legacy_id_map` |
| `status` | tinyint 0/1/2 | `status` | enum | `0→inactive, 1→active, 2→suspended` |
| `created_at` | datetime (local time) | `created_at` | timestamp UTC | convert from {legacy timezone} |
| `password` | MD5 | — | — | **not migrated**: force reset or SSO |
| `{deleted flag}` | tinyint | `deleted_at` | timestamp | `1 → migration timestamp` |

## 5. Masking (non-production copies)

| Field | Method |
|---|---|
| names | synthetic names (deterministic per row) |
| national ID, phone, address | replace with format-valid fake values |
| email | `user{n}@example.test` |
| free-text notes | truncate or replace |
| files | placeholder documents |

## 6. Verification

| # | Check | Expected |
|---|---|---|
| 1 | row counts per table (legacy vs target, minus documented exclusions) | equal |
| 2 | no NULL in required fields | 0 |
| 3 | enum values within allowed set | only allowed values |
| 4 | no orphan foreign keys | 0 |
| 5 | sums of money/quantity columns | equal |
| 6 | sample of {n} records compared field by field | match |
| 7 | every legacy id present in `legacy_id_map` | 100 % |

Record results in `reports/task/YYYY-MM/YYYY-MM-DD-data-migration-{run}.md`.

## 7. Rollback

- Before each run against a shared database: backup the target (`backup/db/…`).
- Scripts are re-runnable: clear only rows created by the run (by `migrated_at` / batch id), never by truncating tables that hold new data.
- Production rollback follows `migration-strategy.md` Section 4 and needs owner approval.
