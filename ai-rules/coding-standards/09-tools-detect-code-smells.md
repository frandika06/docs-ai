# 09 — Linters, Formatters and Static Analysis

> **Type:** GUIDE (read-only)
> **Read when:** setting up a new repo, filling `LINT_CMD` in `PROJECT_CONFIG.md`, or before a commit/release.

## 1. Rules

1. Every code repo MUST have a **formatter**, a **linter** and, where the stack has one, **static analysis / type checking**, runnable with a single `LINT_CMD`.
2. Tool configuration lives in the repo (`pint.json`, `phpstan.neon`, `eslint.config.js`, `.golangci.yml`, `pyproject.toml`) so every agent gets the same result.
3. Adding a tool is adding a dependency: propose it to the owner first (`AGENTS.md` Section 2.2). Prefer tools the stack already ships or that the project already uses.
4. Existing violations in legacy code: set a **baseline** (e.g. PHPStan baseline) so new code is held to the standard without a big-bang refactor; shrink the baseline over time.
5. Suppressions MUST be line-level with a reason (`// phpstan-ignore-next-line reason: ...`). File- or project-wide disabling of a rule needs a `STANDING_RULES.md` entry.
6. Secret scanning runs before every commit/push (see `security/part-a-credential-management.md`).

## 2. Recommended tools per stack

| Stack | Formatter | Linter / static analysis | Security / deps | Complexity / smells |
|---|---|---|---|---|
| PHP / Laravel | Laravel Pint (PSR-12 / Laravel preset) | PHPStan + Larastan (level >= 6 for new projects) | `composer audit` | PHPMD, PHPInsights |
| JS / TS (Node, Nuxt, Next, Vue, React) | Prettier (or Biome) | ESLint flat config + `typescript-eslint`, `eslint-plugin-vue` / `eslint-config-next`; `tsc --noEmit` / `vue-tsc` | `npm audit` / `pnpm audit` | `eslint-plugin-sonarjs`, `complexity` rule |
| Go | `gofmt` / `goimports` | `go vet`, `golangci-lint` (staticcheck, errcheck, revive, gocyclo) | `govulncheck`, `gosec` | `gocyclo`, `gocognit` via golangci-lint |
| Python | Ruff format (or Black) | Ruff, mypy / pyright | `pip-audit` | Ruff `C90` (mccabe) |
| CSS / SCSS | Prettier | Stylelint | — | — |
| Blade / templates | Pint does not format Blade; use a Blade formatter only if the owner approves | — | — | — |
| Shell | `shfmt` | ShellCheck | — | — |
| Docker / compose | — | hadolint | Trivy (image scan) | — |
| Any repo | EditorConfig | — | gitleaks / trufflehog (secrets) | — |

## 3. Example `LINT_CMD` values

```yaml
# Laravel
LINT_CMD: "./vendor/bin/pint --test && ./vendor/bin/phpstan analyse --memory-limit=1G"
# Nuxt / Next
LINT_CMD: "npm run lint && npm run typecheck"
# Go
LINT_CMD: "gofmt -l . && go vet ./... && golangci-lint run"
# Python
LINT_CMD: "ruff format --check . && ruff check . && mypy ."
```

## 4. Quick size checks (no extra tools)

```bash
# Files over 400 lines, largest first (adjust paths/extensions per stack)
find app src internal resources -type f \( -name '*.php' -o -name '*.ts' -o -name '*.vue' -o -name '*.go' -o -name '*.py' \) \
  -not -path '*/vendor/*' -not -path '*/node_modules/*' -exec wc -l {} + | sort -rn | awk '$1 > 400' | head -30

# Closures in Laravel route files
grep -rn "function *(" routes/ | grep -v "group(function"
```

---

Back to [index](./CODING_STANDARDS.md)
