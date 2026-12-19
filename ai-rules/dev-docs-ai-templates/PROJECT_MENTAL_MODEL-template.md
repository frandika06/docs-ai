# PROJECT_MENTAL_MODEL — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/PROJECT_MENTAL_MODEL.md`
> How to think about this codebase: patterns, philosophy and the "why", not a file list. Write short narrative paragraphs, as if teaching a new engineer.
> Update when: first analysis, a fundamental pattern changes, or the product direction shifts.

## How to think about this codebase

{e.g. "A modular monolith: one deployable unit split by business domain. Think in module boundaries, not files. Each module owns its routes, permissions, services and views; modules talk through services, never through each other's tables."}

## 1. Architecture pattern

{Dominant pattern; how modules communicate; shared kernel (auth, settings, audit, notifications); service layer or controller-centric.}

## 2. Request lifecycle

{From entry to response: middleware order, routing, validation, authorisation (where policies live), business logic, transactions, response shaping, error handling.}

## 3. UI pattern

{Rendering model (server-rendered / SPA / hybrid), layouts, component organisation, state handling, how the UI talks to the backend, where the UI template is applied.}

## 4. Data and configuration

{Where business values come from (master data and settings in the UI vs `.env`), ID strategy, soft delete and audit conventions, import/export pipelines, legacy data flows.}

## 5. Risk hotspots

{Most complex modules, where bugs cluster, areas with the largest blast radius, lowest test coverage. Link entries in `TECHNICAL_DEBT.md`.}

## 6. Product direction

{What is being built or fixed now, the next milestone, any pivot.}
