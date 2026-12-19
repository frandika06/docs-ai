# revamp-templates/ — Revamp, Merger and Fork Projects

> **Type:** GUIDE (read-only)
> **Read when:** rebuilding an existing system, merging several systems into one, or starting from one of the owner's other projects.

Output folder: `revamp/` in the project root. New projects from scratch do not need it — use `planning/` only.

## 1. Scenarios

| Scenario | Description | Templates |
|---|---|---|
| **Revamp 1:1** | one legacy system rebuilt as one new system (same or different stack; monolith may become fullstack) | `old-system.md` → `gap-analysis.md` → `migration-strategy.md` (+ `data-migration.md`) |
| **Merger N:1** | several systems consolidated into one target; sources are retired | `merger-plan.md` (+ `old-system.md` per source if large, `data-migration.md`) |
| **Fork / adapt** | start from another project of the owner and adapt it | `fork-source.md` (+ `gap-analysis.md` if the domain differs) |

## 2. Template → output

| Template | Output |
|---|---|
| [old-system.md](./old-system.md) | `revamp/old-system.md` (or `revamp/old-system-{name}.md` per source) |
| [gap-analysis.md](./gap-analysis.md) | `revamp/gap-analysis.md` |
| [migration-strategy.md](./migration-strategy.md) | `revamp/migration-strategy.md` |
| [merger-plan.md](./merger-plan.md) | `revamp/merger-plan.md` |
| [data-migration.md](./data-migration.md) | `revamp/data-migration.md` |
| [fork-source.md](./fork-source.md) | `revamp/fork-source.md` |

## 3. Inputs and where they live

| Input | Location | Rule |
|---|---|---|
| Legacy source code | `old_apps/{name}/` | read-only; never commit it into the new repo |
| Legacy database dumps | `backup/db/{name}-{YYYY-MM-DD}.sql.gz` | never inside a code repo; may contain personal data |
| Legacy uploaded files | `backup/files/{name}/` | same |
| Stakeholder material | `referensi-data/` | read-only |

## 4. Rules

1. Read `revamp/old-system.md` (or `fork-source.md`) before writing new code; read `migration-strategy.md` before any cutover work.
2. `old_apps/` and legacy servers are read-only. Running anything against a legacy production system (exports, queries) needs owner approval for that operation.
3. New code goes only into the new code folder(s) (`apps/` or `backend/` + `frontend/`).
4. Legacy data copied to local or staging is masked unless the owner approves raw data for a stated purpose (`security/part-k-data-protection-privacy.md`).
5. The new system meets the full baseline (UUID keys, soft delete, audit trail, throttling, security) even if the legacy system did not. Do not port legacy weaknesses (MD5 passwords, sequential IDs in URLs, public uploads).
6. Results feed `planning/` (PRD, architecture, database, modules); `revamp/` explains the transition.
