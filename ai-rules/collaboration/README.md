# Collaboration: Multiple Agents, Multiple Projects, Shared Machines

> **Type:** RULE (read-only)
> **Read when:** another agent works on the same project; several projects run on the same machine; a request may belong to another project; you need something from (or must inform) another project; a platform syncs this workspace.

Related: [messages.md](./messages.md) (message protocol), [integration-guide-template.md](./integration-guide-template.md) (how other apps/agents use this app).

## 1. Multiple agents on one project

| Rule | Detail |
|---|---|
| Check before you start | `git status`, `git log -5` in each repo, `dev-docs/ai/CURRENT_STATE.md`, `TASKS.md` and open messages in `dev-docs/messages/`. Uncommitted changes you did not make belong to someone else: do not commit, revert, stash or format them; ask the owner |
| Claim your work | Mark the task `IN PROGRESS ({agent/session label}, {YYYY-MM-DD})` in `TASKS.md` before starting; release the claim when done or abandoned |
| Stay in your lane | Touch only files your task needs. Do not "tidy up" another agent's in-progress work |
| Services | MUST NOT stop, restart or redeploy services, workers, databases or containers you did not start |
| Deploy lock | MUST NOT deploy, run migrations or restart production/staging while another agent is working on the same app. Check `CURRENT_STATE.md` / messages; when unsure, ask the owner |
| Branches | Follow `BRANCH_POLICY` (`workflow/01-git-branching.md`). Under `flexible`, parallel agents SHOULD each use their own `feature/*` branch |
| Handover | Leave state in files, never only in your memory: T1 docs, `TASKS.md`, and a message (`messages.md`) for anything another agent must act on |

## 2. Multiple projects on one machine

| Rule | Detail |
|---|---|
| Ports | MUST NOT kill processes on shared ports (`kill $(lsof -ti :PORT)` is forbidden). Use `LOCAL_URL`; if you need a process, start it on a free port, record its PID, stop only that PID |
| Heavy services | MUST NOT start containers, VMs or large stacks unless the task needs them. Stop only those you started, when done |
| Databases | Use only this project's databases (names from this project's `.env`). Never drop, migrate, seed or query another project's database |
| Global tools | Do not change global runtimes, package managers, local web-server configuration, hosts file or shell profiles without asking |
| Files | Stay inside this project root. Reading the owner's other projects is allowed only as a pattern source (Section 3.3) |

## 3. Cross-project coordination

### 3.1 Request seems to belong to another project

If the owner's request mentions a system, module, server or client that is not this project, **confirm before acting**: "This looks like it belongs to {other project}. Should I do it here, or write a request to that project?" Then follow the answer.

### 3.2 Notes in the wrong place

When you find notes that belong elsewhere (e.g. server administration notes in an application project, another app's requirements in this `planning/`):
1. Tell the owner and propose the target workspace (e.g. the `server-ops` project, see `server-ops/README.md`).
2. On approval, copy the content into the target's `planning/` or `dev-docs/messages/` (never its code), then replace the original with a one-line pointer.

### 3.3 Reference projects (read-only)

- The owner's other projects MAY be read to reuse proven patterns (module layout, admin console, notification design).
- They are listed in `dev-docs/ai/STANDING_RULES.md` → "Reference projects". Read only those; ask before using another.
- Strictly read-only: no edits, no git commands that change state, no running their apps or migrations. Copy the pattern, adapt it here, and credit the source in the commit body or ADR.

### 3.4 Asking another project for something

Write a message to that project per [messages.md](./messages.md): into its `dev-docs/messages/` (or `planning/` if it has no `dev-docs/`). Never change its code, configuration, docs state files or services.

### 3.5 Integration guides for other apps and agents

When other apps or agents call this application, maintain a guide per consumer from [integration-guide-template.md](./integration-guide-template.md):
- what to call (endpoints, events, payloads, errors, rate limits),
- credentials: **one token or client per consuming app**, least-privilege scopes, expiry, revocable independently; issued values stored only in `prod-docs/credentials/` and the consumer's `.env`, never in the guide or a message,
- how to request a new scope or rotate a token.

## 4. Docs-sync and collaboration platforms

Some setups use a platform that syncs this workspace's documentation (and sometimes code) between machines or with a web interface. Products differ; the rules are the same:

1. If the platform generates or updates a root `AGENTS.md` (or similar entry file) with sync instructions, follow them; they rank as `STANDING_RULES.md` content unless they conflict with Section 2 of `ai-rules/AGENTS.md`, in which case ask the owner.
2. **Code moves only through git** (commit, and push/pull on the owner's command). Never upload or overwrite code through a docs-sync channel.
3. Documents are typically **last write wins**: sync **before** you start (pull the latest docs) and **after** you finish (push your doc changes), and avoid long-lived local edits of shared docs.
4. Prefer conflict-safe operations when the platform offers them (e.g. write only if the remote version still matches the one you read).
5. Secrets: only through the platform's dedicated encrypted channel for credentials, if any; otherwise `prod-docs/credentials/` stays local and is shared by the owner.
6. Branches created by the platform are listed in `STANDING_RULES.md` (`workflow/01-git-branching.md` Section 2).
7. External documents never mention the platform (`reports-templates/external-package.md`).
