# 08 — Workspace Placement Guard

> **Type:** RULE (read-only)
> **Read when:** at the start of every session, before the first change (`AGENTS.md` Section 3.1); when a commit shows documentation files staged; when adopting an existing project.

Fixed rule (`AGENTS.md` Section 1): the project root is never a git repository or monorepo; `ai-rules/` and all its outputs sit at the same level as the code folders, never inside them. This check catches mistakes in placement before they reach a remote.

## 1. Run the check

From the project root:

```bash
bash ai-rules/tools/check.sh guard
```

It verifies that (a) the root is not inside a git repo, (b) the root `.gitignore` covers `ai-rules/` and every output folder, and (c) no `ai-rules/` or output folder sits inside, or is tracked by, a code repo — and warns when a code repo's `.gitignore` lacks the safety block. Details of all checks: `ai-rules/tools/README.md`.

## 2. What to do with each finding

- **(a) Root is a repo:** stop, tell the owner, and do not commit anything from the root. Never delete `.git` yourself. Propose: move the history into the right code folder, or remove the root `.git` after the owner has a backup.
- **(b) Root `.gitignore` missing or incomplete:** fix it immediately (Section 1.3, rule 5). This needs no approval.
- **(c) Folder in the wrong place, or already tracked:** stop and report the path. Do not move, delete or `git rm` it yourself. Propose the move to the project root and, if tracked, `git rm -r --cached {folder}` plus the code-repo `.gitignore` block. If credentials were ever committed, treat them as leaked: rotate them (`ai-rules/security/part-a-credential-management.md`).

## 3. Related safety nets

- Root `.gitignore` from `ai-rules/project-root-templates/gitignore.template` (`AGENTS.md` Section 1.3, rule 5).
- Code repo `.gitignore` block from `ai-rules/project-root-templates/code-repo-gitignore.template` (rule 6).
- Staged-files check before every commit (`workflow/02-commits.md` Section 4).
