# PROJECT_CONTEXT — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/PROJECT_CONTEXT.md`
> What the system is, what it runs on, and how the source is organised. Facts, in tables.
> Update when: first analysis, a technology is added or replaced, a large restructure, or a database topology change.
> Anything not verified at runtime is written as **Assumption (from code reading)**.

## 1. System overview

{1–3 paragraphs: what the application does, who uses it, the business goal, the organisational context.}

## 2. Project type

| Item | Value |
|---|---|
| `PROJECT_TYPE` | `{monolith / fullstack / server-ops / docs-only}` |
| Code folders (repos) | `{apps/}` or `{backend/, frontend/}` |
| Extra code folders | `{mobile/, sites/{site}/ or none}` |
| Remote(s) | {host/org/repo — no tokens} |

## 3. Runtime stack

| Layer | Technology | Version |
|---|---|---|
| Backend | {…} | {…} |
| Frontend | {…} | {…} |
| Database | {…} | {…} |
| Cache / queue | {…} | {…} |
| Search | {…} | {…} |
| File storage | {…} | |
| Web server / runtime | {…} | {…} |
| Local environment | {Valet / Herd / Docker} at `LOCAL_URL` | |

## 4. UI template and framework

| Item | Value |
|---|---|
| Template provided | {yes / no} |
| Template name / version / license | {…} |
| Template source | `referensi-data/ui-template/{name}/` |
| UI framework | {…} |
| Icon set, fonts | {…} (self-hosted) |
| Design tokens | {where defined in code} |

Rules: with a template, use its layouts, components and class names; build new components only where it has none, in its style. Without a template, use the chosen framework; no hand-made CSS framework. Details: `coding-standards/15-ui-ux-standards.md`.

| UI need | Template component | Path in template |
|---|---|---|
| {Login page} | {…} | {…} |
| {Data table} | {…} | {…} |

## 5. Database topology

| Connection | Engine | Domain | Notes |
|---|---|---|---|
| `default` | {…} | {all business data} | |
| {other} | {…} | {…} | {read-only legacy / reporting} |

## 6. Source structure

| Path | Purpose |
|---|---|
| `{apps}/app/Modules/` | {domain modules} |
| `{apps}/routes/` | {route files per module} |
| `{apps}/deploy/` | {server configs and deploy scripts} |

## 7. Architecture direction

{Current style, any transition in progress, how components communicate.}

## 8. Assumptions

- Assumption (from code reading): {…}
