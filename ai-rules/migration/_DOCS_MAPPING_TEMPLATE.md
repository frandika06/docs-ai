# Documentation Mapping Rules

> **Type:** GUIDE (read-only)
> **Read when:** Step 3 of a docs migration (`migration/README.md`) — deciding where each piece of old content goes.

## 1. Planning (`planning/`)

| Content | Typical signals | Target |
|---|---|---|
| Project description, goals, scope | "about", "overview", "background" | `planning/PROJECT_BRIEF.md` |
| Requirements, user stories, feature lists | "requirements", "user story", "features" | `planning/prd.md` |
| Stack choice and system design | "tech stack", "why we chose" | `planning/architecture.md` |
| Planned data model | "ERD", "schema", "entities" | `planning/database.md` |
| Module breakdown | "modules", "features per area" | `planning/modules.md` |
| API specification | "endpoints", "REST", "OpenAPI" | `planning/api-contract.md` |
| UI plans, mockups | "pages", "layout", "design" | `planning/wireframe.md` |
| Milestones, deadlines | "roadmap", "sprint", "release plan" | `planning/timeline.md` |
| Who asked for what | requests in emails/notes | `planning/requests-log.md` |
| What the client decided | "agreed", "approved", "decided" | `planning/decisions-log.md` |
| Meeting minutes | "minutes", "notes from meeting" | `planning/meetings/YYYY-MM-DD-{topic}.md` |

## 2. Development docs (`dev-docs/`)

| Content | Typical signals | Target |
|---|---|---|
| System overview, stack in use | "how it works", "system description" | `dev-docs/ai/PROJECT_CONTEXT.md` |
| Patterns, philosophy | "architecture", "pattern", "approach" | `dev-docs/ai/PROJECT_MENTAL_MODEL.md` |
| Module → code location | "module X lives in", folder trees | `dev-docs/ai/MODULE_MAP.md` |
| Conventions | "coding style", "conventions" | `dev-docs/ai/CODING_RULES.md` |
| Permanent instructions to agents/devs | "always", "never", "from now on" | `dev-docs/ai/STANDING_RULES.md` (owner confirms) |
| Settings, commands, URLs | "config", "run tests with" | `dev-docs/ai/PROJECT_CONFIG.md` |
| Current progress | "status", "progress", "WIP" | `dev-docs/ai/CURRENT_STATE.md` |
| To-do lists | "todo", "backlog", "pending" | `dev-docs/ai/TASKS.md` |
| Known bugs | "bug", "issue", "workaround" | `dev-docs/ai/KNOWN_ISSUES.md` |
| Debt | "refactor later", "hack", "quick fix" | `dev-docs/ai/TECHNICAL_DEBT.md` |
| Test logins | "demo account", "test user" | `dev-docs/ai/TEST_ACCOUNTS.md` (passwords → `.env` / `prod-docs/credentials/`) |
| Versions, release history | "version", "release notes" | `dev-docs/ai/VERSION.md`, `dev-docs/CHANGELOG.md` |
| Commit history notes | "commit log" | `dev-docs/ai/commit-logs/` |
| Request flow, structure, database as built | "request lifecycle", "folder structure", "tables" | `dev-docs/architecture/*.md` |
| Auth, roles, permissions, audit | "login flow", "roles", "permissions" | `dev-docs/architecture/auth-and-access.md` |
| Per-module documentation | module names | `dev-docs/modules/{module}/` (split by aspect) |
| Third-party services | provider names, "integration", "webhook" | `dev-docs/integrations/{service}.md` |
| Technical decisions | "we decided", "trade-off" | `dev-docs/decisions/NNN-{slug}.md` |
| Domain knowledge (rules, glossaries, regulation summaries) | "definition", "regulation says" | `dev-docs/knowledge/{topic}.md` |
| API collections for external developers | Postman/Insomnia files | `dev-docs/postman/` |

## 3. Production docs (`prod-docs/`)

| Content | Typical signals | Target |
|---|---|---|
| Servers, topology | "server", "infrastructure" | `prod-docs/docs/architecture/overview.md` |
| Network | "firewall", "ports", "load balancer" | `prod-docs/docs/architecture/network-topology.md` |
| Component setup (web server, database, containers) | "nginx config", "compose" | `prod-docs/docs/tech-stack/{component}.md` |
| Deploy, queues, cron, backup, monitoring, security ops | "deploy steps", "supervisor", "backup", old `{apps}/docs/operations/` | prose → `prod-docs/docs/operations/{topic}.md`; config files and scripts → `{apps}/deploy/` |
| Old maintenance folders (KAK / yearly reports) | "KAK", "Laporan", "maintenance {year}" | `reports/maintenance/{YYYY}/` (layout in `deployment/maintenance/README.md`) |
| Credentials | passwords, keys, tokens | `prod-docs/credentials/` only (never repeated elsewhere) |

## 4. Reports (`reports/`)

| Content | Target |
|---|---|
| Past task / work reports | `reports/task/YYYY-MM/` |
| Maintenance records, audits | `reports/maintenance/` or `reports/audit/` (see `reports-templates/README.md`) |

## 5. Rules

1. Map by content. One source may feed several targets; adapt the format for each.
2. Nothing is lost: every piece of content lands in a target or in the report's orphan list.
3. Templates define structure; old content fills it. Do not copy old structure that conflicts with the templates.
4. Code wins over docs about what exists; if old docs contradict each other, ask the owner.
5. Unsure: mark `NEEDS CLARIFICATION: {question}` and list it in the report.
