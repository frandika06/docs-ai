# COMMIT_LOG — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/COMMIT_LOG.md` (index) and `dev-docs/ai/commit-logs/YYYY-MM-DD.md` (daily files)
> T1 documentation (`workflow/06-documentation-sync.md`): every commit is appended to the daily file of the day it was made, and the index gets or updates one line for that day. The index holds no commit details.
> At session start, compare the newest daily file with `git log -1` in each repo; backfill missing commits before new work.
> Commit messages follow `workflow/02-commits.md`. No AI attribution anywhere, including this log.

## Index

| Date | Repos | Commits | File |
|---|---|---|---|
| {YYYY-MM-DD} | {apps} | {n} | [commit-logs/{YYYY-MM-DD}.md](./commit-logs/{YYYY-MM-DD}.md) |

Newest at the top. One line per day.

---

## Daily file template (`commit-logs/YYYY-MM-DD.md`)

```markdown
# Commits — {YYYY-MM-DD}

| Time | Repo | Branch | Hash | Message | Task |
|---|---|---|---|---|---|
| {HH:mm} | {apps / backend / frontend} | dev | {abc1234} | {type(module): summary} | {TASK-xxx} |

## Notes
- {optional: migrations added, config keys added (names only), pushed? yes/no}
```

## Finding a commit to undo

1. Find the day and repo in the index, open the daily file, copy the hash.
2. Confirm: `cd {apps|backend|frontend} && git show --stat {hash}`.
3. Undo with `git revert {hash}` (keeps history). Do not use `git reset --hard` on shared branches. See `ai-rules/AGENTS.md` Section 10.
