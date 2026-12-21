# Deliverables: Presentations, User Guides, User-Facing Changelog

> **Type:** RULE (read-only)
> **Read when:** the owner asks for a presentation, slide deck, handout, user guide, manual, help pages or release notes for users.

All of these are external documents: [external-package.md](./external-package.md) applies (audience, hygiene, verified facts, zero placeholders, immutability after delivery).

## 1. Presentations

| Item | Rule |
|---|---|
| Output | `reports/{YYYY-MM-DD}-{purpose}/package/`: `{name}.pptx` + `{name}.pdf` (same content); optional `{name}-handout.pdf` |
| Template | The owner's slide template from `referensi-data/templates/` when present (copy, never modify the original) |
| Structure | Title → context/problem → what was done → results (with numbers) → demo screenshots → next steps / decision needed → contact |
| Text | One message per slide; short phrases; speaker notes carry the detail |
| Visuals | Screenshots from staging or production with demo/masked data (rules in `monthly-report-rules.md` Section 4); charts with labelled axes and sources |
| Handout | Optional, when the audience needs to read later: fuller text, one or two slides per page, or a short document version |
| Check | Open the `.pptx`, verify fonts render, no overflowing text; export PDF and check every page |
| Task report | `category: presentation` |

## 2. User guides

Two forms, kept consistent:

| Form | Where | Content |
|---|---|---|
| In-app help | in the code (help page, contextual tooltips, empty-state hints), in `UI_LANGUAGES` | short task-oriented steps, per module and role |
| PDF guide | `reports/{YYYY-MM-DD}-user-guide/package/{system}-user-guide-{role}.pdf` (source `.md`/`.docx` in `working/`) | full guide per role: login, main tasks, screenshots, FAQ, contact for help |

Rules:
- Organise by **role and task** ("How to approve a leave request"), not by menu or table.
- Screenshots from staging with demo data, consistent width, numbered captions.
- Update the guide when a release changes a documented screen; a new guide version is a new file (`-v2`).
- Plain language; no internal terms; explain error messages users may see and what to do.
- When the contract requires an **operational manual** (Panduan Operasional) as a deliverable, use the book form in [procurement/progress-reports.md](./procurement/progress-reports.md) Section 6: Ch. I overview and access, Ch. II steps per role, Ch. III SOP tables, FAQ and contacts.

## 3. User-facing changelog

The technical changelog is `dev-docs/CHANGELOG.md` (developers). Users get a separate, plain-language log.

| Item | Rule |
|---|---|
| Source file | `reports/user-changelog.md` (newest first); MAY also be shown in-app as "What's new" |
| When | Updated at every production release (T3) |
| Content | Only changes users can notice. Group as New / Improved / Fixed. One line each, in user terms |
| Exclude | Refactors, dependency updates, internal security details, commit hashes, file names |

```markdown
## {YYYY-MM-DD} — version {X.Y.Z}

**New**
- {You can now export the employee list to Excel.}

**Improved**
- {The dashboard loads faster.}

**Fixed**
- {Dates in the leave report now show the correct month.}
```

The client message for the same release (`client-message-template.md`) is derived from this entry.
