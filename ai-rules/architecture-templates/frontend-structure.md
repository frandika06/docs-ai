# Frontend Structure — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/architecture/frontend-structure.md`
> How the UI is rendered, organised and built (`apps/` views or `frontend/`). UI rules: `coding-standards/12-ui-ux-standards.md`; template/framework: `dev-docs/ai/PROJECT_CONTEXT.md` Section 4.
> Update (T2): when the rendering model, layout/component structure, frontend dependencies or build pipeline change.

## 1. Rendering model

{Server-rendered / SPA / SSR / hybrid (e.g. Livewire, Inertia). How data reaches the page. Where auth state lives.}

## 2. Layouts and components

| Path | Purpose |
|---|---|
| `{layouts/}` | admin, public, auth, error layouts |
| `{components/}` | shared components (data table, form controls, modals, badges) |
| `{modules/{module}/}` or `{pages/}` | pages per module |

Template mapping: shared components wrap the UI template's markup; new components follow the template's style.

## 3. Pages and navigation

{Organisation per module, menu generation from permissions, breadcrumbs, active-role switcher placement, environment badge on non-production.}

## 4. State and data

{State management, API client location, error and loading handling, form validation display.}

## 5. Dependencies

| Dependency | Version | Use | Source |
|---|---|---|---|
| {UI framework / template} | {…} | {…} | self-hosted |
| {data table} | {…} | {…} | {…} |
| {charts} | {…} | {…} | {…} |

New dependencies and any CDN need owner approval (`CDN_ALLOWED`).

## 6. Assets and build

| Item | Value |
|---|---|
| Build tool | {Vite / …} |
| Sources / output | `{resources/…}` → `{public/build}` |
| Fonts and icons | self-hosted at `{path}` |
| CSP compatibility | {no inline scripts/handlers; nonce usage if `CSP_MODE: strict`} |
| Translations | `{lang/ path}` per `UI_LANGUAGES` |
