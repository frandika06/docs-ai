# START_HERE — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/START_HERE.md`
> The onboarding page for any agent new to this project. Keep it short (<= 120 lines): facts, reading order, current priorities, safety notes. Details live in the files it points to.
> Update when: project setup or adoption, a new code folder, a change of stack or architecture, or when priorities shift.

## 1. Reading order

Every session (same order as `ai-rules/AGENTS.md` 0.1):

1. `AGENTS.md` (project root)
2. `dev-docs/ai/STANDING_RULES.md`
3. `dev-docs/ai/PROJECT_CONFIG.md`
4. this file, then `dev-docs/ai/CURRENT_STATE.md`
5. `ai-rules/AGENTS.md`
6. only the `ai-rules/` sections the task needs

When the task needs more context, read only what is relevant:

| Need | File |
|---|---|
| What the system is, stack, UI template | `dev-docs/ai/PROJECT_CONTEXT.md` |
| How to think about the code | `dev-docs/ai/PROJECT_CONTEXT.md` Section 7 |
| Where a module lives in code | `dev-docs/ai/MODULE_MAP.md` → `dev-docs/modules/{module}/README.md` |
| Project-specific conventions | `dev-docs/ai/CODING_RULES.md` |
| Active work, HOLD items | `dev-docs/ai/TASKS.md` |
| Known problems and debt | `dev-docs/ai/KNOWN_ISSUES.md`, `dev-docs/ai/TECHNICAL_DEBT.md` |
| Request flow, structure, database | `dev-docs/architecture/` |
| External services | `dev-docs/integrations/README.md` |
| Why something was decided | `dev-docs/decisions/`, `planning/decisions-log.md` |
| Who asked for what | `planning/requests-log.md` |
| Test accounts | `dev-docs/ai/TEST_ACCOUNTS.md` |
| Version and release history | `dev-docs/CHANGELOG.md` |
| Servers and operations | `prod-docs/` (if present and permitted by `SERVER_ACCESS`) |

## 2. Quick facts

| Item | Value |
|---|---|
| `PROJECT_TYPE` | `{monolith / fullstack / server-ops / docs-only}` |
| Code folders (repos) | `{apps/}` or `{backend/, frontend/}`; extras: `{mobile/, sites/{site}/ or none}` |
| Stack | {e.g. Laravel 12 + Livewire 3 + MariaDB 11 + Redis} |
| UI template / framework | {name + version, or framework} |
| Branches | `dev` (work) · `main` (production) · policy: `BRANCH_POLICY` = {strict / flexible} |
| Local URL | `LOCAL_URL` from `PROJECT_CONFIG.md` |
| Staging / production | {URLs or "not yet"} |
| Tests / lint / build | `TEST_CMD` / `LINT_CMD` / `BUILD_CMD` |
| Languages | docs/chat: `LANGUAGE`; UI: `UI_LANGUAGES` |
| Current version | {from `dev-docs/CHANGELOG.md`} |
| Source documents | `referensi-data/` (read-only) — index: `referensi-data/README.md` |

## 3. Current priorities

1. {priority} — {one line}
2. {priority} — {one line}
3. {priority} — {one line}

Full list: `TASKS.md`.

## 4. Safety notes

- {e.g. Module X shares tables with a legacy system — read `dev-docs/integrations/legacy-x.md` before changing schema.}
- {e.g. Production is used for exams on weekdays — see `RELEASE_FREEZE`.}
- {e.g. Never run the demo seeder outside local/staging.}

---

## Appendix — onboarding modes (instructions for the agent creating this file)

Detect the situation in the project root, then follow the matching mode. Remove this appendix from the output once onboarding is done.

| Situation | Mode |
|---|---|
| No `planning/PROJECT_BRIEF.md`, no code | **New — interview** |
| `planning/PROJECT_BRIEF.md` filled, no code | **New — from brief** |
| `old_apps/` or `revamp/` present, or owner says revamp/merger/fork | **Revamp** (`ai-rules/revamp-templates/`) |
| Code exists, no `dev-docs/` | **Adoption** |
| Code exists with unstructured docs (docs/, wiki, scattered .md) | **Docs migration** (`ai-rules/migration/`) |

**New — interview.** Ask 2–3 questions per round following `planning-templates/_PROJECT_BRIEF_TEMPLATE.md` (vision → type and stack → UI template → features → out of scope → roles → business rules → workflows → integrations → success criteria → timeline), each with a recommended answer. Write `planning/PROJECT_BRIEF.md`, then continue as "from brief".

**New — from brief.** Produce `planning/*` and `dev-docs/ai/*` from the brief. Show the owner a short summary; start building after approval. You MAY elaborate technical detail; you MUST NOT add scope.

**Adoption.** Before any code change:
1. Map the code: structure, entry points, routes, middleware, modules, tests.
2. Fill `PROJECT_CONFIG.md` (type, folders, commands, `LOCAL_URL`) and create an empty `STANDING_RULES.md`.
3. Fill `PROJECT_CONTEXT.md` (including Section 7, how to think about the code), `MODULE_MAP.md`, `CODING_RULES.md` (conventions already in the code).
4. Fill `dev-docs/architecture/*` and `dev-docs/modules/{module}/` (index first, aspects as needed).
5. Fill `CURRENT_STATE.md`, `TASKS.md`, `KNOWN_ISSUES.md`, `TECHNICAL_DEBT.md`; check the baseline (UUID, soft delete, audit, throttling, secrets) and record gaps as debt, not silent rewrites.
6. Backfill `commit-logs/` from `git log` for at least the last 30 days.
Mark anything not verified at runtime as **Assumption (from code reading)**.
