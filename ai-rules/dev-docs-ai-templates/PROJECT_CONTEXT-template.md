# PROJECT_CONTEXT — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/PROJECT_CONTEXT.md`
> What the system is, what it runs on, how the source is organised (facts, in tables), and how to think about it (Section 7).
> Update when: first analysis, a technology is added or replaced, a large restructure, a database topology change, a fundamental pattern change, or a shift in product direction.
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

Rules: with a template, use its layouts, components and class names; build new components only where it has none, in its style. Without a template, use the chosen framework; no hand-made CSS framework. Details: `coding-standards/12-ui-ux-standards.md`.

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

## 7. How to think about this codebase

Short narrative paragraphs, as if teaching a new engineer: patterns, philosophy and the "why", not a file list. (Formerly `PROJECT_MENTAL_MODEL.md`.)

{e.g. "A modular monolith: one deployable unit split by business domain. Think in module boundaries, not files. Each module owns its routes, permissions, services and views; modules talk through services, never through each other's tables."}

### 7.1 Architecture pattern

{Dominant pattern; how modules communicate; shared kernel (auth, settings, audit, notifications); any transition in progress.}

### 7.2 Request lifecycle

{From entry to response: middleware order, routing, validation, authorisation (where policies live), business logic, transactions, response shaping, error handling.}

### 7.3 UI pattern

{Rendering model (server-rendered / SPA / hybrid), layouts, component organisation, state handling, how the UI talks to the backend.}

### 7.4 Data and configuration

{Where business values come from (master data and settings in the UI vs `.env`), ID strategy, soft delete and audit conventions, import/export pipelines, legacy data flows.}

### 7.5 Risk hotspots

{Most complex modules, where bugs cluster, largest blast radius, lowest test coverage. Link entries in `TECHNICAL_DEBT.md`.}

### 7.6 Product direction

{What is being built or fixed now, the next milestone, any pivot.}

## 8. Assumptions

- Assumption (from code reading): {…}
