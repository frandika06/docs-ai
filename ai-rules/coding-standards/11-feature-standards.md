# 11 — Feature Completeness Standards

> **Type:** RULE (read-only)
> **Read when:** building or extending a menu, module, import/export, document output, settings, notifications or integration; before declaring a feature done.

A feature is **done** only when it meets this file, [10](./10-database-standards.md) and [12](./12-ui-ux-standards.md), is verified per `testing/README.md`, and its T2 docs are updated. Partial features MUST be listed as remaining work in the closing report, never presented as complete.

## 1. CRUD menus are complete

Every data menu MUST provide, unless the owner explicitly scopes it down (record in `STANDING_RULES.md` or the module doc):

| Capability | Requirements |
|---|---|
| **List** | Server-side pagination; search; filters on the main attributes (status, unit, period, category); sortable columns; page-size selector; total count; active-filter badges with clear-all; state kept in the URL |
| **Create** | Form with validation (server + inline), required markers, sensible defaults, success message, redirect to detail or list |
| **Edit** | Same form component as create; optimistic-lock or "last updated by/at" shown for records edited by several people |
| **Detail** | Read-only view with related data (tabs for children: documents, history), created/updated by/at |
| **Delete** | Soft delete; confirmation dialog naming the record; blocked or explained when dependent records exist |
| **Restore** | "Deleted" filter / trash view and restore action for users with the restore permission (admin by default) |
| **Permissions** | `view`, `create`, `update`, `delete`, `restore`, `export`, `import` per resource, checked server-side; buttons hidden when not permitted |
| **Audit** | All writes recorded in the audit trail; history tab on detail for important entities |
| **Bulk actions** | Where users handle many rows (approve, delete, export selected), with confirmation and a result summary |

## 2. Import and export (Excel)

1. **Export:** current list with active filters applied, to `.xlsx` (CSV optional). Column headers in the UI language. Large exports run as a queued job and notify the user when ready. PII columns follow `PII_FIELDS` masking unless the user has the permission to export them (export of personal data is audited).
2. **Import** wherever users would otherwise type many rows:
   - Downloadable **template** (headers, data validation/dropdowns for reference values, an instructions sheet).
   - Downloadable **sample file** filled with realistic example rows.
   - **Validation before commit:** parse → validate every row → show a **validation report** (row number, column, message) → user confirms → import in a transaction or in chunks with a result summary (inserted / updated / skipped / failed).
   - Idempotent matching by a natural key (e.g. employee number), so re-importing updates instead of duplicating.
   - Large files processed in a queue with progress.
3. Import/export definitions live in the module (`Imports/`, `Exports/`), using one shared engine.

## 3. Official documents from templates

1. Letters, certificates, reports and forms that leave the system are generated from **Word (`.docx`) or HTML/PDF templates managed by admins** (upload, version, activate), not hard-coded in views.
2. Templates use documented placeholders (`${employee_name}`, `${date}`); the admin UI lists available placeholders per document type and offers a preview with sample data.
3. Output to external parties is **PDF** by default (DOCX only when the recipient must edit). Include institution letterhead, numbering scheme from settings, signature/QR verification when required.
4. Generation runs as a job for batches; generated files are stored privately and linked to the record and the audit trail.

## 4. Configurable over hard-coded

| Kind of value | Lives in | Never in |
|---|---|---|
| Business values (quotas, fees, deadlines, thresholds, numbering formats, labels, contact info) | Settings (admin UI) or master data | Code constants, `.env` |
| Who can do what | Dynamic roles + permissions managed in the admin UI; Super Admin has all permissions | `if ($user->email === ...)`, hard-coded role names in business logic |
| Feature switches | Settings / feature flags table, per module | Commented-out code, `.env` |
| Integration credentials | `.env` by default; per-module credentials MAY be stored **encrypted** in the DB when admins must manage them in the UI (owner-approved, never displayed back in full) | Code, docs outside `prod-docs/credentials/` |
| Infrastructure (DB host, queue driver, mail transport) | `.env` / config | Settings UI |

**New optional features default to OFF** behind a setting, so a release never changes behaviour for users until an admin enables it. Mandatory fixes and security controls are not optional features.

## 5. Notifications module (standard)

| Requirement | Detail |
|---|---|
| Channels | Email (SMTP/API) and messaging channels (e.g. WhatsApp gateway, SMS, in-app), each **configured in the admin panel** (enable/disable, sender, provider settings, test-send button) |
| Templates | Per event and channel, editable by admins, with placeholders and preview; UI-language aware |
| Delivery | Always through the **queue**; retries with backoff; per-recipient and per-event **rate limits / de-duplication (anti-spam)**; quiet hours if configured |
| Log | Delivery log per message: event, channel, recipient (masked), status, provider response, attempts, timestamps; admin can **resend** failed messages |
| Preferences | Users MAY opt out of non-mandatory notifications |
| Non-production | Outside production, notifications go only to developer/test recipients (allow-list or catch-all mailbox) |

## 6. External integrations: fallback strategy

1. Every integration has a client wrapper with timeouts, retries with backoff, circuit-breaker or failure counter, and structured logs (no secrets).
2. Define the **fallback** for each: cached last-good data, queued retry, manual entry/upload path, or a friendly "service temporarily unavailable" state. A third-party outage MUST NOT break unrelated pages.
3. Sync jobs record a sync log (started, finished, counts, errors) visible to admins, with a "sync now" action.
4. Document each integration in `dev-docs/integrations/{service}.md` (endpoints, auth, limits, fallback, contact) — names of secrets only.

## 7. Admin essentials (every application)

- **Users, roles, permissions** management; role switcher when a user holds several roles; impersonation ("log in as") for Super Admin with audit and a visible banner.
- **Settings** pages grouped per module.
- **Audit trail viewer:** filter by actor, action, entity, date; diff view of old/new values (masked PII); export for auditors.
- **Master data** management screens for every reference list used in dropdowns.
- **System health page** for admins (queue status, last scheduler run, failed jobs, storage use, version).

## 8. Help and in-app guidance

1. Each module has a **user guide** reachable from the app (help icon / "Guide" menu): purpose, roles, step-by-step tasks with screenshots, FAQ. Written for end users in `UI_LANGUAGES`, no technical terms.
2. Jargon fields have **help tooltips**; empty states explain what to do next.
3. User-facing release notes ("What's new") in plain language when a release changes how users work.

## 9. New-module checklist (multi-module monoliths)

A new module is not done until every item is checked (copy this list into the module's task):

- [ ] Folder layout copies the reference module ([09](./09-project-structure.md)); routes grouped and named ([02](./02-route-organization.md))
- [ ] Permissions defined (`{module}.{resource}.{action}`), seeded, assigned to default roles
- [ ] Menu entries registered, visible only with permission; module dashboard locked for users without access
- [ ] SSO / role mapping updated (which external roles or groups map to module roles)
- [ ] Relations to master data (people, units, positions) via FKs — no duplicated master tables ([10](./10-database-standards.md) §9)
- [ ] Production seeders (reference data, permissions) and demo seeders (realistic data for every role)
- [ ] Module dashboard with the key numbers and shortcuts for its roles
- [ ] Import/export where users manage many rows (§2)
- [ ] Settings registered in the shared settings UI; optional features default OFF
- [ ] Notifications through the notifications module (§5)
- [ ] UI consistent with the reference module and the design system ([12](./12-ui-ux-standards.md))
- [ ] In-app user guide (§8)
- [ ] Tests: feature tests per route, permission tests per role
- [ ] Docs T2: `dev-docs/modules/{module}/`, `MODULE_MAP.md`, `CHANGELOG.md`

---

Back to [index](./CODING_STANDARDS.md)
