# 09 — Stack Upgrade (Framework, Runtime, Database)

> **Type:** RULE (read-only)
> **Read when:** the owner asks to upgrade a framework, language runtime, database engine, major library or build tool in place (e.g. Laravel 10 → 12, Next.js 14 → 15, PHP 8.1 → 8.4, Node 18 → 22, MySQL 5.7 → 8.0); a component is end-of-life; a maintenance scope contains an upgrade.

An upgrade keeps the application and its behaviour; only the platform underneath changes. It is not a revamp (rewrite, `revamp-templates/`) and not a patch update (patch and minor dependency bumps are class S in `workflow/07-planning-gate.md`). Agents break upgrades by changing everything at once, skipping breaking changes and leaving no way back. This file prevents that.

## 1. Rules

1. **Plan first.** A major upgrade is class **L** (`workflow/07-planning-gate.md`): plan in `planning/features/YYYY-MM-DD-upgrade-{component}.md` and wait for approval. A single minor version with no breaking changes listed in the official notes is class M.
2. **One major version per step.** 10 → 11 → 12, never 10 → 12 in one jump, unless the official upgrade guide explicitly supports skipping. Each step ends green before the next starts.
3. **Official sources only.** Read the official upgrade guide and release notes for every version crossed. Record the links in the plan. Never rely on memory of an API; verify each package and version exists before installing (`security/part-e-code-security-standards.md`).
4. **Behaviour stays the same.** No new features, refactors or style changes in the same branch. Needed refactors go to `TECHNICAL_DEBT.md` or a separate task.
5. **Upgrade, not replace.** Do not swap a library for a different one, change the database engine (e.g. MySQL → PostgreSQL) or change the architecture as part of an upgrade. That is a separate L task or a revamp.
6. **Lockfiles are committed** with every step. Never delete a lockfile to "fix" a resolution error.
7. **Production last.** Development → staging (`workflow/04-staging.md`) → production through `workflow/03-release-sop.md`. Database engine upgrades follow `server-ops/` and need a tested restore first.

## 2. Plan contents

| Section | Content |
|---|---|
| Inventory | current → target version for each component (framework, runtime, database, key packages, build tools); end-of-life dates |
| Path | the version steps (Rule 2) and the official guide link for each |
| Breaking changes | every item from the guides that touches this codebase, with the affected files; items that do not apply are listed as "not used" |
| Dependencies | packages that block the target version: upgrade, replace (separate approval) or drop |
| Baseline | how behaviour is proven unchanged: test suite, smoke list of critical flows, screens for the browser check |
| Rollback | per step: git tag or commit to return to, database backup, and whether migrations are reversible |
| Server impact | runtime or extension changes on servers, config changes, downtime estimate |

## 3. Steps

1. **Backup and baseline.** Back up the database. Run the full test suite (`TEST_CMD`) and record the result as the baseline. If tests are missing for critical flows, write them first (`testing/qa-gate.md`) so the upgrade has something to prove against. Tag or note the starting commit.
2. **Branch.** Work on `dev` (or `upgrade/{component}-{version}` when `BRANCH_POLICY` allows). Never upgrade on `main`.
3. **Per step:** bump the version → apply the breaking changes from the guide → update config files the guide lists → run the official upgrade tool if one exists, then review its diff → install → build → tests → fix → commit. One commit per step: `chore(deps): upgrade {component} {from} → {to}`.
4. **Deprecations.** Fix deprecation warnings introduced by the step, or log them in `TECHNICAL_DEBT.md` with the version that removes them.
5. **Verify** after the last step: full test suite equals or beats the baseline, build passes, browser check of the critical screens has zero console errors (`testing/uat.md` Section 5), dependency audit has no new high or critical findings.
6. **Staging** soak before production when the project has staging.
7. **Release** only on the owner's command (`workflow/03-release-sop.md`). Production database engine upgrades: restore test first, maintenance window agreed, `prod-docs/` updated.

If a step cannot reach green, stop, revert to the last green step and report as `BLOCKED` with the cause. Do not stack the next step on a broken one.

## 4. Documentation and report

- `dev-docs/CHANGELOG.md`: one `Changed` entry per component with from → to.
- `dev-docs/ai/PROJECT_CONTEXT.md` and `CODING_RULES.md`: update the stack versions and any API or convention that changed.
- `prod-docs/`: runtime, extension and config changes on the servers.
- Task report (`reports-templates/task-report-template.md`): versions before → after, steps taken, breaking changes applied, baseline vs final test results, deprecations left, rollback point. In a maintenance contract it is also the evidence for that scope report (`deployment/maintenance/`).
