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

## 3. Syncing

- Pull/push only when the owner asks, or `AUTO_SYNC_DEV: true` (development branch only — never `main`, tags or releases).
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
