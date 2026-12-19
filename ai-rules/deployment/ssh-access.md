# SSH Access and Server Registry — {Project Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/ssh-access.md`
> Create only when the project has at least one server the agent may connect to. If this output file does not exist, the agent MUST NOT connect to any server.
> This file governs **agent → server** access (SSH from the owner's machine). **Server → git** access is in `prod-docs/docs/operations/repository-access.md` ([rules](./git-remote.md)).
> Access level and flags are NOT set here: they live in `dev-docs/ai/PROJECT_CONFIG.md` (`SERVER_ACCESS`, `MAINTENANCE_ACTIVE`, `AUTO_SETUP_OPERATIONS`). In a server-ops workspace, this registry is `prod-docs/inventory.md` instead (see `ai-rules/server-ops/README.md`).

## 1. Current settings (copied from PROJECT_CONFIG.md for reference — PROJECT_CONFIG wins)

| Key | Value | Meaning |
|---|---|---|
| `SERVER_ACCESS` | `{none \| read-only \| maintenance}` | what the agent may do over SSH |
| `MAINTENANCE_ACTIVE` | `{true \| false}` | yearly maintenance scope active (`ai-rules/deployment/maintenance/`) |
| `AUTO_SETUP_OPERATIONS` | `{true \| false}` | agent may apply ops configs itself |

## 2. Server registry

| SSH alias | Purpose | Env | Ownership | Agent access | Network prerequisite | App path | Out-of-band access |
|---|---|---|---|---|---|---|---|
| `{acme-prod}` | {app + nginx} | production | ours | maintenance | none | `{/opt/acme-hr}` | {provider console} |
| `{acme-db}` | {database} | production | client | read-only | {VPN "{name}" connected} | — | {client IT} |
| `{acme-staging}` | {staging} | staging | ours | maintenance | {jump host `{alias}`} | `{/opt/staging/acme-hr}` | {provider console} |

Rules for this table:
- **Ownership**: `ours` / `client` / `vendor`. Anything not `ours` is **read-only** regardless of the access column, unless the owner approves a specific operation.
- **Agent access** per server is capped by `SERVER_ACCESS`; the stricter value wins.
- **Network prerequisite**: if SSH fails, check this first and ask the owner to switch it on. Do not try alternative routes or credentials.
- The SSH alias must exist in the owner's `~/.ssh/config`. Host IPs, users and key paths are in `~/.ssh/config` and `prod-docs/credentials/servers.md`, not in this table.

## 3. Directory map

| SSH alias | App dir (`{APP_DIR}`) | Shared/state dir | Logs | Backups (`{BACKUP_DIR}`) | Agent reports (`{AGENT_REPORTS_DIR}`) |
|---|---|---|---|---|---|
| `{acme-prod}` | `{/opt/acme-hr}` | `{/opt/acme-hr/shared}` | `{/opt/acme-hr/shared/logs}` | `{/srv/backup/acme-hr}` | `{/opt/reports-agent}` |

## 4. Access rules

### Allowed

| `SERVER_ACCESS` | Allowed actions |
|---|---|
| `none` | nothing; give the owner commands to run instead |
| `read-only` | status, logs, versions, disk/memory, `nginx -t`, `docker ps`, `git status`/`git describe` in the app dir, downloading backups the owner requested |
| `maintenance` | the above, plus deploys and operations per `ai-rules/deployment/README.md`, `ai-rules/workflow/03-release-sop.md` and `ai-rules/server-ops/shared-host-rules.md` |

### Always forbidden (any level)

1. Editing application code on the server. Code changes go: local repo → commit → release → deploy.
2. Changing passwords, keys, tokens or database users, unless that is the approved task.
3. Printing secret values (`cat .env`, `env`, `printenv`) — read key names only (`grep -o '^[A-Z_]*=' .env`).
4. Writing server IPs, SSH aliases or credentials into any file inside a code folder. Use "the application server" or "see prod-docs" there.
5. Destructive, firewall, SSH or fail2ban changes without approval for that operation (see `server-ops/shared-host-rules.md`).

### Before a session that changes server state

1. Confirm the network prerequisite and the current access path.
2. Check that no other agent or person is deploying on that host (ask, or check `{AGENT_REPORTS_DIR}` / `CURRENT_STATE.md`).
3. Note the safe time window: `{e.g. weekdays after 17:00 {TIMEZONE}}`.

## 5. Common commands

```bash
ssh {acme-prod} 'cd {APP_DIR} && git describe --tags 2>/dev/null || readlink current'   # running version
ssh {acme-prod} 'curl -fsS http://127.0.0.1:{port}/health'                               # health
ssh {acme-prod} 'tail -n 100 {APP_DIR}/shared/logs/{app}.log'                            # recent log
rsync -av --dry-run {acme-prod}:{APP_DIR}/shared/storage/ ./backup/storage/              # dry-run before any sync
```

## 6. Access log

Each session that changed server state is reported in `reports/task/YYYY-MM/` (and in `reports/maintenance/{YYYY}/` during maintenance). This table is an index only.

| Date | Server | Action | Report |
|---|---|---|---|
| {YYYY-MM-DD} | `{alias}` | {deploy v1.4.2} | `reports/task/{YYYY-MM}/{file}.md` |
