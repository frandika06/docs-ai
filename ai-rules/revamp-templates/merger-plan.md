# Merger Plan — {Sources} → {Target System}

> **Type:** TEMPLATE → output: `revamp/merger-plan.md`
> Several separate applications consolidated into one target; the sources are retired afterwards. Revamp is 1:1; merger is N:1. Large sources get their own `revamp/old-system-{name}.md`.

## 1. Inventory

| ID | Application | Code | DB dump | Users | Role in merger |
|---|---|---|---|---|---|
| A | {target} | `{apps}/` or `old_apps/{a}/` | `backup/db/{a}-…` | {…} | **target** |
| B | {source} | `old_apps/{b}/` | `backup/db/{b}-…` | {…} | retired after merge |
| C | {source} | `old_apps/{c}/` | `backup/db/{c}-…` | {…} | retired after merge |

## 2. Per-application summary

| App | Stack | Modules | DB size | Modules to carry over (priority) |
|---|---|---|---|---|
| A | {…} | {…} | {…} | all |
| B | {…} | {…} | {…} | {b1 (high), b2 (low)} |

## 3. Overlap and conflicts

| Feature / data | In apps | Resolution |
|---|---|---|
| User accounts | A, B, C | single identity in A; match by {email / employee number}; mapping table |
| {reporting} | A, B | {keep A's engine, port B's reports} |

| Naming conflict | Where | Resolution |
|---|---|---|
| route `/reports` | A, B | B becomes module `{b-reports}` |
| model `Transaction` | A, B | B's becomes `{Domain}Transaction` |

## 4. Target structure

```
{Target}
├── core (auth, users, roles, audit, settings)   <- from A, standardised
├── {module a1}                                  <- A
├── {module b1}                                  <- from B
└── {module c1}                                  <- from C
```

## 5. Phases

| Phase | Work | Apps |
|---|---|---|
| 0 | audit all apps | all |
| 1 | standardise auth, roles, audit in target | A |
| 2 | merge high-priority modules from B | B → A |
| 3 | merge high-priority modules from C | C → A |
| 4 | remaining modules | all → A |
| 5 | final data migration, redirects, decommission | all |

## 6. Data merge

Per source, see `revamp/data-migration.md`. Every merged row records its origin (`source_system`, `legacy_id`) so it can be traced.

| Source table | Rows | Target table | Notes |
|---|---|---|---|
| B.`users` | {…} | `users` | dedupe by {key} |

## 7. Decommission

| App | Read-only from | Redirect | Archive (code + final dump) | Shutdown |
|---|---|---|---|---|
| B | {date} | `{b-host}` → `{target-host}/{module}` | `backup/…` | {date} |

A merged app that users know by name becomes a versioned module with a public landing page at the redirect target (`modules-template/README.md`, "Versioned modules" and "Modules that replaced a standalone application").

## 8. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Duplicate users across apps | High | Critical | pre-merge dedupe report reviewed by owner |
| Circular dependencies between ported modules | Med | High | dependency analysis per module first |
| Long downtime | Low | High | per-app rollback plan |
