# prod-docs-templates/ — Server Documentation Set

> **Type:** GUIDE (read-only)
> **Read when:** creating `prod-docs/` for a project or server, copying documentation to a server, or onboarding a server in a server-ops workspace.

These templates produce the documentation that describes production: how the server is built, how the app is deployed, backed up, monitored and secured, and how agents working **on the server** must behave and report. The set is written in the workspace (`prod-docs/`, outside git) and a copy is placed on the server so an agent or administrator there has the same picture.

## 1. Output layout

Application project (one app, one or a few servers):

```
prod-docs/
├── AGENTS.md                         <- server agent contract (AGENTS.md)          → copied to {HOST_AGENTS_FILE} or {APP_AGENTS_FILE}
├── credentials/                      <- the ONLY place for secrets in documentation — NEVER copied to a server
└── docs/                                                                          → copied to {SERVER_DOCS_DIR}
    ├── README.md                     <- index + quick reference (docs/README.md)
    ├── production-readiness.md       <- from ai-rules/deployment/production-readiness.md
    ├── changelog.md                  <- infrastructure change history (docs/changelog.md)
    ├── troubleshooting.md            <- known issues and fixes (docs/troubleshooting.md)
    ├── architecture/overview.md  network-topology.md
    ├── tech-stack/{component}.md     <- one per app/component (docs/tech-stack/_TEMPLATE.md)
    └── operations/
        ├── deployment.md  repository-access.md  backup.md  monitoring.md  security.md   (this folder)
        ├── ssh-access.md                                   (ai-rules/deployment/ssh-access.md)
        └── queue-workers.md  scheduler.md  cronjob.md  health-check.md  ssl-renewal.md  log-rotation.md
                                                            (ai-rules/operations/_templates/)
```

Server-ops workspace: the same set per server under `prod-docs/servers/{server}/` (see [server-ops/README.md](../server-ops/README.md)).

Reports written by agents **on the server** go to `{AGENT_REPORTS_DIR}` on that server (templates in [reports-agents/](./reports-agents/_TASK_TEMPLATE.md)). Reports written from the workspace go to `reports/task/YYYY-MM/`.

## 2. Host conventions (placeholders)

Shared hosts need predictable locations. Every template uses these placeholders; the real values for a server are recorded once, in the "Host conventions" table of that server's `AGENTS.md`.

| Placeholder | Meaning | Recommended default |
|---|---|---|
| `{HOST_AGENTS_FILE}` | host-level agent file, read first by any agent that logs into the host | `/root/AGENTS.md` (or `~/AGENTS.md` of the operator user) |
| `{SERVER_DOCS_DIR}` | host-level copy of `prod-docs/docs/` | next to the agent file, e.g. `/root/server-docs/` |
| `{APP_DIR}` | root of one app on the host | `/opt/{app}/` |
| `{APP_AGENTS_FILE}` | per-app agent notes (app-specific rules, paths, contacts) | `/opt/{app}/AGENTS.md`; if `{APP_DIR}` is itself a git checkout, put it alongside (`/opt/{app}.AGENTS.md`) or exclude it via `.git/info/exclude` |
| `{AGENT_REPORTS_DIR}` | reports by agents working on the host | `/opt/reports-agent/` with `YYYY-MM/` subfolders |
| `{BACKUP_DIR}` | server-side backups per app | `/srv/backup/{app}/` |
| `{TIMEZONE}` | timezone for schedules and reports | `TIMEZONE` from `PROJECT_CONFIG.md` |

A host-level `AGENTS.md` describes the whole host (all apps, shared rules). A per-app file only adds what is specific to that app and points back to the host file.

## 3. Create and copy

1. Copy the templates into `prod-docs/` and fill every `{…}`; delete sections that do not apply rather than leaving placeholders.
2. Put real secrets only in `prod-docs/credentials/` (one file per system, e.g. `db.md`, `smtp.md`, `git.md`, `servers.md`). Every other file refers to them by name (`See prod-docs/credentials/db.md`) or by `.env` key name.
3. Copy to the server (only with `SERVER_ACCESS: maintenance`, or let the owner run it):

   ```bash
   ssh {server} 'install -d -m 700 {SERVER_DOCS_DIR} {AGENT_REPORTS_DIR}'
   rsync -av --delete --exclude 'credentials/' prod-docs/docs/ {server}:{SERVER_DOCS_DIR}/
   scp prod-docs/AGENTS.md {server}:{HOST_AGENTS_FILE}
   rsync -av ai-rules/prod-docs-templates/reports-agents/_TASK_TEMPLATE.md \
             ai-rules/prod-docs-templates/reports-agents/_DAILY_SUMMARY_TEMPLATE.md {server}:{AGENT_REPORTS_DIR}/_templates/
   ```

   Create `{AGENT_REPORTS_DIR}/changelog.md` from [reports-agents/changelog.md](./reports-agents/changelog.md) on first setup.
4. The workspace copy is the source of truth. If someone edits docs on the server, pull the change back (`rsync` from server to a temp folder, diff, merge) before the next push.

## 4. Writing rules

- English or `LANGUAGE` from `PROJECT_CONFIG.md`; tables and commands over prose.
- IPs and hostnames are allowed here (outside git) but not in anything that goes into a code repo or to third parties.
- Every command must be copy-pasteable and safe; destructive commands are marked and require approval.
- Keep files current: an outdated server doc is worse than none. Each file ends with `Last updated: YYYY-MM-DD`.
- Time values include the zone.

## 5. Files in this folder

| Template | Output |
|---|---|
| [AGENTS.md](./AGENTS.md) | `prod-docs/AGENTS.md` |
| [docs/README.md](./docs/README.md) | `prod-docs/docs/README.md` |
| [docs/changelog.md](./docs/changelog.md) | `prod-docs/docs/changelog.md` |
| [docs/troubleshooting.md](./docs/troubleshooting.md) | `prod-docs/docs/troubleshooting.md` |
| [docs/architecture/overview.md](./docs/architecture/overview.md) | `prod-docs/docs/architecture/overview.md` |
| [docs/architecture/network-topology.md](./docs/architecture/network-topology.md) | `prod-docs/docs/architecture/network-topology.md` |
| [docs/tech-stack/_TEMPLATE.md](./docs/tech-stack/_TEMPLATE.md) | `prod-docs/docs/tech-stack/{component}.md` |
| [docs/operations/deployment.md](./docs/operations/deployment.md) | `prod-docs/docs/operations/deployment.md` |
| [docs/operations/repository-access.md](./docs/operations/repository-access.md) | `prod-docs/docs/operations/repository-access.md` |
| [docs/operations/backup.md](./docs/operations/backup.md) | `prod-docs/docs/operations/backup.md` |
| [docs/operations/monitoring.md](./docs/operations/monitoring.md) | `prod-docs/docs/operations/monitoring.md` |
| [docs/operations/security.md](./docs/operations/security.md) | `prod-docs/docs/operations/security.md` |
| [reports-agents/_TASK_TEMPLATE.md](./reports-agents/_TASK_TEMPLATE.md) | `{AGENT_REPORTS_DIR}/YYYY-MM/YYYY-MM-DD-{slug}.md` |
| [reports-agents/_DAILY_SUMMARY_TEMPLATE.md](./reports-agents/_DAILY_SUMMARY_TEMPLATE.md) | `{AGENT_REPORTS_DIR}/YYYY-MM/YYYY-MM-DD-00-summary.md` |
| [reports-agents/changelog.md](./reports-agents/changelog.md) | `{AGENT_REPORTS_DIR}/changelog.md` |
