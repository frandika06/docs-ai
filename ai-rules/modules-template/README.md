# Modules Index — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/modules/README.md` (index) and `dev-docs/modules/{module}/*.md` (from [`_template/`](./_template/))
> One folder per module, split by aspect so an agent reads only what the task needs. The module `README.md` is a short index, never the whole story.
> Update (T2): when a module is added, changes state, or one of its aspects changes in code.

## Split-per-aspect rule

| File | Content | Create when |
|---|---|---|
| `README.md` | state, purpose (1 paragraph), links, sources | always |
| `routes.md` | route groups, endpoints, middleware | module has routes |
| `controllers.md` | controllers/handlers, actions, request classes | module has controllers |
| `models.md` | models, relations, scopes, casts | module has models |
| `services.md` | services/actions, business rules, transactions | module has a service layer |
| `views.md` | pages, components, template mapping | module has UI |
| `database.md` | tables, migrations, seeders | module owns tables |
| `permissions.md` | permissions, role access, sensitive actions | module has its own permissions |
| `dependencies.md` | other modules, integrations, shared infrastructure | module depends on anything |
| `CHANGELOG.md` | module versions and user-facing changes | module is versioned (Section "Versioned modules") |

- Create only the files that apply; a small module may need just `README.md` + `routes.md`.
- One aspect per file. If an aspect grows large, split it (`services-approval.md`, `services-reporting.md`).
- Tables over prose. Paths relative to the repo; name the repo for `fullstack`.

## Index

| Module | Repo | State | Version | Route prefix | Docs |
|---|---|---|---|---|---|
| `{module}` | {apps / backend + frontend} | {Planned / In progress / Beta / Production / Deprecated} | {`2.0.0` or — (app version)} | `/{prefix}` | [`{module}/README.md`](./{module}/README.md) |

Code locations: `dev-docs/ai/MODULE_MAP.md`.

## Versioned modules

By default a module has no version of its own: it ships with the app version (`dev-docs/CHANGELOG.md`). Give a module its own version only when at least one of these is true:
- it is procured, reported or paid as a separate engagement, so progress reports need to name its version;
- it replaced a standalone application that users or other organisations know by name;
- it has its own public page, user guide or release notes.

Supporting modules (approvals, numbering, master data, settings) stay on the app version. Versioning every module costs more documentation than it is worth.

Rules:
1. **SemVer per module, independent of the app version.**
   - MAJOR: the module's data or flow becomes incompatible (old records unreadable, permissions removed).
   - MINOR: new features.
   - PATCH: fixes.

   The agent proposes the bump and the owner confirms it, like the app version.
2. **Tags stay per app release.** Modules get no git tags. The module changelog maps each module version to the app release that shipped it.
3. **The registry holds released versions only.** Example: `config/modules.php` with `version` and `released` per module. The next version waits in the module changelog's `[Unreleased]` until the app release is confirmed (`workflow/03-release-sop.md`).
4. **Changelog per module.** `{module}/CHANGELOG.md` comes from [`_template/CHANGELOG.md`](./_template/CHANGELOG.md), written for the module's users. Entries in the app `dev-docs/CHANGELOG.md` keep the `{module}:` prefix.
5. **Numbering continues from a predecessor.** A standalone application that the module replaced counts as `1.x`. Moving it into the host app is a MAJOR change, so the first release inside the host app is `2.0.0`. A module with no predecessor starts at `1.0.0`. The `1.x` history is one row, not detailed.
6. **Users see the release month**, e.g. "December 2026". Store `released` as `YYYY-MM`. Exact dates stay in the app changelog and git.
7. **Show the version where users meet the module:** its public page, its user guide, and progress reports or operational manuals about it (`reports-templates/procurement/progress-reports.md`), together with the app version.
8. **A wrong number after a tag:** never move or recreate the tag. Note in the module changelog what the tag contains and the corrected number, and fix the registry in the next release.

## Modules that replaced a standalone application

When a module replaces an application that had its own domain or portal menu (scenario 3, merger):
- Give it a **public landing page** inside the host app, e.g. `/{module}`. The page shows what the module does, its features and workflow, screenshots from fictitious data, links to sign in and to its public functions, and the module version. The closing call to action is the module's main public service.
- Keep the page static: no database queries, no personal data, no external assets (CSP).
- Point the portal menu to this page in the same tab, and hide the menu when the module is disabled.
- Redirect the old domain to the page at cutover, and record the redirect in the merger plan and the deploy plan.
- Planning class M (`workflow/07-planning-gate.md`).
