# Deployment — {App Name} on {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/deployment.md`
> How this app is deployed and rolled back **on this server**. Method rules: `ai-rules/deployment/README.md`. Release procedure (gate, backup, merge, tag, smoke test, report): `ai-rules/workflow/03-release-sop.md`. This file records the concrete commands and paths.

## 1. Summary

| Item | Value |
|---|---|
| Method | {A: git tag checkout with read-only deploy key / B: release artifact + SHA-256 / C: container image tag} |
| Source | {repo `owner/repo`, tags `v*` on `main` / artifact built locally / registry `{registry}/{app}`} |
| Target | `{APP_DIR}` |
| Who may deploy | owner, or agent on the owner's explicit command |
| Freeze windows | `RELEASE_FREEZE` in `PROJECT_CONFIG.md`: {…} |
| Downtime | {none (symlink/rolling) / brief (container recreate ~5 s)} |
| Automatic deploys | {none / CI on tag push — describe} |
| Current version | v{X.Y.Z} (deployed {YYYY-MM-DD}) |

## 2. Layout on the server

```
{APP_DIR}/
├── current -> releases/v{X.Y.Z}      (method B)   |  git checkout at tag (A)  |  docker-compose.yml + .env (C)
├── releases/                          keep last 3
├── shared/.env  shared/storage/  shared/logs/
└── incoming/                          artifacts + .sha256 (B)
```

## 3. Deploy commands

```bash
# 0. pre-checks
ssh {server} 'cd {APP_DIR} && {git describe --tags | readlink current | grep APP_IMAGE_TAG .env}'   # current version
ssh {server} 'df -h {APP_DIR}; docker ps --filter name={app}'
# 1. backup — per operations/backup.md (required before production deploy)
# 2. ship the version — method {A/B/C}:
{commands from ai-rules/deployment/README.md Section 3, with this server's paths}
# 3. post-deploy tasks
{php artisan migrate --force; php artisan optimize; php artisan queue:restart}
{nginx -t && systemctl reload nginx   # only if the vhost changed}
# 4. smoke test
{APP_DIR}/current/deploy/scripts/healthcheck.sh https://{domain} v{X.Y.Z}
```

## 4. Rollback

| Step | Command |
|---|---|
| Identify previous version | `{ls {APP_DIR}/releases / git tag --sort=-v:refname \| head -3 / previous APP_IMAGE_TAG}` |
| Switch back | `{ln -sfn {APP_DIR}/releases/v{prev} {APP_DIR}/current / git checkout --quiet v{prev} / APP_IMAGE_TAG=v{prev} + docker compose up -d {service}}` |
| Post-deploy tasks | caches, workers restart |
| Database | only if migrations are reversible and understood; else restore the pre-deploy backup (owner approval) |
| Verify | health endpoint shows `v{prev}` |

Never `git reset --hard` + force-push, never edit code on the server.

## 5. Checklist

- [ ] Explicit release command from owner; not in a freeze window
- [ ] Nobody else deploying on this host
- [ ] Backup taken (path + size recorded)
- [ ] Version shipped and verified (checksum for B, tag for A, image digest for C)
- [ ] Post-deploy tasks done; workers restarted
- [ ] Health endpoint shows new version; login + changed features OK; error log clean
- [ ] Other apps on the host still healthy
- [ ] Report written; `changelog.md` line added

## 6. History

| Date | Version | Method | By | Result | Report |
|---|---|---|---|---|---|
| {YYYY-MM-DD} | v{X.Y.Z} | {B} | {name} | ok / rolled back | `{path}` |

---
Last updated: {YYYY-MM-DD}
