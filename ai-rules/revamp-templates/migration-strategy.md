# Migration Strategy — {Legacy} → {New System}

> **Type:** TEMPLATE → output: `revamp/migration-strategy.md`
> How users move from the legacy system to the new one with minimal disruption. Based on `gap-analysis.md`. Cutover is a release: it follows `workflow/03-release-sop.md` and happens only on the owner's explicit command, outside `RELEASE_FREEZE` windows.

## 1. Approach

| Approach | Description | Chosen |
|---|---|---|
| Big bang | switch everything at once | |
| Phased | module by module | |
| Parallel run | both systems live; users move in groups | |
| Strangler | new system takes over routes one by one | |

Chosen: {…}. Why: {…}. Approved by owner on {YYYY-MM-DD}.

## 2. Phases

| Phase | Work | Exit criteria |
|---|---|---|
| 0 Preparation | audit, gap analysis, planning, repo + staging setup | docs approved |
| 1 Foundation | auth, roles, audit, layout, deploy pipeline | staging live |
| 2 Core modules | {modules} + data migration scripts | UAT sign-off per module |
| 3 Remaining modules | {…} | UAT sign-off |
| 4 Cutover | final data migration, redirects, legacy read-only | smoke tests pass |
| 5 Decommission | archive legacy code and data, shut down | owner approval |

## 3. Cutover checklist

- [ ] Owner gave the cutover command; date communicated to users
- [ ] Legacy system set read-only; final backup taken (`backup/db/…`), size recorded
- [ ] Final data migration run; verification queries pass (`data-migration.md` Section 6)
- [ ] DNS / proxy switched; legacy URLs redirect
- [ ] Users informed how to sign in (password reset or SSO)
- [ ] Smoke test: login per role, key workflows, error logs
- [ ] Monitoring watched for {24 h}

## 4. Rollback

| Step | Action | Time |
|---|---|---|
| 1 | switch DNS / proxy back to legacy | {…} |
| 2 | re-enable writes on legacy | {…} |
| 3 | reconcile data entered in the new system during the window | {…} |

Rollback triggers: {e.g. users cannot sign in, data corruption detected, error rate above {x}%}.

## 5. Communication and training

| Audience | Message | When | Channel |
|---|---|---|---|
| {all users} | {…} | {…} | {…} |

## 6. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Data loss during migration | Med | Critical | backup before every run; repeatable scripts |
| Users confused by new UI | High | Med | training, guide, transition period |
| Legacy crashes before cutover | Low | High | read-only mode, daily backups |
