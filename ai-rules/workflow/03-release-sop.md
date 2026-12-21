# 03 — Release SOP

> **Type:** RULE (read-only)
> **Read when:** the owner says "release", "deploy", "merge to main", "go live", or asks for a hotfix.

A **release** = `dev` (or `hotfix/*`) → `main` → tag → deploy → verify → report. It starts only on an explicit owner command. "Continue" or "finish the task" is not a release command.

## 1. Pre-release gate

- [ ] Owner gave an explicit release command (record the wording in the report)
- [ ] Not inside a `RELEASE_FREEZE` window from `PROJECT_CONFIG.md` (exams, business hours, events). If inside: stop and ask.
- [ ] No other agent or job is deploying or migrating the same app right now
- [ ] Working tree clean, `dev` up to date
- [ ] Full test suite passes (`TEST_CMD`), lint passes, build passes
- [ ] Browser check of changed screens: zero console errors (see `testing/uat.md` Section 5)
- [ ] Security pre-merge checklist passed (`security/part-i-security-pre-merge-checklist.md`)
- [ ] No secrets or personal data in the release diff; `bash ai-rules/tools/check.sh` has no `FAIL` (no `TODO-DATA` in anything released)
- [ ] Migrations reviewed: reversible, safe for existing data (`coding-standards/10-database-standards.md`)
- [ ] `dev-docs/CHANGELOG.md` `[Unreleased]` complete; version proposed and confirmed by owner
- [ ] Versioned modules touched since the last release: module version proposed and confirmed (`modules-template/README.md`)

## 2. Release steps

1. **Backup** production database (and uploaded files if the release touches them). Record backup path and size. No backup = no release.
2. **Version and merge**: close `[Unreleased]` in `dev-docs/CHANGELOG.md` as `[X.Y.Z] — YYYY-MM-DD` (bump rules in that file), then merge and tag per `workflow/01-git-branching.md` Section 4. For each versioned module in this release, also close its `[Unreleased]` in `dev-docs/modules/{module}/CHANGELOG.md`, add the version row, and update the module registry (`version`, `released`).
3. **Push** (owner command already given).
4. **Deploy** with the method documented in `prod-docs/docs/operations/deployment.md`:
   - fetch tags and check out the release tag `v{X.Y.Z}` on the server (deploy key, read-only; `deployment/README.md` method A), or
   - release artifact (`git archive` / bundle / tarball) copied over SSH with checksum verification, or
   - container image tag rollout (`docker compose pull && up -d` for that service only).
5. **Post-deploy tasks**: migrations (`--force` only in this step), cache rebuild, queue worker restart, config reload (`nginx -t` before reload).
6. **Smoke test**: health endpoint, login, the changed features, error log tail. Record results.
7. **Report**: create `reports/task/YYYY-MM/YYYY-MM-DD-release-v{X.Y.Z}.md` (commit range, tag, backup reference, artifact checksum, SBOM file, smoke results). Update T3 docs. Tell the owner immediately when done.

## 3. Rollback

Decide within the smoke test. If production is broken:

1. Redeploy the previous tag (`git checkout v{previous}` on the server, previous artifact, or previous image tag).
2. Roll back migrations only if they are reversible and the data impact is understood; otherwise restore the backup taken in step 1 (owner approval required).
3. Revert on `main` (`git revert -m 1 {merge-hash}`), merge `main` into `dev`.
4. Write an incident note in `reports/task/YYYY-MM/` and follow `security/part-j-incident-response.md` if security-relevant.

Never use `git reset --hard` + force-push on `main` as a rollback method.

## 4. Go-live (first production release)

In addition to Sections 1–2:
- [ ] Demo/test data removed or never seeded (production seeders contain real reference data only)
- [ ] Test accounts disabled; default passwords rotated
- [ ] `APP_ENV=production`, debug off, error pages generic
- [ ] Search indexing allowed only for production (`SEARCH_INDEXING`)
- [ ] Backups scheduled and one restore tested
- [ ] Monitoring and alerting active (`operations/_templates/monitoring.md`, thresholds and alert rules in `server-ops/monitoring.md`)
- [ ] `prod-docs/` created from `ai-rules/prod-docs-templates/`

## 5. Hotfix

`hotfix/{name}` from `main` → fix + test → release steps 1–7 → merge `main` into `dev`. Keep the change minimal.

## 6. Communication

After a release, give the owner a short, non-technical summary they can forward to stakeholders (see `reports-templates/README.md`, "client message").
