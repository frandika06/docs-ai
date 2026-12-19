# DOCS_MIGRATION_REPORT — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/DOCS_MIGRATION_REPORT.md`
> Audit, mapping and status of a documentation migration (`migration/README.md`). Lives outside every repo. No secret values; mention credentials found only by location and key name.

## 1. Metadata

| Item | Value |
|---|---|
| Started / finished | {YYYY-MM-DD} / {YYYY-MM-DD} |
| Scope | {all docs / specific folders} |
| Sources | {paths, wiki exports, …} |
| Backup | `backup/old-docs/{YYYY-MM-DD}/` — {n} files, {size} |

## 2. Inventory

| # | Source path | Type | Size | Main content | Quality | Mapped to |
|---|---|---|---|---|---|---|
| 1 | `{docs/README.md}` | md | {kB} | {…} | {good / partial / outdated} | {targets or "orphan"} |

| Metric | Value |
|---|---|
| Files found | {n} |
| Fully migrated | {n} |
| Partially migrated | {n} |
| Not relevant / skipped (with reason) | {n} |
| Questions for owner | {n} |

## 3. Mapping

| Target | Sources | Extracted | Missing |
|---|---|---|---|
| `dev-docs/ai/PROJECT_CONTEXT.md` | {…} | {…} | {…} |
| `planning/prd.md` | {…} | {…} | {…} |
| `prod-docs/docs/operations/deployment.md` | {…} | {…} | {…} |

## 4. Status per target

| Folder | File | Status |
|---|---|---|
| `dev-docs/ai/` | START_HERE, PROJECT_CONFIG, STANDING_RULES, PROJECT_CONTEXT | {done / partial / n/a} |
| `dev-docs/ai/` | PROJECT_MENTAL_MODEL, MODULE_MAP, CODING_RULES, CURRENT_STATE, TASKS, KNOWN_ISSUES, TECHNICAL_DEBT, VERSION, TEST_ACCOUNTS | {…} |
| `dev-docs/architecture/` | api-flow, backend-structure, frontend-structure, database, auth-and-access | {…} |
| `dev-docs/modules/` | {module}/ | {…} |
| `dev-docs/integrations/` | {service}.md | {…} |
| `dev-docs/decisions/` | {NNN}-{slug}.md | {…} |
| `planning/` | {files} | {…} |
| `prod-docs/` | {files} | {…} |

## 5. Findings

| # | Finding | Action |
|---|---|---|
| 1 | {credentials in `{path}` (key names: …)} | moved reference to `prod-docs/credentials/`; rotation recommended |
| 2 | {docs inside code repo `{apps}/docs/`} | migrated; removal from repo awaits owner approval |
| 3 | {docs contradict code about …} | code taken as truth; noted in `CURRENT_STATE.md` |

## 6. Orphan content

| # | Source | Summary | Suggestion |
|---|---|---|---|
| 1 | `{file}` | {…} | {keep in backup only / new file / ask owner} |

## 7. Questions for the owner

1. {question} — recommended answer: {…}
2. {…}

## 8. Next steps

1. Owner reviews this report and the new files.
2. Agent fills gaps after answers.
3. Owner decides whether old docs are removed (backup stays).
