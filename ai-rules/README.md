# ai-rules/ — Rulebook for AI Vibe Coding

> **Type:** GUIDE (read-only)
> **Version:** 2.6.0
> Copy this folder into a project root. Agents read it; they never edit it. Everything an agent produces goes to the output folders listed below.

## 1. How agents use this folder

1. Read `AGENTS.md` (the contract) once per session.
2. Use this file to find the right template or rule for the task.
3. Read only the sections relevant to the task.
4. Create output files from templates on first need; update them afterwards (never recreate from scratch).
5. Project-specific overrides go to `dev-docs/ai/STANDING_RULES.md` and `dev-docs/ai/PROJECT_CONFIG.md`, never into `ai-rules/`.

## 2. Scenarios

| # | Scenario | Signal | Outputs | Start with |
|---|---|---|---|---|
| 1 | **New project** | no code yet | root files, `planning/`, `dev-docs/` | `planning-templates/_PROJECT_BRIEF_TEMPLATE.md` |
| 2 | **Revamp 1:1** | rewrite one legacy app | + `revamp/`, `old_apps/` (read-only) | `revamp-templates/README.md` |
| 3 | **Merger N:1** | several apps into one | + `revamp/` | `revamp-templates/merger-plan.md` |
| 4 | **Adoption** | existing app, no docs-ai yet | `dev-docs/` reconciled with code | `dev-docs-ai-templates/START_HERE-template.md` |
| 5 | **Maintenance** | app in production | `reports/maintenance/` | `deployment/maintenance/README.md` |
| 6 | **Docs migration** | existing unstructured docs | `backup/old-docs/`, all outputs | `migration/README.md` |
| 7 | **Server operations** | managing servers, no code | `prod-docs/`, `reports/` | `server-ops/README.md` |
| 8 | **Documents only** | reports, proposals, presentations | `reports/`, `planning/` | `reports-templates/README.md` |
| 9 | **Stack upgrade** | framework, runtime or database version upgrade in place | `planning/features/`, task report | `workflow/09-stack-upgrade.md` |

Every scenario starts by creating the root entry files (Section 3.1) and `dev-docs/ai/PROJECT_CONFIG.md` with the right `PROJECT_TYPE`.

## 3. Template → output map

### 3.1 Project root

| Output | Template |
|---|---|
| `AGENTS.md` | `project-root-templates/AGENTS.md` |
| `CLAUDE.md` (and other vendor pointers) | `project-root-templates/CLAUDE.md` |
| `README.md` | `project-root-templates/README.md` |
| `.gitignore` | `project-root-templates/gitignore.template` (checked by `tools/check.sh guard`) |
| Block appended to each code repo's `.gitignore` | `project-root-templates/code-repo-gitignore.template` |
| `referensi-data/README.md` | `referensi-data-template/README.md` |

### 3.2 `dev-docs/`

| Output | Template |
|---|---|
| `dev-docs/ai/PROJECT_CONFIG.md` | `dev-docs-ai-templates/PROJECT_CONFIG-template.md` |
| `dev-docs/ai/STANDING_RULES.md` | `dev-docs-ai-templates/STANDING_RULES-template.md` |
| `dev-docs/ai/START_HERE.md` | `dev-docs-ai-templates/START_HERE-template.md` |
| `dev-docs/ai/PROJECT_CONTEXT.md` | `dev-docs-ai-templates/PROJECT_CONTEXT-template.md` |
| `dev-docs/ai/MODULE_MAP.md` | `dev-docs-ai-templates/MODULE_MAP-template.md` |
| `dev-docs/ai/CODING_RULES.md` | `dev-docs-ai-templates/CODING_RULES-template.md` |
| `dev-docs/ai/CURRENT_STATE.md` | `dev-docs-ai-templates/CURRENT_STATE-template.md` |
| `dev-docs/ai/TASKS.md` / `TASKS-ARCHIVE.md` | `dev-docs-ai-templates/TASKS-template.md` / `TASKS-ARCHIVE-template.md` |
| `dev-docs/ai/KNOWN_ISSUES.md` / `RESOLVED.md` | `dev-docs-ai-templates/KNOWN_ISSUES-template.md` / `RESOLVED-template.md` |
| `dev-docs/ai/TECHNICAL_DEBT.md` | `dev-docs-ai-templates/TECHNICAL_DEBT-template.md` |
| `dev-docs/ai/TEST_ACCOUNTS.md` | `dev-docs-ai-templates/TEST_ACCOUNTS-template.md` |
| `dev-docs/knowledge/{topic}.md` | `referensi-data-template/README.md` (extraction rules) |
| `dev-docs/ai/FINAL_SYSTEM_HANDOVER.md` | `dev-docs-ai-templates/FINAL_SYSTEM_HANDOVER-template.md` |
| `dev-docs/ai/COMMIT_LOG.md` + `commit-logs/YYYY-MM-DD.md` | `dev-docs-ai-templates/COMMIT_LOG-template.md` |
| `dev-docs/CHANGELOG.md` (incl. current version and next-version proposal) | `dev-docs-ai-templates/CHANGELOG-template.md` |
| `dev-docs/architecture/*.md` (incl. `auth-and-access.md`) | `architecture-templates/*.md` |
| `dev-docs/modules/{module}/*.md` (incl. `permissions.md`) | `modules-template/_template/*.md` |
| `dev-docs/modules/README.md` (module index) | `modules-template/README.md` |
| `dev-docs/modules/{module}/rbac-matrix.md` | `testing/uat.md` Section 4 |
| `dev-docs/integrations/{service}.md` | `integrations/_template.md` |
| `dev-docs/integrations/README.md` (integration index) | `integrations/README.md` |
| `dev-docs/decisions/NNN-{title}.md` | `decisions/001-architecture.md` |
| `dev-docs/postman/*` | `postman/*` (only when external developers consume the API) |
| `dev-docs/messages/*.md` | `collaboration/messages.md` |
| `dev-docs/temp/` | none — disposable scratchpad |

### 3.3 `planning/`

| Output | Template |
|---|---|
| `planning/PROJECT_BRIEF.md` | `planning-templates/_PROJECT_BRIEF_TEMPLATE.md` |
| `planning/prd.md`, `architecture.md`, `database.md`, `modules.md`, `api-contract.md`, `wireframe.md`, `timeline.md` | `planning-templates/*.md` |
| `planning/requests-log.md`, `planning/decisions-log.md` | `planning-templates/requests-log.md`, `decisions-log.md` |
| `planning/meetings/YYYY-MM-DD-{topic}.md` | `planning-templates/meeting-notes.md` |
| `planning/features/YYYY-MM-DD-{slug}.md` | `planning-templates/feature-spec.md` |
| `planning/PRE_DEVELOPMENT_CHECKLIST.md` | `planning-templates/PRE_DEVELOPMENT_CHECKLIST_TEMPLATE.md` |

### 3.4 Other outputs

| Output | Template / rule |
|---|---|
| `revamp/*` (incl. `fork-source.md` when adapting an owner's project) | `revamp-templates/*` |
| `prod-docs/*` | `prod-docs-templates/*` |
| `prod-docs/docs/operations/{topic}.md` + `{apps}/deploy/*` | `operations/_templates/*` |
| `reports/task/YYYY-MM/*` | `reports-templates/task-report-template.md` (rules: `task-report-rules.md`) |
| `reports/monthly/YYYY-MM/*` + `reports/monthly/README.md` | `reports-templates/monthly-report-template.md`, `monthly-conversion-readme-template.md` |
| `reports/daily/YYYY-MM/YYYY-MM-DD.md` | `reports-templates/daily-report-template.md` |
| `reports/audit/*` | `reports-templates/audit-report-template.md` |
| `reports/audit/YYYY-MM-DD-load-test.md` | `testing/uat.md` Section 7 |
| `reports/maintenance/{YYYY}/*` | `deployment/maintenance/_template-annual-scope.md`, `_template-scope-report.md` |
| `prod-docs/docs/operations/ssh-access.md` | `deployment/ssh-access.md` |
| `prod-docs/docs/operations/edge-and-dns.md` | `deployment/edge-and-dns.md` (Section 7) |
| `prod-docs/docs/production-readiness.md` | `deployment/production-readiness.md` |
| server-ops workspace (`prod-docs/inventory.md`, `prod-docs/servers/{server}/`, `prod-docs/shared/`) | `server-ops/README.md` |
| `reports/{YYYY-MM-DD}-{purpose}/package/` | `reports-templates/external-package.md` |
| `reports/delivery-log.md`, `reports/user-changelog.md` | `reports-templates/README.md`, `deliverables.md` |
| `reports/procurement/*` | `reports-templates/procurement/*` (optional) |
| `dev-docs/testing.md` | `testing/README.md` |
| `dev-docs/troubleshooting/` | `troubleshooting/README.md`, `resolved.md` |
| `dev-docs/integrations/consumers/{app}.md` | `collaboration/integration-guide-template.md` |
| `{apps}/README.md` | `project-root-templates/REPO_README-template.md` |
| `dev-docs/ai/DOCS_MIGRATION_REPORT.md` | `migration/_OLD_DOCS_AUDIT_TEMPLATE.md` |

## 4. Rules index

| Area | Entry file |
|---|---|
| Working contract | `AGENTS.md` |
| Branches, commits, release, staging, modes, doc tiers, planning gate, workspace guard | `workflow/README.md` |
| Clean code, project structure, routes, database, features, UI/UX, performance, API, logging | `coding-standards/CODING_STANDARDS.md` |
| Security baseline (OWASP, ISO/IEC 27001, LLM Top 10, privacy law) | `security/README.md` |
| Testing, UAT, QA gate | `testing/README.md` |
| Workspace checker | `tools/README.md` |
| Deployment and server access | `deployment/README.md` |
| Operations documentation | `operations/README.md` |
| Server operations workspace | `server-ops/README.md` |
| Multi-agent and cross-project work | `collaboration/README.md` |
| Reports and deliverables | `reports-templates/README.md` |
| Troubleshooting log | `troubleshooting/README.md` |

## 5. Golden rules

1. `ai-rules/` is read-only for agents.
2. Output folders live in the project root, never inside a code folder.
3. Only code folders are git repositories. The root is never a repo or monorepo; `ai-rules/` and its outputs sit at the same level as the code folders. Two `.gitignore` safety nets (root + each code repo) keep documentation out of git.
4. When in doubt, re-read the relevant template here — it is always intact.
5. Run `bash ai-rules/tools/check.sh` at session start, before commits, before pushes and before saying "done".
6. Update this folder only as a whole, with `bash ai-rules/tools/update.sh`, when the owner asks.
