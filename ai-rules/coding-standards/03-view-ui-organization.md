# 03 — View and UI Code Organization

> **Type:** RULE (read-only)
> **Read when:** creating or changing pages, templates, components, layouts or front-end state.

This file covers how UI **code** is organized. What the UI must look like and how it behaves is in [15-ui-ux-standards.md](./15-ui-ux-standards.md).

## 1. Rules

1. **One page file = one page.** Pages compose sections; they do not contain every field and table inline. Page <= 400 lines (hard), component <= 300 (see [01](./01-file-size-limits.md)).
2. **Each component / partial has one responsibility** (a form section, a table, a filter bar, a modal).
3. **Shared UI lives in one place** (`components/ui/` or the design system / template). Before writing a new button, modal, table, badge or form field, you MUST search for an existing one and reuse it.
4. **Module-specific UI lives with its module** (`features/hr/components/`, `resources/views/hr/employees/partials/`).
5. **One layout per area** (admin, public, auth, print). Pages never repeat the shell (sidebar, topbar, footer).
6. **No business logic in views.** Views format and display. Calculations, permission decisions and queries happen in services / view models / composables / server components. A view MAY check a permission flag that the backend already computed (`@can`, `v-if="can.update"`).
7. **No data fetching inside presentational components.** Fetch in the page / container / composable / loader, pass data down.
8. **Same form for create and edit.** One form component with a mode, not two copies.
9. **No inline styles and no ad-hoc colours.** Use template / design-system classes and tokens. Custom CSS only for components the template lacks, in a module-scoped file.
10. **No inline scripts** in templates (CSP, see `security/part-b-http-security-headers.md`). Use bundled JS modules.
11. **All user-facing text** goes through the translation layer when `UI_LANGUAGES` has more than one language, and SHOULD anyway (keys per module: `hr.employees.title`).
12. **Assets are bundled and self-hosted** (`CDN_ALLOWED: false` by default). No `<script src="https://cdn...">`.

## 2. Folder patterns

### Laravel Blade / Livewire

```
resources/views/
├── layouts/{admin,public,auth,print}.blade.php
├── components/ui/               # x-ui.button, x-ui.modal, x-ui.data-table ...
└── hr/employees/
    ├── index.blade.php          # list page: filter bar + table component
    ├── form.blade.php           # shared create/edit form
    ├── show.blade.php           # detail with tabs
    └── partials/
        ├── form-personal.blade.php
        ├── form-employment.blade.php
        ├── show-tab-documents.blade.php
        └── filters.blade.php
```

Livewire: one component class per interactive unit (`Hr\Employees\Table`, `Hr\Employees\Form`); component classes delegate to services exactly like controllers.

### Nuxt / Vue

```
app/
├── layouts/{admin,public,auth}.vue
├── components/ui/               # shared, design-system level
├── features/hr/
│   ├── components/EmployeeForm.vue
│   ├── components/EmployeeFormPersonal.vue
│   ├── components/EmployeeTable.vue
│   ├── composables/useEmployees.ts   # data fetching + state
│   └── types.ts
└── pages/hr/employees/
    ├── index.vue                # thin: uses features/hr
    ├── create.vue
    └── [id]/{index,edit}.vue
```

### Next / React

```
src/
├── app/(admin)/hr/employees/{page.tsx, [id]/page.tsx, new/page.tsx}
├── components/ui/
└── features/hr/
    ├── components/{EmployeeForm.tsx, EmployeeTable.tsx}
    ├── hooks/useEmployees.ts
    ├── api.ts                   # typed client for /api/v1/hr
    └── schemas.ts               # zod schemas shared by form + API
```

## 3. Composition example

```vue
<!-- pages/hr/employees/[id]/edit.vue : thin page -->
<script setup lang="ts">
const route = useRoute()
const { employee, update, pending } = useEmployee(route.params.id as string)
</script>

<template>
  <PageHeader :title="$t('hr.employees.edit')" :back="{ name: 'hr-employees' }" />
  <EmployeeForm v-if="employee" mode="edit" :model-value="employee" :loading="pending" @submit="update" />
</template>
```

```blade
{{-- hr/employees/form.blade.php : shared form, sections as partials --}}
<x-ui.form :action="$action" :method="$employee->exists ? 'PUT' : 'POST'">
    @include('hr.employees.partials.form-personal')
    @include('hr.employees.partials.form-employment')
    <x-ui.form-actions :cancel="route('hr.employees.index')" />
</x-ui.form>
```

## 4. State and data

| Concern | Where |
|---|---|
| Server data (lists, detail) | Composable / hook / loader with caching (e.g. `useFetch`, TanStack Query) |
| Form state + validation | Form library + schema shared with API where possible |
| Global UI state (sidebar, active role, locale) | Store (Pinia, Zustand, Context) — small |
| Permissions | Computed by backend, delivered with the session/user payload |
| URL state (filters, page, sort) | Query string, so lists are shareable and survive refresh |

---

Back to [index](./CODING_STANDARDS.md)
