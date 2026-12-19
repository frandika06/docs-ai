# Part M — Container and Deployment Security

> **Type:** RULE (read-only)
> **Read when:** writing Dockerfiles or compose files, building images, configuring CI/CD or deploy scripts.

## 1. Images

| Rule | Detail |
|---|---|
| Base | Official or verified images, pinned version tag (digest for production); never `latest` |
| Size | Multi-stage builds; runtime image without compilers, package managers' caches or dev dependencies |
| User | Run as a non-root user (`USER app`) |
| Secrets | Never `COPY .env` or keys into an image; never `ARG`/`ENV` with secret values. Use runtime env files, orchestrator secrets or BuildKit `--secret` for build-time needs. |
| `.dockerignore` | Excludes `.git`, `.env*`, `node_modules`, dumps, `backup/`, tests output |
| Scanning | `trivy image {image}:{tag}` before release; critical/high findings handled like dependency findings (Part E) |

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM node:22-alpine
RUN addgroup -S app && adduser -S app -G app
WORKDIR /app
COPY --from=build --chown=app:app /app/dist ./dist
COPY --from=build --chown=app:app /app/node_modules ./node_modules
USER app
CMD ["node", "dist/server.js"]
```

## 2. Runtime

- Bind internal services (database, Redis, queues, admin UIs) to an internal network or `127.0.0.1`; publish only the reverse proxy ports.
- Resource limits (memory/CPU) and restart policies set.
- Read-only root filesystem where practical; `no-new-privileges`; drop capabilities; never `privileged: true` or mounting the Docker socket into app containers.
- Named volumes for data; `docker compose down -v` and volume deletion are destructive operations (owner approval).
- On shared hosts, operate only on your own stack (`docker compose -p {app} ...`); never restart or prune other stacks (`AGENTS.md` Section 11).

## 3. Deployment

- Deploy by one of the methods in `workflow/03-release-sop.md`: `git pull` with a read-only deploy key, release artifact with checksum, or a pinned image tag.
- CI secrets are masked and scoped to the environment; production credentials are not available to pull-request builds.
- Deploy scripts live in `{apps}/deploy/` without secrets; they read from the server's `.env`.
- Production servers hold no source control credentials with write access.

## 4. Orchestration (when Kubernetes or similar is used)

- Pod Security Standards (`restricted` profile where possible), NetworkPolicies default-deny, RBAC least privilege, secrets encryption at rest, audit logging enabled.

---
Back to [Security Baseline](./README.md)
