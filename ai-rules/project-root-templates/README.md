# {Project Name} — Workspace

> **Type:** TEMPLATE → output: `{project-root}/README.md`
> Human-facing overview of the workspace. The code repo's own README lives in `{apps}/README.md` (template: `ai-rules/project-root-templates/REPO_README-template.md`).

{Two or three sentences: what the system is, who uses it, current status.}

## Layout

| Folder | Contents |
|---|---|
| `{apps/ or backend/ + frontend/}` | Application code (git repositories) |
| `planning/` | PRD, architecture, database, modules, timeline |
| `dev-docs/` | Living development documentation |
| `prod-docs/` | Server, deployment and operations documentation |
| `reports/` | Task, monthly, audit and external reports |
| `referensi-data/` | Source documents from stakeholders |

## Repositories

| Folder | Remote | Default branches |
|---|---|---|
| `{apps}` | `{git remote url}` | `dev` (development), `main` (production) |

## Environments

| Environment | URL | Notes |
|---|---|---|
| Local | `{local url}` | |
| Staging | `{staging url}` | `noindex`, demo data |
| Production | `{production url}` | |

## Getting started

See `{apps}/README.md` for setup commands and `dev-docs/ai/START_HERE.md` for project context.
