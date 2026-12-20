# deployment/ — Deploy Methods, Server Access, Repository Access

> **Type:** RULE (read-only)
> **Read when:** preparing a first deployment, choosing or changing a deploy method, setting up server or repository access, rolling back, or entering a maintenance period.

The release procedure itself (gate, backup, merge, tag, deploy, smoke test, report, rollback decision) is defined once in [workflow/03-release-sop.md](../workflow/03-release-sop.md). Staging rules are in [workflow/04-staging.md](../workflow/04-staging.md). This folder covers **how** code reaches a server and how agents reach servers.

## 1. Files

| File | Type | Output |
|---|---|---|
| [ssh-access.md](./ssh-access.md) | TEMPLATE | `prod-docs/docs/operations/ssh-access.md` — server registry and agent access rules |
| [git-remote.md](./git-remote.md) | RULE | records go to `prod-docs/docs/operations/repository-access.md` ([template](../prod-docs-templates/docs/operations/repository-access.md)) |
| [edge-and-dns.md](./edge-and-dns.md) | RULE + TEMPLATE | `prod-docs/docs/operations/edge-and-dns.md` — proxy/CDN (e.g. Cloudflare), SSL Full (strict), origin protection, real IP, cache, WAF, DNS records |
| [production-readiness.md](./production-readiness.md) | TEMPLATE | `prod-docs/docs/production-readiness.md` — handover from development to operations |
| [maintenance/](./maintenance/README.md) | RULE + TEMPLATES | `reports/maintenance/{YYYY}/` — only when `MAINTENANCE_ACTIVE: true` |

Deploy and operations documentation lives in `prod-docs/` (outside git). Only deploy **material** that must ship with the code lives in the repo, in `{apps}/deploy/` (see [operations/README.md](../operations/README.md)).

## 2. Settings (in `dev-docs/ai/PROJECT_CONFIG.md`, never here)

| Key | Effect on deployment work |
|---|---|
| `SERVER_ACCESS` | `none`: agent never connects to servers. `read-only`: status/log commands only. `maintenance`: may change server state within the rules below. |
| `AUTO_SETUP_OPERATIONS` | `true`: agent may apply ops configs (supervisor, cron, nginx) itself. `false`: agent writes them, the owner applies. |
| `MAINTENANCE_ACTIVE` | `true`: the yearly maintenance scope in `reports/maintenance/{YYYY}/` is active. |
| `RELEASE_FREEZE` | windows in which no deploy may happen. |

## 3. Deploy methods

Pick one per app and environment; record it in `prod-docs/docs/operations/deployment.md` ([template](../prod-docs-templates/docs/operations/deployment.md)). Every method deploys an **annotated tag** (`v{X.Y.Z}`) from `main`, never an untagged branch head, for production.

| Method | Use when | Credentials on server |
|---|---|---|
| **A. Git pull (deploy key)** | server can reach the git host; simple single-server apps | read-only deploy key for that one repo |
| **B. Release artifact** | server must not hold git credentials, has no outbound access to the git host, or policy forbids source checkouts | none for git |
| **C. Container image tag** | app runs in containers built by CI or locally | read-only registry pull token (if registry is private) |

### A. Git pull with a read-only deploy key

```bash
ssh {server} 'cd {APP_DIR} && git status --porcelain'        # must be empty — never edit code on the server
ssh {server} 'cd {APP_DIR} && git fetch --tags origin && git checkout --quiet v{X.Y.Z}'
# then post-deploy tasks (workflow/03 step 5)
```

- Deploy key: per repo, **read-only** (do not tick "allow write access"), no passphrase only if the key file is mode 600 and owned by the deploy user. Setup in [git-remote.md](./git-remote.md).
- The server checks out tags (detached HEAD), not `git pull` on a moving branch, so the running version is always identifiable (`git describe --tags`).

### B. Release artifact (no git credentials on the server)

```bash
# local, inside {apps}
git archive --format=tar.gz --prefix={app}-v{X.Y.Z}/ -o ../.artifacts/{app}-v{X.Y.Z}.tar.gz v{X.Y.Z}
#   alternatives: git bundle create {app}-v{X.Y.Z}.bundle v{X.Y.Z}  |  built tarball incl. compiled assets/vendor
cd ../.artifacts && sha256sum {app}-v{X.Y.Z}.tar.gz > {app}-v{X.Y.Z}.tar.gz.sha256     # macOS: shasum -a 256

scp {app}-v{X.Y.Z}.tar.gz {app}-v{X.Y.Z}.tar.gz.sha256 {server}:{APP_DIR}/incoming/
ssh {server} 'cd {APP_DIR}/incoming && sha256sum -c {app}-v{X.Y.Z}.tar.gz.sha256'   # MUST pass before unpacking
ssh {server} 'mkdir -p {APP_DIR}/releases/v{X.Y.Z} && tar -xzf {APP_DIR}/incoming/{app}-v{X.Y.Z}.tar.gz -C {APP_DIR}/releases/v{X.Y.Z} --strip-components=1'
# link shared state, build, then switch atomically:
ssh {server} 'ln -sfn {APP_DIR}/releases/v{X.Y.Z} {APP_DIR}/current'
```

Recommended layout:

```
{APP_DIR}/
├── current -> releases/v{X.Y.Z}
├── releases/v{X.Y.Z}/   releases/v{previous}/      <- keep at least the last 3
├── shared/              <- .env, storage/uploads, logs (symlinked into each release)
└── incoming/            <- uploaded artifacts + .sha256
```

### C. Container image tag

```bash
# image tagged with the version (and optionally the commit): registry.example.com/{app}:v{X.Y.Z}
ssh {server} 'cd {APP_DIR} && grep APP_IMAGE_TAG .env'          # compose uses image: …/{app}:${APP_IMAGE_TAG}
# set APP_IMAGE_TAG=v{X.Y.Z} (owner-approved .env edit), then:
ssh {server} 'cd {APP_DIR} && docker compose config -q && docker compose pull {service} && docker compose up -d {service}'
```

- Never deploy `:latest` to production. Keep previous image tags on the host until the next release is verified (no `docker image prune -a`).
- Touch only the services of this app's compose project (`-p {project}` if needed). See [server-ops/shared-host-rules.md](../server-ops/shared-host-rules.md).

## 4. Health endpoint (required)

Every deployable app MUST expose a health endpoint used by the smoke test, the uptime monitor and the container healthcheck. Specification: [operations/_templates/health-check.md](../operations/_templates/health-check.md). Minimum: `GET /health` → `200` with `{"status":"ok","version":"v{X.Y.Z}"}`, no auth, no secrets, no stack traces.

After every deploy, confirm the reported version equals the tag you deployed.

## 5. Rollback

Rollback = redeploy the **previous known-good version** with the same method:

| Method | Rollback |
|---|---|
| A. Git pull | `git checkout --quiet v{previous}` + post-deploy tasks |
| B. Artifact | `ln -sfn {APP_DIR}/releases/v{previous} {APP_DIR}/current` + reload services |
| C. Image | set `APP_IMAGE_TAG=v{previous}`, `docker compose up -d {service}` |

Database rollback, reverting `main` and reporting: [workflow/03-release-sop.md](../workflow/03-release-sop.md) Section 3.

You MUST NOT roll back with `git reset --hard` followed by a force-push, and MUST NOT edit code on the server to "hotfix" production.

## 6. Migrating from manual uploads (SFTP / drag-and-drop)

1. Backup the current app directory and database (owner approval, `{BACKUP_DIR}`).
2. Diff the server copy against the repo tag that should match (`diff -r` or `git status` in a temporary clone). Commit any server-only changes into the repo **first**, through the normal workflow.
3. Choose method A, B or C; deploy the tag into a **new** directory; move `.env` and uploads into `shared/`.
4. Switch the vhost/symlink, smoke test, keep the old directory until the next successful release.
5. Document in `prod-docs/docs/operations/deployment.md`; report.
