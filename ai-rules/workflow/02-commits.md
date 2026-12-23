# 02 — Commits

> **Type:** RULE (read-only)
> **Read when:** before every commit.

## 1. Authorship

- The author and committer are the owner's configured git identity (`git config user.name` / `user.email`). Do not change them.
- **No AI attribution.** No `Co-Authored-By:` line for any AI model or tool, no "Generated with …", no AI signatures in commits, pull requests, tags, release notes or code comments.
- Human co-authors MAY be added only when the owner asks.

## 2. Message format

```
{type}({module}): {summary in imperative mood, <= 72 chars}

{Body: what changed and why, and the impact. Wrap at 72 chars.
Mention migrations, config keys, breaking changes.}

{Optional footer: Refs: TASK-012 | BREAKING CHANGE: ...}
```

- `type`: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `style`, `chore`, `build`, `ci`, `security`, `revert`
- `module`: the domain module touched (`hris`, `auth`, `billing`). Omit only for repo-wide changes.
- Language: `LANGUAGE` from `PROJECT_CONFIG.md`. Keep `type` and `module` in English.

Examples:
```
feat(hris): add employee contract renewal reminder
fix(auth): lock account after failed attempts per config
security(upload): serve documents through authorised route
```

## 3. Granularity

- One logical change per commit. A commit SHOULD touch one module; cross-module changes get a body explaining why.
- Commit pending work before starting the next feature ("commit first, then continue").
- Never commit: `.env*` (except `.env.example`), keys, dumps, `referensi-data/`, generated artefacts, documentation folders from the project root.

## 4. Pre-commit checks

0. **Run `bash ai-rules/tools/check.sh staged secrets`** from the project root (it automates the grep below, adds a secret scan, and fails when changes are staged on `main`/`master` or on a detached HEAD). **Before every push**, run `bash ai-rules/tools/check.sh secrets attribution remote`: it scans the commits that are not pushed yet for secrets and AI attribution, and a `FAIL` means do not push.
   **Stage deliberately.** Run `git status` first and stage by path (`git add app/Modules/Invoice`). Use `git add -A` / `git add .` only after `git status` shows nothing that must not be committed. Then confirm no rulebook or documentation file is staged (no output = correct):

   ```bash
   git diff --staged --name-only \
     | grep -E '^(ai-rules|planning|dev-docs|prod-docs|reports|revamp|referensi-data|old_apps|backup|\.artifacts|\.private)/|^(AGENTS|CLAUDE|GEMINI)\.md$|(^|/)\.env($|\.)' \
     | grep -v '\.env\.example$'
   ```

   If anything is listed: `git restore --staged <path>`, make sure the code repo `.gitignore` has the block from `ai-rules/project-root-templates/code-repo-gitignore.template`, and report the misplaced folder to the owner (`ai-rules/AGENTS.md`, Section 3.1).
1. `git diff --staged` reviewed by you.
2. Lint + tests for the touched area pass.
3. Secret scan of the staged diff (e.g. `gitleaks protect --staged` or a grep for key patterns). Also check for personal data (real names with ID numbers, phone numbers) in fixtures and seeders.
4. T1 documentation updated (`workflow/06-documentation-sync.md`).

## 5. Commit ≠ push

After committing, stop. Push only on the owner's instruction, or when `AUTO_SYNC_DEV: true` (development branch only).
