# reports-templates/ — Reports and Deliverables

> **Type:** RULE (read-only)
> **Read when:** writing any report, document or message that leaves the agent's working notes: task reports, monthly reports, audits, maintenance reports, external packages, presentations, user guides, client messages.

Everything in `reports/` is an **output** at the project root. Never put reports inside a code folder.

## 1. Output structure

```
reports/
├── delivery-log.md                          <- every file delivered outside the team (Section 3)
├── task/
│   └── YYYY-MM/
│       └── YYYY-MM-DD-{slug}.md             <- one per completed task (task-report-rules.md)
├── monthly/
│   ├── README.md                            <- conversion rules for this project
│   └── YYYY-MM/
│       ├── YYYY-MM-monthly-report.md        <- markdown draft
│       ├── assets/                          <- screenshots used in the report
│       └── final/                           <- .docx + .pdf generated from the owner's template
├── daily/
│   └── YYYY-MM/
│       └── YYYY-MM-DD.md                    <- daily or catch-up report (daily-report-template.md)
├── audit/
│   └── YYYY-MM-DD-{module|topic}.md         <- functional / security / readiness audits
├── maintenance/                             <- only when MAINTENANCE_ACTIVE: true
│   └── {YYYY}/                              <- layout: deployment/maintenance/README.md Section 3
│       ├── scope-of-work.md
│       ├── scope-{a|b|c}-{slug}.md
│       └── YYYY-MM-DD-maintenance-report.md
├── procurement/                             <- optional module (procurement/README.md)
│   └── {YYYY}-{package-slug}/
├── user-changelog.md                        <- plain-language changes for end users
└── {YYYY-MM-DD}-{purpose}/                  <- external document package
    ├── working/                             <- drafts, sources, notes (never shipped)
    └── package/                             <- final files, ready to zip
```

## 2. Which file to read

| Need | Read |
|---|---|
| Task report after a commit / release | [task-report-rules.md](./task-report-rules.md), [task-report-template.md](./task-report-template.md) |
| Monthly report (draft → .docx + .pdf) | [monthly-report-rules.md](./monthly-report-rules.md), [monthly-report-template.md](./monthly-report-template.md), [monthly-conversion-readme-template.md](./monthly-conversion-readme-template.md) |
| Daily report or catch-up reports for missed days | [daily-report-template.md](./daily-report-template.md) |
| Functional audit, security self-assessment, readiness check | [audit-report-template.md](./audit-report-template.md) |
| Maintenance contract scope and reports | [deployment/maintenance/README.md](../deployment/maintenance/README.md) (templates `_template-annual-scope.md`, `_template-scope-report.md`) |
| Documents for people outside the team | [external-package.md](./external-package.md) |
| Short message to paste into a chat app | [client-message-template.md](./client-message-template.md) |
| Presentations, user guides, user-facing changelog | [deliverables.md](./deliverables.md) |
| Terms of reference, budget, estimate, quotation, handover, invoice | [procurement/README.md](./procurement/README.md) |
| Payment-stage reports (inception / interim / final), operational manual, wording for audited documents | [procurement/progress-reports.md](./procurement/progress-reports.md) |

## 3. Rules for every report

### 3.1 Submitted reports are immutable

1. A report counts as **submitted** once it is delivered to a client, stakeholder or authority (sent, uploaded, printed, signed). Record every delivery in `reports/delivery-log.md` (template below).
2. You MUST NOT edit a submitted file, its `.docx`/`.pdf`, or its assets.
3. A correction is a **new file** with a version suffix (`...-v2.md`, `...-v2.docx`) and a change note at the top: what changed, why, who asked, date.
4. Drafts that were never delivered MAY be edited freely.

```markdown
# Delivery Log

| Date | File(s) | Version | Recipient (role) | Channel | SHA-256 (first 12) | Notes |
|---|---|---|---|---|---|---|
| YYYY-MM-DD | reports/monthly/2026-03/final/monthly-report-2026-03.pdf | v1 | client PIC | email | 3f9a0c1b2d4e | |
```

### 3.2 Dates are the true dates of the work

1. Every task, finding and activity carries the date it actually happened (from commit dates, logs, task reports).
2. You MUST NOT move work into another reporting period on your own initiative (e.g. to fill an empty month).
3. Payment-stage reports present schedules and progress in implementation weeks instead of dates (`procurement/progress-reports.md` Section 4). This is presentation only: the work keeps its true dates in the working notes.
4. If the owner **explicitly** instructs a different period assignment, comply, and record the original dates in the report's internal notes (`working/` or an HTML comment in the markdown draft) together with the instruction and its date.

### 3.3 Facts are verified, placeholders are zero

1. Final documents MUST contain **zero placeholders**: no `{...}`, `TODO`, `TBD`, `xxx`, `lorem ipsum`, `[name]`, empty table cells that should hold data.
2. Names, titles, positions, institution names, regulation numbers, contract numbers, amounts and dates MUST be checked against an official source before the document is final.
3. Source hierarchy when sources disagree: **official documents** (contracts, decrees, signed letters, the owner's templates in `referensi-data/`) > **raw data** (database, logs, spreadsheets) > **assumptions**. An assumption that remains MUST be listed to the owner before delivery, never hidden in the document.
4. Numbers: recompute every total, percentage and count; never copy a total without recomputing it.

Check before marking final:

```bash
grep -nE '\{[^}]*\}|TODO|TBD|xxx|lorem|\[name\]' {file}.md    # must return nothing
```

### 3.4 Audience and hygiene

- Internal reports (task, audit) MAY contain paths, commit hashes and technical detail.
- Anything that leaves the team follows [external-package.md](./external-package.md): adapted to the audience, no local paths, device names, SSH aliases, internal tool names or AI mentions.
- Secrets never appear in any report. Mask values (`DB_PASSWORD=***`), refer to key names.
- Personal data in screenshots or tables MUST be masked unless the document's purpose requires it and the recipient is authorised.

### 3.5 Language

Reports use `LANGUAGE` from `PROJECT_CONFIG.md`, unless the recipient requires another language (record that in `STANDING_RULES.md`).
