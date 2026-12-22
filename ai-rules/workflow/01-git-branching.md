# 01 — Git Branching

> **Type:** RULE (read-only)
> **Read when:** creating a branch, syncing, merging, hotfixing.

## 1. Fixed branches

| Branch | Meaning | Who writes |
|---|---|---|
| `main` | Production. Every commit on `main` is releasable and is what runs (or will run) in production. Protected. | Merge only, through the release SOP, on the owner's command |
| `dev` | Development and integration. Default working branch for agents. | Agents commit here |

Never commit directly to `main`. Never force-push `main` or `dev`. Where the git host supports it, `main` SHOULD be a protected branch (no direct push, no force push, no deletion).

### 1.1 Repositories with other branch names (`BRANCH_MAP`)

Some repositories are not the owner's: a client's or an institution's repo (often on their own GitLab) with branches such as `master`, `staging` or `main-{unit}`, shared with other developers. Do not rename their branches or impose `dev`/`main`. Map the roles instead in `PROJECT_CONFIG.md`:

```yaml
BRANCH_MAP:
  apps:                          # one entry per code folder
    owner: client                # own | client
    production: master           # the branch that plays the role of main
    development: dev-agency      # the branch agents commit to (plays the role of dev)
    other: [main-{unit}]           # branches that exist but the agent must not touch
```

Rules:
1. Everywhere `ai-rules/` says `main`, read the mapped production branch; `dev`, the mapped development branch. With no entry, the defaults are `main` and `dev`.
2. `owner: client`: follow the client's branching and merge rules (merge requests, reviewers, naming) recorded in `STANDING_RULES.md`. Never push, open merge requests, change protected-branch settings, or create/delete branches in their repo without an explicit owner command for that action.
3. Commits in a client repo use the owner's git identity as configured; no AI attribution (Section 2.1 of `AGENTS.md` applies unchanged).
4. If the development branch the owner uses does not exist yet, ask before creating it.

## 2. Branch policy (`BRANCH_POLICY` in `PROJECT_CONFIG.md`)

### `strict` (default)

- Agents work only on `dev`.
- `hotfix/{short-name}` MAY be created from `main` **only** when `dev` contains work that is not approved for production and a production fix cannot wait. After the fix: merge into `main` (release SOP) and merge `main` back into `dev`.
- Any other branch requires an explicit owner request.

### `flexible` (for teams)

Allowed short-lived branches, deleted after merge:

| Pattern | Base | Merges into | Use |
|---|---|---|---|
| `feature/{module}-{short-name}` | `dev` | `dev` | a feature that takes several batches or awaits UAT |
| `fix/{short-name}` | `dev` | `dev` | non-urgent bug fix |
| `hotfix/{short-name}` | `main` | `main` then `dev` | urgent production fix |
| `release/{version}` | `dev` | `main` | release stabilisation when `dev` keeps moving |

Rules for `flexible`:
- One branch = one topic. Keep branches short-lived (days, not weeks); rebase or merge `dev` in regularly.
- Features awaiting stakeholder UAT stay on their `feature/*` branch, so `dev` remains releasable.
- Branches created by tools or platforms (e.g. a docs-sync or CI platform branch) are listed in `STANDING_RULES.md` with their purpose and sync rule.

### Platforms that push to the working branch (any policy)

A vibe-coding platform, a cloud agent, a bot or a teammate may commit and push to the same branch you work on (often `dev`), outside your session. The remote then moves while your local copy stays where it was. List every such pusher in `STANDING_RULES.md` (section "Who else pushes"). On those projects the remote sync check (Section 3.1) is required before every commit, not only at session start.

## 3. Syncing

Two different things:
- **Catching up with the remote** (Section 3.1): bringing in commits that others pushed. Fast-forward only, allowed without asking, required before you change anything.
- **Syncing your own work** (Section 3.2): pushing your commits, or any pull that rewrites history or creates a merge commit. Only on the owner's command or with `AUTO_SYNC_DEV: true`.

### 3.1 Remote sync check (every session, before the first change)

Another agent (on a laptop, in the cloud, on a platform) or a teammate may have pushed since your last session. Editing on top of a stale branch makes your commits fork from the remote, and the conflict only shows when you commit or push. Run this in every code folder at the start of every session, after a long pause, and, where someone else pushes to the branch (Section 2), before every commit:

```bash
bash ai-rules/tools/check.sh remote          # fetches, then compares every code folder
# or by hand, per folder:
git -C {repo} fetch --prune origin
git -C {repo} status -sb                       # [ahead N, behind M] or [gone]
git -C {repo} rev-list --left-right --count HEAD...@{u}
```

| State | Action |
|---|---|
| Up to date | Continue. |
| Behind only, working tree clean | Fast-forward: `git pull --ff-only`. Allowed without asking: it never rewrites history and never creates a commit. |
| Behind, uncommitted changes | Do not stash, commit or discard on your own (`AGENTS.md` Section 3.2). Ask the owner whether to commit the pending work first or stash it, and show whether the incoming commits touch the same files (`git diff --name-only HEAD..@{u}`). Then fast-forward. |
| Ahead only | Continue. Your commits are not pushed yet; mention them in the closing report. Push only per Section 3.2. |
| Ahead and behind (diverged) | Stop. Do not rebase, merge or reset on your own. Report both lists (`git log --oneline HEAD..@{u}` and `git log --oneline @{u}..HEAD`) and ask the owner how to reconcile (rebase your unpublished commits, or merge). |
| Upstream deleted (`[gone]`) | Report it. Do not recreate the remote branch. Switch to the branch named in `STANDING_RULES.md` or `PROJECT_CONFIG.md` only after the owner confirms. |

Long-lived branches you are not on (`main`, and any listed in `STANDING_RULES.md`): fast-forward them with `git fetch origin main:main`, which refuses anything that is not a fast-forward. Never check them out just to pull.

Rules:
1. The check is read-only plus fast-forward. MUST NOT `reset --hard`, rebase, merge, force-pull or delete local branches during it.
2. A fast-forward that brings in migrations, dependency lock changes or new env keys: run the project's update steps (`composer install`, `npm ci`, migrations on the local database, per `PROJECT_CONFIG.md`) before testing, and say so in the report.
3. Report the result in the closing report (`AGENTS.md` Section 8), e.g. "`apps/dev` fast-forwarded `a1b2c3d → e4f5g6h` (3 commits pushed by the platform)". A diverged or deleted branch goes into `CURRENT_STATE.md` until it is resolved.
4. Applies with `AUTO_SYNC_DEV: false` too. That flag governs pushing and syncing your own work, not catching up with others.

### 3.2 Syncing your own work

- Push, or pull with rebase/merge, only when the owner asks, or `AUTO_SYNC_DEV: true` (development branch only — never `main`, tags or releases).
- Before syncing: working tree clean, tests pass.
- Prefer `git pull --rebase` on your own unpublished commits; never rebase commits that others already pulled.
- When several branches exist (e.g. `dev` plus a platform branch), keep them aligned on request: merge, do not cherry-pick piecemeal, and report what moved where.

## 4. Merging to `main`

Only through `ai-rules/workflow/03-release-sop.md`, only on an explicit release command.

```bash
cd apps                       # or backend / frontend
git switch dev && git pull --rebase       # if allowed
git switch main && git pull --rebase
git merge --no-ff dev -m "release: v{X.Y.Z}"
git tag -a v{X.Y.Z} -m "v{X.Y.Z} — {summary}"
# push only on the owner's command:
git push origin main --follow-tags
git switch dev && git merge main          # keep dev in sync
```

Merge conflict on the way to `main`: abort (`git merge --abort`), merge `main` into `dev`, resolve on `dev`, verify, then repeat.

## 5. Tags

- Annotated tags only: `vMAJOR.MINOR.PATCH` (SemVer). Version number is proposed by the agent from the changelog and confirmed by the owner.
- Optional snapshot tag before a risky large change, on owner request: `snapshot/{YYYY-MM-DD}-{reason}`.

## 6. Repository hygiene

- New repositories are **private** by default unless the owner says otherwise.
- Before every push: scan the diff for secrets and personal data (see `security/part-a-credential-management.md`).
- Do not archive or delete branches, tags or repositories without approval. Archive (tag) before deleting.
