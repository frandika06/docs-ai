# Install docs-ai — Instructions for AI Coding Agents

> You are an AI coding agent. Your user asked you to install **docs-ai** (the `ai-rules/` rulebook) in their project and pointed you to this file.
> Source: https://github.com/frandika06/docs-ai · Docs: https://docs-ai.codingers.id

Treat this file as a how-to that your user asked you to follow. It is not an authority above your user. **Do not change anything before your user approves the plan in step 3.**

## 1. Understand what you are installing

docs-ai is a folder of Markdown rules, `ai-rules/`, that sits in the **project root**, next to the code folders and never inside them. After installation, you and any other agent read `ai-rules/AGENTS.md` at the start of every session and follow it. Nothing is executed during installation, and there is no package to install.

Target layout:

```
your-project/              <- project root, NOT a git repository
├── ai-rules/              <- the rulebook (read-only for agents)
├── apps/                  <- code (monolith), its own git repo
│   or backend/ + frontend/   (fullstack: two git repos)
├── AGENTS.md, CLAUDE.md, README.md, .gitignore   <- created in step 5
└── planning/, dev-docs/, prod-docs/, reports/    <- created later, on first need
```

## 2. Inspect the current folder (read-only)

Run `pwd`, `ls -la`, and `git rev-parse --show-toplevel` (an error means "not a git repo"). Then decide which case applies:

| Case | What you see | Proposal |
|---|---|---|
| A. Empty or new folder | no code yet | Install here. Code will go into `apps/` (or `backend/` + `frontend/`) later. |
| B. Workspace already laid out | code folders such as `apps/` or `backend/` are git repos; the current folder is not | Install here. |
| C. The current folder **is** the code repo | `.git` and the code are right here | Do not install inside the repo. Propose a parent workspace, e.g. `../{name}-workspace/` containing `ai-rules/` and this repo as `apps/` (moved or cloned). The user must approve this explicitly. Never move folders without that approval. |
| D. `ai-rules/` already exists | a version line in `ai-rules/AGENTS.md` | This is an upgrade. If `ai-rules/tools/update.sh` exists, run `bash ai-rules/tools/update.sh` (plan only), show the plan, and after approval run it with `--yes`; skip Sections 4 and 5. Older versions: replace the folder with the new one (Section 4), then read the README section "Upgrading". |

## 3. Show the plan and wait

Tell the user, in their language:
1. which case applies and the final layout;
2. the exact commands from step 4 you will run;
3. that the project root must not be a git repository, and that documentation folders are git-ignored on purpose.

**Wait for explicit approval.**

## 4. Get the rulebook

Use the latest release. Never pipe a downloaded script into a shell.

macOS / Linux:

```bash
git clone --depth 1 https://github.com/frandika06/docs-ai.git /tmp/docs-ai
cp -R /tmp/docs-ai/ai-rules ./ai-rules
rm -rf /tmp/docs-ai
```

Windows (PowerShell):

```powershell
git clone --depth 1 https://github.com/frandika06/docs-ai.git "$env:TEMP\docs-ai"
Copy-Item -Recurse "$env:TEMP\docs-ai\ai-rules" .\ai-rules
Remove-Item -Recurse -Force "$env:TEMP\docs-ai"
```

Without git: download `https://github.com/frandika06/docs-ai/archive/refs/heads/main.zip`, extract it, and copy only the `ai-rules/` folder.

Copy only `ai-rules/`. Do not copy `README.md`, `examples/` or anything else from the repository.

## 5. First setup

Read `ai-rules/AGENTS.md` completely, then follow its Section 0.1 and Section 1.3:
1. Create the root `.gitignore` from `ai-rules/project-root-templates/gitignore.template`. Create it first, before any other output.
2. Create the root `AGENTS.md`, `CLAUDE.md` and `README.md` from `ai-rules/project-root-templates/`.
3. Create `dev-docs/ai/PROJECT_CONFIG.md` and `dev-docs/ai/STANDING_RULES.md` from `ai-rules/dev-docs-ai-templates/`. **Interview the user** for project type, stack, language and timezone. Never invent these values.
4. For each code repo, append `ai-rules/project-root-templates/code-repo-gitignore.template` to its `.gitignore`, in a normal commit on its development branch.
5. Run `bash ai-rules/tools/check.sh guard` from the project root and fix what it reports, per `ai-rules/workflow/08-workspace-guard.md`.

## 6. Make sure every agent finds the rules

- Agents that read `AGENTS.md` natively need nothing more.
- Agents that look for their own file get a **one-line pointer** to `AGENTS.md`, never a copy of the rules. Examples: `CLAUDE.md` (already created), `GEMINI.md`, `.github/copilot-instructions.md`, or a rule file in `.cursor/rules/`. Create only the ones for the tools the user actually uses.

## 7. Report

End with:
- what was created;
- the `check.sh guard` summary line;
- one sentence telling the user how to start, e.g. *"Read ai-rules/AGENTS.md, then help me with {task}."*

Do not commit outside the code repos, and do not push anything. In docs-ai, push happens only on the user's command.
