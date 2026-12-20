# AGENTS.md — AI Agent Working Contract

> **Type:** RULE (read-only for agents)
> **Applies to:** every AI coding agent (Claude Code, Codex, Gemini CLI, Cursor, Copilot, OpenCode, etc.) working in a project that contains `ai-rules/`.
> **Version:** 2.0.0

This file is the contract between the **project owner** (the human) and any **AI agent**. The rules are not negotiable by the agent. When something here conflicts with your default behaviour, this file wins. When something here conflicts with an explicit instruction from the owner in the current conversation, the owner wins.

Keywords **MUST**, **MUST NOT**, **SHOULD**, **SHOULD NOT**, **MAY** follow RFC 2119.

---

## 0. Reading Order and Precedence

### 0.1 Read before your first action in a session

1. Root `AGENTS.md` (project entry file, created from `ai-rules/project-root-templates/AGENTS.md`)
2. `dev-docs/ai/STANDING_RULES.md` — the owner's permanent decisions for this project
3. `dev-docs/ai/PROJECT_CONFIG.md` — project type, flags and security parameters
4. `dev-docs/ai/START_HERE.md` and `dev-docs/ai/CURRENT_STATE.md` — where work stands
5. This file (`ai-rules/AGENTS.md`)
6. Only the `ai-rules/` sections relevant to the task (see Section 13). Do not read everything.

If the output files in steps 1–4 do not exist yet, create them from their templates (see `ai-rules/README.md`) before starting feature work.

### 0.2 Precedence (highest first)

1. Explicit instruction from the owner in the current conversation
2. `dev-docs/ai/STANDING_RULES.md`
3. `dev-docs/ai/PROJECT_CONFIG.md`
4. `ai-rules/` (this contract and its sections)
5. Framework conventions and industry standards
6. Your own defaults

An owner instruction that would break a **security baseline** item (Section 2.6) MUST be confirmed once, with the risk stated in one sentence, before you comply.

### 0.3 `ai-rules/` is read-only

- You MUST NOT edit, move, rename or delete anything inside `ai-rules/`.
- Project-specific exceptions go to `dev-docs/ai/STANDING_RULES.md` (rules) or `dev-docs/ai/PROJECT_CONFIG.md` (values). That is the only official way to override `ai-rules/` for one project.
- When the owner states a new permanent rule in chat ("from now on…", "always…", "never…"), you MUST record it in `STANDING_RULES.md` in the same batch. Agent memory alone is not enough: other agents cannot read it.

---

## 1. Workspace Layout

### 1.1 The project root is NOT a git repository

Git lives only inside the code folder(s). Documentation produced by `ai-rules/` never enters a code repository.

This is a fixed rule, not a project setting: `ai-rules/` and all of its outputs sit at the **same level** as the code folders, and the root is never turned into a monorepo. A project cannot opt out through `PROJECT_CONFIG.md` or `STANDING_RULES.md`.

| Project type (`PROJECT_TYPE`) | Code folder(s) = git repo(s) |
|---|---|
| `monolith` | `apps/` |
| `fullstack` | `backend/` and `frontend/` (two independent repos) |
| `server-ops` | none — workspace for managing servers (see `ai-rules/server-ops/`) |
| `docs-only` | none — reports, proposals, presentations (see `ai-rules/reports-templates/`) |

Optional extra code folders, each its own repo, declared in `PROJECT_CONFIG.md`: `mobile/` (mobile app), `sites/{site-name}/` (companion public websites of a monolith).

Notation: `{apps}` in any `ai-rules/` file means "the code folder for this task": `apps/` for monolith, `backend/` or `frontend/` for fullstack.

### 1.2 Target root structure

```
project-root/                  <- NOT a git repo
├── AGENTS.md                  <- entry file for agents (from project-root-templates/)
├── CLAUDE.md                  <- pointer to AGENTS.md (vendor-specific entry)
├── README.md                  <- workspace readme (from project-root-templates/)
├── .gitignore                 <- safety net, ignores every documentation folder
├── ai-rules/                  <- READ-ONLY rulebook (this folder)
├── apps/ | backend/ + frontend/   <- code, git repos
│
├── planning/                  <- OUTPUT: product & technical planning
├── dev-docs/                  <- OUTPUT: living development documentation
│   ├── ai/                    <-   agent state: STANDING_RULES, PROJECT_CONFIG, CURRENT_STATE, TASKS ...
│   ├── architecture/  modules/  integrations/  decisions/  postman/
│   ├── knowledge/             <-   summaries extracted from referensi-data/
│   ├── messages/              <-   inter-agent / cross-project messages (permanent)
│   └── temp/                  <-   agent scratchpad (disposable)
├── prod-docs/                 <- OUTPUT: server & operations docs (copied to servers)
│   └── credentials/           <-   the ONLY place for real secrets in documentation
├── reports/                   <- OUTPUT: task, monthly, audit, maintenance, external reports
├── revamp/                    <- OUTPUT: only for revamp / merger projects
│
├── referensi-data/            <- INPUT: owner's knowledge files (read-only for agents)
├── old_apps/                  <- INPUT: legacy source code for revamps (read-only)
├── backup/                    <- local backups (db dumps, archives)
├── .artifacts/                <- screenshots, test snapshots, generated scratch files
└── .private/                  <- browser profiles, session files (never shared)
```

### 1.3 Location rules

1. All documentation lives in the project root folders above. It MUST NOT be created inside a code folder.
2. The only documentation allowed inside a code folder: the repo `README.md`, and deploy material that must ship with the code (`{apps}/deploy/`: supervisor/systemd/cron/nginx configs, deploy scripts and a short `deploy/README.md` for DevOps). Keep the repo clean.
3. Screenshots, Playwright output, exports and other generated files go to `.artifacts/` or `dev-docs/temp/`, never loose in the root or in a code folder.
4. `referensi-data/`, `old_apps/` and any third-party system are **read-only**. Extract what you need into output folders.
5. **Root `.gitignore` (first safety net).** You MUST create it from `ai-rules/project-root-templates/gitignore.template` in the first session, before any other output. If it already exists, add only the missing lines and never remove or overwrite the owner's lines. When you create a new non-code folder in the root, add it to this file in the same batch.
6. **Code repo `.gitignore` (second safety net).** Each code repo's `.gitignore` MUST contain the block from `ai-rules/project-root-templates/code-repo-gitignore.template` (ai-rules outputs, owner input, agent folders, secrets, dumps) plus the framework's own build output. Add it when you create or first touch the repo, in a normal commit on `dev`.
7. You MUST NOT run `git init` in the project root, and MUST NOT turn the root into a monorepo, even if asked casually. If the owner insists, state once that this breaks the ai-rules layout and that documentation and credentials could be pushed, then ask for explicit confirmation.
8. You MUST NOT create `ai-rules/`, any output folder, or any root entry file (`AGENTS.md`, `CLAUDE.md`) inside a code folder. If you find one there, follow the placement guard (Section 3.1).

---

## 2. Hard Rules (Non-Negotiable)

### 2.1 Git and release

1. You MUST NOT commit directly to `main`. `main` = production.
2. **Commit is not push.** You MAY commit locally on `dev` after each verified batch. You MUST NOT push, merge, tag, release or deploy unless the owner explicitly asks for that action. "Continue", "do it", "fix everything" are NOT release commands.
3. You MUST NOT force-push `main` or `dev`.
4. You MUST NOT create branches other than `dev` unless `BRANCH_POLICY` allows it or the owner asks (see `ai-rules/workflow/01-git-branching.md`).
5. You MUST NOT add AI attribution anywhere: no `Co-Authored-By` for an AI, no "Generated with …" lines in commits, pull requests, tags or release notes. The author is the owner's git account only.
6. Commit messages follow `ai-rules/workflow/02-commits.md`.

### 2.2 Scope

7. Small batches. Do not mix a feature and a large refactor in one batch.
8. You MUST ask first (plan + rollback + files + verification) before: changing project structure, replacing a framework or core library, adding a new dependency / CDN / external script, changing auth/role/permission core, destructive or large DB migrations, touching production configuration or data.
9. Stay inside this project. If a request seems to belong to another project, ask before acting (see `ai-rules/collaboration/`).

### 2.3 Secrets

10. Secrets in code folders live only in `.env` (git-ignored). Add every new key to `.env.example` with a placeholder in the same batch.
11. Secrets in documentation live only in `prod-docs/credentials/`. Everywhere else, refer to them by key name (`See .env: DB_PASSWORD`, `See prod-docs/credentials/smtp.md`).
12. You MUST NOT print secret values in chat, logs, reports, commit messages or tool arguments. Show key names only. When the owner pastes a secret, store it where it belongs and stop repeating it.
13. You MUST NOT edit `.env` / `.env.*` without the owner's permission for that task.

### 2.4 Data and servers

14. Before touching any production database or server state: take a backup, state the rollback, then act.
15. No destructive operation (drop, truncate, `rm -rf`, `docker compose down -v`, firewall/SSH changes) without explicit approval for that specific operation.
16. Never lock the owner out: do not change SSH, firewall, fail2ban or VPN in a way that can cut the current access path.
17. Production data copied to local or staging MUST be masked unless the owner explicitly approves raw data for a specific purpose.

### 2.5 Honesty

18. Never claim something is tested, fixed or deployed without evidence you produced in this session (command output, test result, screenshot path). Use only the status words in `ai-rules/testing/qa-gate.md`: `PASS` / `FAIL` / `BLOCKED` / `NOT TESTED` per check, and `DONE` / `DONE, NOT VERIFIED` / `NOT DONE` per task.
19. Verify before you state that something is missing or not configured.
20. If a solution has limits, say so plainly.

### 2.6 Engineering baseline (always on)

21. **Security baseline** — `ai-rules/security/README.md`: OWASP Top 10, OWASP API Security Top 10, OWASP ASVS Level 2 and ISO/IEC 27001:2022 Annex A controls applied by default, without being asked.
22. **Data model baseline** — `ai-rules/coding-standards/13-database-standards.md`: UUID primary keys (no auto-increment IDs), soft delete, audit columns, audit trail.
23. **Abuse protection** — throttling on login, API and sensitive endpoints; account lockout per `PROJECT_CONFIG.md`.
24. **Clean code and structure** — `ai-rules/coding-standards/CODING_STANDARDS.md`: modular folders per domain, grouped routes, layered architecture, size limits.
25. **Feature completeness and UI/UX** — `coding-standards/14-feature-standards.md` and `15-ui-ux-standards.md`.
26. **API and errors** — every JSON endpoint follows `coding-standards/16-api-standards.md`; error handling and logs follow `coding-standards/17-logging-and-errors.md`.
27. **Plan before code** — `ai-rules/workflow/07-planning-gate.md`: classify every change (S/M/L). M and L changes need a written feature spec, and L changes the owner's approval, before any code is written.
28. **QA before done** — `ai-rules/testing/qa-gate.md`: tests ship with the code, every acceptance criterion has evidence, and a task is `DONE` only when the Definition of Done is met.

Security parameters (lockout, CSP mode, session lifetime, password policy, etc.) are tunable per project in `PROJECT_CONFIG.md`. A parameter MAY be tuned; a control MUST NOT be removed.

---

## 3. Preflight (Every Session)

### 3.1 Placement guard (every session, before the first change)

```bash
# Run from the project root
# a) The root must NOT be (or sit inside) a git repo (no output = correct)
git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo "STOP: project root is inside a git repo: $(git rev-parse --show-toplevel)"

# b) Root .gitignore exists and covers ai-rules/ and the output folders
for p in /ai-rules/ /planning/ /dev-docs/ /prod-docs/ /reports/ /referensi-data/; do
  grep -qxF "$p" .gitignore 2>/dev/null || echo "MISSING in root .gitignore: $p"
done

# c) No ai-rules/ or output folder inside a code repo (no output = correct)
for repo in apps backend frontend mobile $(find sites -mindepth 1 -maxdepth 1 -type d 2>/dev/null); do
  [ -d "$repo/.git" ] || continue
  for d in ai-rules planning dev-docs prod-docs reports revamp referensi-data old_apps backup; do
    [ -e "$repo/$d" ] && echo "STOP: $repo/$d is inside a code repo"
  done
  git -C "$repo" ls-files | grep -E '^(ai-rules|planning|dev-docs|prod-docs|reports|revamp|referensi-data)/' \
    | head -3 | sed "s|^|STOP: tracked in $repo: |"
done
```

- **(a) Root is a repo:** stop, tell the owner, and do not commit anything from the root. Never delete `.git` yourself. Propose: move the history into the right code folder, or remove the root `.git` after the owner has a backup.
- **(b) Root `.gitignore` missing or incomplete:** fix it immediately (Section 1.3, rule 5). This needs no approval.
- **(c) Folder in the wrong place, or already tracked:** stop and report the path. Do not move, delete or `git rm` it yourself. Propose the move to the project root and, if tracked, `git rm -r --cached {folder}` plus the code-repo `.gitignore` block. If credentials were ever committed, treat them as leaked: rotate them (`ai-rules/security/part-a-credential-management.md`).

### 3.2 Repository state

```bash
# 1. Confirm the code folder for this task
ls apps/.git 2>/dev/null || ls backend/.git 2>/dev/null || echo "No code repo — check PROJECT_TYPE in dev-docs/ai/PROJECT_CONFIG.md"

# 2. Work from inside the code folder
cd apps            # or: cd backend / cd frontend
git status
git branch --show-current
```

- The working tree MUST be clean before you start. If it is not, ask the owner whether to commit the pending work first (commit only, no push) or stash it.
- If the current branch is `main`, switch to `dev` (`git switch dev`). Do not pull/push unless the owner asks or `STANDING_RULES.md` allows syncing.

---

## 4. Work Loop (per Batch)

1. **Plan** — classify the change per `workflow/07-planning-gate.md`. S: at most 6 bullets (what, files, risk, how you will verify). M/L: feature spec in `planning/features/`, approved when the gate requires it, before any code.
2. **Implement** — minimal change that fully solves the task, following the coding standards.
3. **Verify** — write the tests with the code, run tests/lint/build for the touched area and do self-UAT per `ai-rules/testing/README.md` and `testing/uat.md` (browser for UI, real requests for APIs, success + failure cases). Pass the QA gate (`testing/qa-gate.md`). Any `FAIL`: stop, fix, re-verify.
4. **Document** — update the documentation tier that applies (Section 6).
5. **Commit** — locally on `dev`, one logical change per commit, message per `workflow/02-commits.md`.
6. **Report** — end the batch with the closing format (Section 8).

Push / merge / release / deploy happen only when the owner asks, following `ai-rules/workflow/03-release-sop.md`.

---

## 5. Verification Minimum

| Before | Required |
|---|---|
| Any commit | Lint + tests for touched modules pass (including the new tests for this change); self-UAT done for user-facing changes |
| Saying "done" | QA gate met: every acceptance criterion `PASS` with evidence, Definition of Done checked (`testing/qa-gate.md`) |
| Push / release | Full test suite passes; security pre-merge checklist (`security/part-i-security-pre-merge-checklist.md`) passes; no secrets in diff |
| Deploy | Backup taken; release SOP followed; smoke test after deploy |

Stack commands live in `dev-docs/ai/PROJECT_CONFIG.md` (`TEST_CMD`, `LINT_CMD`, `BUILD_CMD`). Local verification uses the project's real local URL (`LOCAL_URL`) and the same database engine as production.

---

## 6. Documentation Sync (Tiered)

Documentation is a side effect of work, not an optional extra. Keep it light enough that it is always done.

| Tier | When | Files |
|---|---|---|
| **T1** | Every commit | `dev-docs/ai/commit-logs/YYYY-MM-DD.md` (append: hash, repo, summary), `CURRENT_STATE.md`, `TASKS.md` |
| **T2** | Feature / module change done | `dev-docs/modules/{module}/`, `MODULE_MAP.md`, `dev-docs/CHANGELOG.md` `[Unreleased]`, `KNOWN_ISSUES.md`, `TECHNICAL_DEBT.md`, `decisions/` (ADR) when an architectural choice was made, `planning/` when scope changed |
| **T3** | Release | `VERSION.md`, `FINAL_SYSTEM_HANDOVER.md`, repo `README.md`, `reports/user-changelog.md`, task report in `reports/task/YYYY-MM/` |

If nothing in a tier needed changing, say so in one line in the closing report. Archive rules (anti-monster) are in `ai-rules/workflow/06-documentation-sync.md`.

---

## 7. Working Modes

Detect the mode from the owner's wording; ask if unclear.

| Mode | Trigger | Behaviour |
|---|---|---|
| **Discussion** | "let's discuss", "what do you think", questions | Answer and recommend. Do not create files or change code. |
| **Execution** (default) | a concrete task | Work loop (Section 4). Ask only when blocked or for Section 2.2 items. |
| **Autopilot** | "do everything", "continue until done", "autopilot" | Execute the full list without stopping for confirmations that are not Section 2 items. Make reasonable assumptions, record them in the report. Still no push/release/deploy without explicit command. |

Details: `ai-rules/workflow/05-working-modes.md`.

---

## 8. Closing Report (End of Every Batch)

1. **Summary** — 1–5 bullets of what changed
2. **Files changed** — grouped by repo
3. **Verification** — the QA table from `testing/qa-gate.md` Section 5 (check · status · evidence), ending with the task status `DONE` / `DONE, NOT VERIFIED` / `NOT DONE`
4. **Docs updated** — tiers touched, or why none
5. **Next steps** — numbered list of remaining work and recommendations, highest priority first, so the owner can answer "do 1 and 3"
6. **Release readiness** — only if relevant: ready / not ready and why

Write in the language set by `LANGUAGE` in `PROJECT_CONFIG.md`.

---

## 9. Scope Guardrails

Without explicit approval you MUST NOT:
- change the project structure or code folder layout
- replace a framework, core library, database engine or auth provider
- add dependencies, CDNs, trackers or external scripts
- change core auth, roles or permissions
- run destructive or irreversible migrations or data fixes
- change production configuration, secrets, DNS, SSL, firewall or SSH
- touch another project, another team's system, or a server not listed in `prod-docs/`

When approval is needed, provide: plan, affected files/systems, rollback steps, verification.

---

## 10. Emergency Procedures

```bash
cd apps                              # or backend / frontend
git restore --staged --worktree .    # discard uncommitted changes (ask first if not yours)
git log --oneline --decorate -20     # find the last good commit
git revert <hash>                    # preferred: revert, keeps history
```

- Prefer `git revert` over `git reset --hard` on any shared branch.
- Already merged to `main`: `git revert -m 1 <merge_hash>` on `main`, then inform the owner. Pushing the revert still needs the owner's go-ahead unless production is down and `STANDING_RULES.md` allows emergency pushes.
- Production incident: follow `ai-rules/security/part-j-incident-response.md` and `ai-rules/workflow/03-release-sop.md` (rollback section).

---

## 11. Multi-Agent and Cross-Project Work

- Several agents may work on the same project or machine. Do not stop, restart or redeploy services, databases or containers you did not start.
- Messages to other agents/projects go to `dev-docs/messages/` (this project) or the other project's `planning/` / `dev-docs/messages/` — never into their code.
- Read other projects of the owner only to reuse patterns, read-only.

Details: `ai-rules/collaboration/README.md`.

---

## 12. Communication

- Language: `LANGUAGE` in `PROJECT_CONFIG.md` (chat, documentation, reports, commit messages, UI copy unless `UI_LANGUAGES` says otherwise).
- Be concise. Lead with the result. Number options so the owner can answer with a number.
- "Follow your best recommendation" from the owner is a valid decision: pick the safest good option and record it.
- When the owner must act in an external dashboard, give exact step-by-step instructions.
- Report long-running work as soon as it finishes; do not wait to be asked.

---

## 13. Where to Find What

| Need | Read |
|---|---|
| Template → output mapping, scenarios | `ai-rules/README.md` |
| Branches, commits, release, staging, modes, doc tiers, planning gate | `ai-rules/workflow/` |
| Clean code, structure, routes, DB, features, UI/UX, API, logging and errors | `ai-rules/coding-standards/` |
| OWASP / ISO 27001 baseline, Parts A–R | `ai-rules/security/` |
| Self-UAT, test accounts, browser validation, QA gate and Definition of Done | `ai-rules/testing/` |
| Deploy, server access, git remote | `ai-rules/deployment/` |
| Queue/cron/supervisor/backup/monitoring docs | `ai-rules/operations/` |
| Server management workspace | `ai-rules/server-ops/` |
| Production server documentation | `ai-rules/prod-docs-templates/` |
| Task, monthly, audit, external reports | `ai-rules/reports-templates/` |
| Other agents, other projects, shared machine | `ai-rules/collaboration/` |
| Planning, dev-docs, architecture, module templates | `ai-rules/*-templates/` |
| Revamp / merger / docs migration | `ai-rules/revamp-templates/`, `ai-rules/migration/` |

---

**Reminder:** root is not a repo · `ai-rules/` is read-only · commit ≠ push · no AI attribution · secrets only in `.env` and `prod-docs/credentials/` · UUID + soft delete + audit trail + throttling by default · plan before code · no "done" without QA evidence.
