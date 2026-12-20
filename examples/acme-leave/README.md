# Example — Acme Leave (fictional)

Acme Corp (fictional) needs a small internal application for staff leave requests: employees submit requests, supervisors approve them, HR exports monthly recaps. Laravel monolith in `apps/`, MariaDB, Indonesian UI, English documentation.

Only a few output files are shown. In a real project the root would also contain `ai-rules/`, `apps/`, the root entry files and the rest of `dev-docs/`.

| File | Template | Shows |
|---|---|---|
| [dev-docs/ai/PROJECT_CONFIG.md](./dev-docs/ai/PROJECT_CONFIG.md) | `dev-docs-ai-templates/PROJECT_CONFIG-template.md` | Filled settings, tuned values with reasons |
| [planning/features/2026-03-02-leave-recap-export.md](./planning/features/2026-03-02-leave-recap-export.md) | `planning-templates/feature-spec.md` | **M** change: short spec, owner's request is the approval, built right away |
| [planning/features/2026-03-04-multi-level-approval.md](./planning/features/2026-03-04-multi-level-approval.md) | `planning-templates/feature-spec.md` | **L** change: inventory, options, phases; waits for approval |
| [reports/task/2026-03/2026-03-03-leave-recap-export.md](./reports/task/2026-03/2026-03-03-leave-recap-export.md) | `reports-templates/task-report-template.md` | Task report with the QA table |
| [closing-report.md](./closing-report.md) | `AGENTS.md` Section 8 | What the agent writes in chat at the end of the batch |

## The conversation behind these files

1. Owner: *"HR needs a monthly leave recap they can download as Excel."* → class **M**. The agent writes the short spec and builds it in the same batch (no "shall I proceed?").
2. Agent's closing report lists next steps, including "multi-level approval (L)". Owner: *"Plan number 2 in detail first."* → class **L**: the agent writes the plan with options and phases and stops for approval.
