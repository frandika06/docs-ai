# 01 — Git Branching

> **Type:** RULE (read-only)
> **Read when:** creating a branch, syncing, merging, hotfixing.

## 1. Fixed branches

| Branch | Meaning | Who writes |
|---|---|---|
| `main` | Production. Every commit on `main` is releasable and is what runs (or will run) in production. Protected. | Merge only, through the release SOP, on the owner's command |
| `dev` | Development and integration. Default working branch for agents. | Agents commit here |

Never commit directly to `main`. Never force-push `main` or `dev`. Where the git host supports it, `main` SHOULD be a protected branch (no direct push, no force push, no deletion).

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

- Pull/push only when the owner asks or `AUTO_SYNC_DEV: true`.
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
