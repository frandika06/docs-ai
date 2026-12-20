# Pre-Development Checklist — {Product Name}

> **Type:** TEMPLATE → output: `planning/PRE_DEVELOPMENT_CHECKLIST.md`
> Filled by the agent before the first feature batch, and again when the UI template/framework or stack changes, or when adopting an existing project. Items that cannot be ticked are reported to the owner as numbered questions with a recommended answer.

## A. Planning and configuration

- [ ] `planning/PROJECT_BRIEF.md` complete (required sections) and approved by owner
- [ ] `prd.md`, `architecture.md`, `modules.md`, `timeline.md` written; `database.md` / `api-contract.md` / `wireframe.md` where applicable
- [ ] `dev-docs/ai/PROJECT_CONFIG.md` filled: `PROJECT_TYPE`, `CODE_FOLDERS`, `LANGUAGE`, `UI_LANGUAGES`, `TIMEZONE`, commands, `LOCAL_URL`, security parameters
- [ ] `dev-docs/ai/STANDING_RULES.md` exists (may be empty)
- [ ] Root `AGENTS.md`, `CLAUDE.md`, `README.md`, `.gitignore` created from `ai-rules/project-root-templates/`

## B. Repositories and local environment

- [ ] Code folder(s) initialised as git repo(s) — never the project root
- [ ] Branches `main` and `dev` exist; working on `dev`
- [ ] Repo `.gitignore` contains the block from `ai-rules/project-root-templates/code-repo-gitignore.template` plus the framework's build output
- [ ] Placement guard (`ai-rules/AGENTS.md`, Section 3.1) prints nothing: root is not a repo, no `ai-rules/` or output folder inside a code repo
- [ ] `.env.example` lists every key with placeholders
- [ ] Local site reachable at `LOCAL_URL`; local database engine matches production
- [ ] `TEST_CMD`, `LINT_CMD`, `BUILD_CMD` run successfully on the empty skeleton
- [ ] Remote repository is private (unless the owner said otherwise)

## C. Baseline in the skeleton

- [ ] UUID primary keys configured (`ID_STRATEGY`); no auto-increment in new migrations
- [ ] Soft delete + audit columns + audit trail mechanism in place
- [ ] Login throttling and lockout per `PROJECT_CONFIG.md`
- [ ] Security headers and CSP per `CSP_MODE`; assets self-hosted per `CDN_ALLOWED`
- [ ] Test accounts plan: one per role, recorded in `dev-docs/ai/TEST_ACCOUNTS.md` (no passwords)

## D. UI readiness

Choose the branch that matches `PROJECT_BRIEF.md` Section 4.

### D1. A UI template is provided

- [ ] Template files present in `referensi-data/ui-template/{name}/` (HTML, CSS, JS, fonts, icons, vendor docs)
- [ ] License recorded; assets to be copied into the repo are allowed by the license
- [ ] Layout, component inventory and naming conventions read and summarised in `dev-docs/ai/PROJECT_CONTEXT.md` (UI section)
- [ ] Page → template component mapping drafted (per module in `dev-docs/modules/{module}/views.md`)
- [ ] Agent uses template components and class names; builds new components only where the template has none, in the template's style
- [ ] Missing files reported to the owner; UI work on affected pages waits

### D2. No template — framework only

- [ ] Established UI framework chosen and versioned (e.g. Tailwind CSS, Bootstrap); no hand-made CSS framework
- [ ] Design tokens defined (colours, type scale, spacing, radius) from `referensi-data/branding/` or a proposed set approved by owner
- [ ] Icon set chosen and self-hosted

### D3. Both cases

- [ ] `coding-standards/15-ui-ux-standards.md` read
- [ ] Empty, loading, error, success and no-permission states designed
- [ ] Mobile, 1024 px and desktop layouts considered
- [ ] UI copy language and tone confirmed (`UI_LANGUAGES`, `STANDING_RULES.md`)

## E. Sign-off

| Item | Value |
|---|---|
| Checked by agent on | {YYYY-MM-DD} |
| Open items | {numbered list or "none"} |
| Approved by owner on | {YYYY-MM-DD} |
