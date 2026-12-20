# Wireframe and UI Plan — {Product Name}

> **Type:** TEMPLATE → output: `planning/wireframe.md`
> Layouts, navigation and page behaviour before UI work. Follows `coding-standards/12-ui-ux-standards.md` and the UI template/framework declared in `planning/PROJECT_BRIEF.md` Section 4.

## 1. Visual identity

| Item | Value | Source |
|---|---|---|
| UI template / framework | {…} | `referensi-data/ui-template/{name}/` |
| Fonts | {…} | self-hosted unless `CDN_ALLOWED: true` |
| Primary / secondary colours | {hex} | `referensi-data/branding/` |
| Logo, favicon, email header | {…} | |
| UI languages | `UI_LANGUAGES`: {…} | |

## 2. Navigation

```text
Dashboard
├── {Module A}
│   ├── List
│   └── Detail / Form
├── {Module B}
└── Settings
    ├── Users and roles
    └── System settings
```

Menu items the user has no permission for are hidden. Users with several roles get an active-role switcher.

## 3. Layouts

```text
Admin console                          Public site
┌─────────────────────────────┐        ┌─────────────────────────────┐
│ Logo        Role ▾  User ▾  │        │ Logo     Menu        Login  │
├──────┬──────────────────────┤        ├─────────────────────────────┤
│ Side │ Breadcrumb           │        │ Content                     │
│ menu │ Page title + actions │        │                             │
│      │ Content              │        ├─────────────────────────────┤
└──────┴──────────────────────┘        │ Footer                      │
                                       └─────────────────────────────┘
```

Non-production environments show an environment badge (e.g. "STAGING").

## 4. Pages

### {Page name}

| Item | Value |
|---|---|
| URL | `/{module}` · `/{module}/{uuid}` |
| Roles | {…} |
| Components | {data table with filters and status badges, form, modal preview} |
| Primary actions | {create, export, import} |

Interactions: {e.g. row click → detail; delete → confirmation dialog → soft delete → toast}.

Required states: loading (skeleton), empty (message + call to action), error (plain-language message), success (toast), no permission (friendly page).

## 5. Shared components

| Component | Use | Where |
|---|---|---|
| Data table | server-side paging, search, filter dropdowns, column visibility | all list pages |
| Form controls | consistent validation messages | all forms |
| Confirm dialog | destructive actions | delete, bulk actions |
| File upload + preview | type/size hints, authorised preview in modal | document fields |
| Glossary tooltip | explain domain terms | complex forms |

## 6. Responsive behaviour

| Breakpoint | Width | Behaviour |
|---|---|---|
| Mobile | < 768 px | sidebar collapses to drawer, tables scroll or stack |
| Tablet / small laptop | 768–1024 px | {…} |
| Desktop | > 1024 px | full layout |

Every page is verified at mobile, 1024 px and desktop widths with zero console errors (`testing/uat.md` Section 5).
