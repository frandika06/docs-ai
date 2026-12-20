# 12 — UI/UX Standards

> **Type:** RULE (read-only)
> **Read when:** building or changing any screen, layout, component, email template or public page; before declaring UI work done.

Goal: an **enterprise-grade admin console** that looks designed by one careful team — consistent, calm, fast, readable — not a generic AI-generated page.

## 1. Template and design system first

1. **If the owner provides an HTML template or design system** (in `referensi-data/` or named in `planning/`), you MUST:
   - use its HTML structure, CSS, components and class names;
   - NOT rebuild components the template already has;
   - NOT override its styling except where strictly necessary (and then in one project stylesheet);
   - extend it only for components it lacks, in the same visual language.
2. **If no template is provided,** use an established framework (e.g. Tailwind CSS with a component library, Bootstrap, Vuetify, Material UI, shadcn/ui) and its conventions. Do NOT write a custom CSS framework from scratch.
3. The chosen template / framework is recorded in `dev-docs/ai/PROJECT_CONTEXT.md` and `STANDING_RULES.md`. A **reference module** (the best-finished module) is named there; new screens copy its patterns.
4. All assets self-hosted (`CDN_ALLOWED: false` by default), including fonts and icon sets.

## 2. Anti "AI slop"

You MUST NOT ship:

- generic purple/blue gradients, glassmorphism, oversized hero sections or decorative blobs in an admin console;
- emoji used as icons or decoration in the UI (use the template's icon set);
- placeholder or lorem text, "TODO", "Coming soon", sample numbers, or technical notes visible to users;
- invented content (fake testimonials, made-up statistics, fictional contact details) on public pages;
- inconsistent spacing, font sizes, border radii, button styles or colours between pages;
- several competing primary buttons on one screen;
- English/technical strings in a UI whose `UI_LANGUAGES` is another language.

Use a consistent spacing scale, type scale and colour tokens from the template; one primary action per view; clear visual hierarchy.

## 3. Enterprise admin console patterns

| Element | Standard |
|---|---|
| Layout | Sidebar navigation grouped by module (collapsible), top bar with search, notifications, active role switcher, user menu |
| Page header | Title, breadcrumb, short description when useful, primary action on the right |
| Dashboard | Role-specific KPIs and shortcuts; no decorative charts without meaning |
| Detail pages | Summary card + tabs (data, documents, history/audit) |
| Feedback | Toasts for success, inline messages for errors, confirm dialogs for destructive actions naming the record |
| Long operations | Progress indicator or queued-job notice; never a frozen page |

## 4. Data tables

- Server-side pagination, sorting and search; page-size selector; total count.
- **Column filters** with dropdowns (status, unit, period) and **active-filter badges** with individual remove and "clear all".
- Sticky header on long tables; horizontal scroll or responsive card layout on small screens.
- **Empty state** (what this is, why it is empty, action to add/import) distinct from **no results for filters**.
- **Loading skeleton** rather than blank space or a full-page spinner.
- Row actions in a consistent position (kebab menu or icon buttons with tooltips); **bulk actions** with selection count.
- Status shown as coloured badges with text (not colour alone).
- Numbers right-aligned, dates in the user's locale format, money with currency formatting.

## 5. Forms

- Every field has a visible **label** (placeholder is not a label); required fields marked consistently.
- **Inline validation** on blur/submit with clear messages next to the field; server errors mapped back to fields; focus moves to the first error.
- **Help tooltips** or helper text for domain jargon and format rules.
- Logical grouping in sections/cards; long forms split into steps or tabs; consistent field widths.
- Dropdowns with search for long lists; date pickers in the user locale; file inputs show accepted types and max size (`UPLOAD_MAX_MB`).
- Submit button shows loading state and prevents double submission; unsaved-changes warning on navigation for long forms.

## 6. Responsive and verified

1. Mobile-first: layouts work from 360 px width up.
2. Every UI change is checked in a real browser at **mobile (~375 px), 1024 px and desktop (~1440 px)** before it is called done (see `testing/uat.md` Section 5); screenshots go to `.artifacts/`.
3. **Zero console errors and warnings** (including CSP violations) on every changed page.
4. Exported documents (PDF/Excel) are opened and checked, not just generated.

## 7. Accessibility

- WCAG 2.2 AA contrast (4.5:1 text, 3:1 large text and UI elements); consider older users: base font >= 14 px (16 px on public pages), generous click targets.
- Full keyboard operation, visible focus ring, logical tab order, `Esc` closes dialogs, focus trapped in modals.
- Semantic HTML, labelled form controls, `alt` text, ARIA only where native semantics are insufficient.
- Information never conveyed by colour alone.

## 8. Branding

- Institution identity — logo, colour palette, favicon, application name, email header/footer, document letterhead — comes from `referensi-data/` (or settings) and is applied consistently: login, layout, emails, PDFs, error pages.
- Do not change an established look the owner has approved; new screens adopt it.

## 9. Copy (UI text)

- Written in the user's language per `UI_LANGUAGES` (bilingual via translation files when several), formal and consistent in tone.
- Non-technical: no stack traces, SQL, HTTP codes, internal IDs or field names in messages. "This employee number is already registered" — not "Integrity constraint violation".
- One term per concept across the whole app (keep a glossary in the module docs).
- Buttons are verbs ("Save", "Approve leave"); confirmations state consequences.

## 10. Public pages and errors

- **Login page is neutral:** no list of roles, no hints about which accounts exist, generic error for wrong credentials ("Username or password is incorrect"), lockout message without revealing account existence.
- Friendly, branded **error pages** (403, 404, 419, 429, 500, 503 maintenance) and **blocked / access-denied** pages with a way back and a contact hint — no technical detail.
- **`noindex, nofollow`** (meta + `X-Robots-Tag`) on every non-production environment and on admin areas; `SEARCH_INDEXING` controls production.
- Public forms protected by throttling and, where abuse is likely, a CAPTCHA; search forms that expose data use POST or rate limits.
- Non-production environments show a visible environment badge (e.g. "STAGING").

## 11. Consistency and scope of fixes

1. A UI fix applies **project-wide**: when you fix a pattern (table, filter, form spacing, label), find and fix every occurrence, preferably by fixing the shared component.
2. New pages reuse existing components and match the reference module; differences need a reason.
3. **Dark mode only if the owner requests it.** Do not add theme toggles, animations or other extras that were not asked for.

## 12. Performance budget

Defaults (tunable in `PROJECT_CONFIG.md`: `PERF_LCP_MS`, `PERF_INP_MS`, `PERF_CLS`, `PERF_JS_KB`), measured on a mid-range mobile profile for public pages and the main admin screens:

| Metric | Budget | How to check |
|---|---|---|
| Largest Contentful Paint (LCP) | ≤ 2500 ms | Lighthouse / PageSpeed / browser performance panel |
| Interaction to Next Paint (INP) | ≤ 200 ms | field data or browser performance panel |
| Cumulative Layout Shift (CLS) | ≤ 0.1 | Lighthouse |
| JavaScript per page (compressed) | ≤ 300 KB initial | build report / network panel |
| Server response for pages and APIs (p95, typical data) | ≤ 500 ms | logs `duration_ms` (`14-logging-and-errors.md`) |

Rules:
1. Images: modern formats (WebP/AVIF), explicit width/height, responsive sizes, lazy loading below the fold; no multi-megabyte uploads shown at full size (generate thumbnails).
2. Fonts and icons self-hosted, subset, `font-display: swap`; no icon library loaded in full for a few icons.
3. Code-split per route/module; load heavy components (charts, editors, maps) on demand.
4. Lists are paginated server-side (`13-api-standards.md` §5); no loading thousands of rows into the browser.
5. Cache what is expensive and safe to cache (settings, master data, reports) with clear invalidation; never cache per-user data in shared caches.
6. Check the budget for new or heavily changed pages before calling them done; a page over budget is fixed or recorded in `TECHNICAL_DEBT.md` with the measured value.

## 13. Done checklist (UI)

- [ ] Uses the template / design system; no new ad-hoc components where one exists
- [ ] No AI-slop items (§2); copy in `UI_LANGUAGES`, non-technical
- [ ] Tables and forms meet §4–§5
- [ ] Verified at mobile, 1024 px and desktop; zero console errors; screenshots in `.artifacts/`
- [ ] Keyboard and contrast checked
- [ ] Branding consistent; error pages and login neutral
- [ ] Same fix applied everywhere the pattern occurs
- [ ] Performance budget (§12) checked for new or heavily changed pages

---

Back to [index](./CODING_STANDARDS.md)
