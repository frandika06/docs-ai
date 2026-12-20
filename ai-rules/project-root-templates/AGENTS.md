# AGENTS.md — {Project Name}

> **Type:** TEMPLATE → output: `{project-root}/AGENTS.md`
> Copy to the project root and fill the placeholders. Keep it short: this is the entry door, not the rulebook.

You are an AI agent working in **{Project Name}** ({one-line description}).
This root folder is **not** a git repository and never becomes a monorepo. Do not run `git init` here.
`ai-rules/` and its outputs sit at the same level as the code folders, never inside them. Run the placement guard (`ai-rules/AGENTS.md`, Section 3.1) at the start of every session.

## Read first (in this order)

1. `dev-docs/ai/STANDING_RULES.md` — the owner's permanent rules for this project
2. `dev-docs/ai/PROJECT_CONFIG.md` — project type, flags, security parameters, commands
3. `dev-docs/ai/START_HERE.md` → `dev-docs/ai/CURRENT_STATE.md`
4. `ai-rules/AGENTS.md` — the working contract (read-only)

## Folders

| Folder | Purpose | Git |
|---|---|---|
| `{apps/ or backend/ + frontend/}` | Application code | Yes — the only repos |
| `ai-rules/` | Rulebook (read-only) | No |
| `planning/` | Product & technical planning | No |
| `dev-docs/` | Development documentation, agent state, messages | No |
| `prod-docs/` | Server and operations docs; `credentials/` holds secrets | No |
| `reports/` | Task, monthly, audit and external reports | No |
| `referensi-data/` | Owner's source documents (read-only) | No |
| `.artifacts/` | Screenshots and generated files | No |

## Non-negotiables (summary)

- Root `.gitignore` and each code repo's `.gitignore` keep `ai-rules/` and all documentation out of git. Check `git diff --staged --name-only` before every commit.
- Commit is not push. Push / merge / release / deploy only when the owner says so.
- `main` = production, `dev` = development. Never commit to `main` directly.
- No AI attribution in commits, PRs, tags or release notes.
- Secrets only in `{apps}/.env` and `prod-docs/credentials/`. Never print secret values.
- Security baseline, UUID primary keys, soft delete, audit trail and throttling are always on.
