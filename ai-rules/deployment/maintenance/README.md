# maintenance/ — Yearly Maintenance Contracts

> **Type:** RULE (read-only)
> **Read when:** `MAINTENANCE_ACTIVE: true` in `dev-docs/ai/PROJECT_CONFIG.md`, or the owner asks to prepare a maintenance scope or report.

Many projects are maintained under a yearly contract with a defined scope of work (e.g. Terms of Reference / KAK). These templates turn that contract into a plan, execute it scope by scope, and produce reports the client can accept.

## 1. Activation

- Active only when `MAINTENANCE_ACTIVE: true` in `PROJECT_CONFIG.md`. When `false`, do not run maintenance scopes or access servers for maintenance unless the owner explicitly asks for a specific task.
- Server access still follows `SERVER_ACCESS` and the registry in `prod-docs/docs/operations/ssh-access.md` ([template](../ssh-access.md)).
- The owner switches the flag; record the change in the PROJECT_CONFIG change log.

## 2. Files

| File | Type | Output |
|---|---|---|
| [_template-annual-scope.md](./_template-annual-scope.md) | TEMPLATE | `reports/maintenance/{YYYY}/scope-of-work.md` |
| [_template-scope-report.md](./_template-scope-report.md) | TEMPLATE | `reports/maintenance/{YYYY}/scope-{a,b,c…}-{slug}.md` |
| [backup-procedure.md](./backup-procedure.md) | RULE | executed as Scope A every year |

## 3. Output layout

```
reports/maintenance/{YYYY}/
├── scope-of-work.md                         <- yearly scope (from the contract / Terms of Reference)
├── scope-a-production-backup.md             <- one report per scope
├── scope-b-{slug}.md
├── YYYY-MM-DD-maintenance-report.md         <- summary report (Section 5); one per reporting period
└── assets/                                  <- exported diagrams (PNG) and screenshots
```

Day-to-day task reports during maintenance still go to `reports/task/YYYY-MM/` and are referenced from the scope reports.

## 4. Workflow

1. Check `MAINTENANCE_ACTIVE`. If `false`: stop.
2. Read `reports/maintenance/{YYYY}/scope-of-work.md`. If the contract document is in `referensi-data/`, extract the scope from it.
3. If no scope exists, draft one from `_template-annual-scope.md` based on the current state: versions and end-of-life dates, `prod-docs/` findings, hardening status, open `KNOWN_ISSUES.md` / `TECHNICAL_DEBT.md`. **Scope A is always the production backup.** Mark it `Draft` until the owner approves.
4. Execute scopes in order. Each scope: plan → backup → execute → verify → scope report.
5. Write the summary report per reporting period (Section 5).
6. Close the year: all scopes `Done` or explicitly carried over; owner sets `MAINTENANCE_ACTIVE: false` when the contract ends.

## 5. Summary report structure (`YYYY-MM-DD-maintenance-report.md`)

1. Header: project, contract year, reporting period (as written in the contract), status
2. Executive summary (5 lines, non-technical)
3. Scope status table: scope · description · status · report link · date completed
4. Key results and evidence (backup sizes and checksums, versions before → after, uptime)
5. Issues, risks and recommendations for next period / next year
6. Attachments list

## 6. Writing rules for client-facing maintenance reports

Defaults; `STANDING_RULES.md` may override.

1. Name the actor as "the technical team" (or the owner's company); do not name AI tools or agents.
2. Do not name workstation brands or local paths; use `{local-backup-path}` style placeholders or "local workstation".
3. Do not include SSH aliases, IP addresses, usernames or any credential; say "the application server", "the database server".
4. Diagrams: export to PNG in `assets/` and reference the image; do not paste Mermaid source into the report.
5. The reporting period follows the contract (e.g. budget year months), not the exact execution dates; execution dates go in the evidence section.
6. Language: `LANGUAGE` from `PROJECT_CONFIG.md`.
