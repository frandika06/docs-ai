# 08 — Workspace Placement Guard

> **Type:** RULE (read-only)
> **Read when:** at the start of every session, before the first change (`AGENTS.md` Section 3.1); when a commit shows documentation files staged; when adopting an existing project.

Fixed rule (`AGENTS.md` Section 1): the project root is never a git repository or monorepo; `ai-rules/` and all its outputs sit at the same level as the code folders, never inside them. This check catches mistakes in placement before they reach a remote.

## 1. Script

Run from the project root (works in bash and zsh). No output means everything is in place.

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


## 2. What to do with each finding

- **(a) Root is a repo:** stop, tell the owner, and do not commit anything from the root. Never delete `.git` yourself. Propose: move the history into the right code folder, or remove the root `.git` after the owner has a backup.
- **(b) Root `.gitignore` missing or incomplete:** fix it immediately (Section 1.3, rule 5). This needs no approval.
- **(c) Folder in the wrong place, or already tracked:** stop and report the path. Do not move, delete or `git rm` it yourself. Propose the move to the project root and, if tracked, `git rm -r --cached {folder}` plus the code-repo `.gitignore` block. If credentials were ever committed, treat them as leaked: rotate them (`ai-rules/security/part-a-credential-management.md`).

## 3. Related safety nets

- Root `.gitignore` from `ai-rules/project-root-templates/gitignore.template` (`AGENTS.md` Section 1.3, rule 5).
- Code repo `.gitignore` block from `ai-rules/project-root-templates/code-repo-gitignore.template` (rule 6).
- Staged-files check before every commit (`workflow/02-commits.md` Section 4).
