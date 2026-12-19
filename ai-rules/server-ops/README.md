# server-ops/ — Server Management Workspace

> **Type:** RULE (read-only)
> **Read when:** `PROJECT_TYPE: server-ops`, or any task that touches a server (onboarding, patching, backup, monitoring, incident) from a workspace that has no code folder.

A **server-ops workspace** is a project dedicated to running servers, not to building an application. It has no code repository. Its outputs are server documentation (`prod-docs/`) and reports (`reports/`).

Application projects that own their server MAY follow the same rules for that server; a dedicated workspace is RECOMMENDED as soon as one host runs several apps or belongs to someone else.

## 1. Files in this folder

| File | Read when |
|---|---|
| [shared-host-rules.md](./shared-host-rules.md) | before any command on a host that runs more than one app, or that you did not set up |
| [hardening-baseline.md](./hardening-baseline.md) | onboarding a server, periodic review, after an incident |
| [backup-strategy.md](./backup-strategy.md) | designing, checking or restoring backups; decommissioning an app |
| [monitoring.md](./monitoring.md) | setting up uptime/resource/certificate monitoring and alerts |
| [cve-response.md](./cve-response.md) | a security advisory (CVE) arrives that may affect servers or apps |
| [incident-and-reports.md](./incident-and-reports.md) | something is down or wrong; writing any server report |

Related: [prod-docs-templates/](../prod-docs-templates/README.md) (documentation set per server), [deployment/ssh-access.md](../deployment/ssh-access.md) (access rules and server registry), [workflow/03-release-sop.md](../workflow/03-release-sop.md) (app releases).

## 2. Workspace structure

```
{workspace-root}/                 <- NOT a git repo; PROJECT_TYPE: server-ops
├── AGENTS.md  CLAUDE.md  README.md  .gitignore   (from project-root-templates/)
├── ai-rules/                     <- read-only
├── dev-docs/ai/                  <- PROJECT_CONFIG.md, STANDING_RULES.md, CURRENT_STATE.md, TASKS.md
├── prod-docs/
│   ├── inventory.md              <- the server inventory (Section 3)
│   ├── credentials/              <- the ONLY place for secrets; never copied to a server
│   ├── shared/                   <- fleet-wide docs: backup-plan.md, monitoring.md, hardening-status.md
│   └── servers/{server}/         <- one folder per server, created from prod-docs-templates/
│       ├── AGENTS.md             <- host-level agent file (copied to {HOST_AGENTS_FILE} on the server)
│       ├── docs/                 <- architecture/, operations/, tech-stack/, troubleshooting.md, changelog.md
│       └── apps/{app}.md         <- one page per app on that host (path, stack, owner, ports, backup)
├── reports/
│   ├── task/YYYY-MM/             <- every task and incident report (field `server:` instead of `repo:`)
│   └── monitoring/               <- monthly evidence per server/provider (see monitoring.md)
├── referensi-data/               <- owner's input (provider contracts, advisories, old notes) — read-only
├── backup/                       <- local copies of server backups (see backup-strategy.md)
└── .artifacts/                   <- command captures, screenshots
```

`{server}` is the SSH config alias used in `prod-docs/inventory.md` (e.g. `acme-prod-1`). Never use IP addresses as folder names.

Server notes found in application projects (deploy notes, IPs, nginx snippets) SHOULD be moved into this workspace and replaced there by a link, so each server has one source of truth.

## 3. Inventory (`prod-docs/inventory.md`)

The inventory is the list of servers an agent is allowed to know about. A server that is not listed MUST NOT be accessed.

| Server (SSH alias) | Role | Env | Provider | Ownership | Agent access | Network prerequisite | Apps | OS | Docs |
|---|---|---|---|---|---|---|---|---|---|
| `{acme-prod-1}` | app host | production | {cloud / on-prem} | ours | maintenance | none | `{app-a}`, `{app-b}` | {Ubuntu 24.04} | `servers/acme-prod-1/` |
| `{client-db-1}` | database | production | client data centre | client | read-only | VPN `{name}` must be connected | — | {…} | `servers/client-db-1/` |
| `{vendor-gw-1}` | gateway | production | vendor | vendor | read-only | jump host `{alias}` | — | {…} | `servers/vendor-gw-1/` |

Column rules:
- **Ownership** `ours` / `client` / `vendor`. Anything other than `ours` is **read-only** for agents, whatever `Agent access` says, unless the owner approves a specific operation in writing.
- **Agent access** `none` / `read-only` / `maintenance`. Capped by `SERVER_ACCESS` in `dev-docs/ai/PROJECT_CONFIG.md`: the stricter value wins.
- **Network prerequisite**: what must be on before `ssh` works (VPN, mesh VPN client, jump host, office network, IP allow-list). If the connection fails, check this first and ask the owner to enable it. Do not try other routes.
- IP addresses, usernames and key paths live in `~/.ssh/config` and `prod-docs/credentials/`, not in this table.

## 4. Onboarding a server (read-only first)

1. **Register** — add the row to `inventory.md` with `Agent access: read-only`, ownership and network prerequisite filled. Create `prod-docs/servers/{server}/` from `prod-docs-templates/`.
2. **Connect** — confirm the network prerequisite, then `ssh {server} 'hostname; whoami'`. Record the access path (direct, VPN, jump host) in the server's `AGENTS.md`.
3. **Discover (read-only commands only)**

   ```bash
   ssh {server} 'hostnamectl; uptime; df -h; free -h'
   ssh {server} 'ss -tlnp 2>/dev/null || sudo -n ss -tlnp'
   ssh {server} 'systemctl list-units --type=service --state=running --no-pager'
   ssh {server} 'docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"; docker compose ls'
   ssh {server} 'ls /etc/nginx/sites-enabled /etc/nginx/conf.d 2>/dev/null; crontab -l; ls /etc/cron.d'
   ssh {server} 'sudo -n ufw status verbose; sudo -n fail2ban-client status' 2>/dev/null
   ```

   Do not install, restart, edit or clean anything during discovery.
4. **Document** — fill `servers/{server}/docs/architecture/overview.md`, one `apps/{app}.md` per app (path, stack, compose project, ports, domain, owner, backup), and a first pass of `hardening-baseline.md` status in `prod-docs/shared/hardening-status.md`.
5. **Report** — `reports/task/YYYY-MM/YYYY-MM-DD-onboard-{server}.md`: what runs, risks found, recommended next steps (numbered).
6. **Promote** — only the owner changes `Agent access` to `maintenance`, and only for servers with ownership `ours` (or written approval).

## 5. Rules that always apply

- Read [shared-host-rules.md](./shared-host-rules.md) before the first write command on any host.
- Every change: backup → change → verify → document → report ([incident-and-reports.md](./incident-and-reports.md)).
- Approval is per operation, not per session. "Fix the server" does not authorise firewall, SSH or data-deleting changes.
- Secrets: never printed, never written outside `prod-docs/credentials/` and the server's own `.env` / secret store.
- Several agents may manage the same fleet. Check `dev-docs/ai/CURRENT_STATE.md` and the server's agent reports for work in progress before acting.
