# Part A — Credentials and Secrets

> **Type:** RULE (read-only)
> **Read when:** adding configuration or keys, receiving a secret from the owner, before every commit/push, creating a repository or access token.

A **secret** is anything that grants access: passwords, API keys, tokens, OAuth client secrets, private keys, connection strings with credentials, session/app keys, webhook signing secrets, backup encryption keys.

## 1. Where secrets live

| Context | Allowed location | Everywhere else |
|---|---|---|
| Code folders (`{apps}`) | `.env` (git-ignored); platform secret store in CI/containers | Reference by key: `See .env: DB_PASSWORD` |
| Documentation | `prod-docs/credentials/` only | Reference by file: `See prod-docs/credentials/smtp.md` |
| Servers | `.env` with mode `600`, owned by the app user; or the orchestrator's secret store | Never in images, compose files, cron lines or shell history |

Rules:
1. You MUST NOT hardcode secrets in source, config files, seeders, tests, fixtures, Dockerfiles or CI files. Read them from the environment.
2. Every new key MUST be added to `.env.example` with an empty value or placeholder in the same batch.
3. Each code repo's `.gitignore` MUST exclude `.env`, `.env.*` (except `.env.example`), `*.pem`, `*.key`, `*.p12`, `*.pfx`, `credentials*.json`, `service-account*.json`, database dumps, and every documentation folder (the block in `ai-rules/project-root-templates/code-repo-gitignore.template`). `prod-docs/credentials/` must never end up inside a code repo.
4. Production, staging and local MUST use different secrets. Never reuse a production secret elsewhere.
5. Default/seed passwords come from `.env` (e.g. `SEED_PASSWORD_SUPERADMIN`, see `dev-docs-ai-templates/TEST_ACCOUNTS-template.md`) and MUST be rotated at go-live.
6. Server addresses and usernames are not secrets but are sensitive: keep them out of code repos; document them in `prod-docs/`.

## 2. Secrets in conversation and tooling

7. You MUST NOT print secret values in chat, logs, reports, commit messages, test output or **tool arguments** (e.g. do not pass a token inline in a command that is echoed; read it from the environment or a file).
8. When the owner pastes a secret: store it where it belongs (`.env` or `prod-docs/credentials/`), confirm by **key name only**, and never repeat the value again. If it was pasted somewhere unsafe (a commit, a shared file), recommend rotation.
9. When showing config, mask values: `DB_PASSWORD=****` or `DB_PASSWORD=<set>`.
10. Editing `.env` / `.env.*` requires the owner's permission for that task (`AGENTS.md` 2.3).

## 3. Scan before every commit and push

Run a secret **and** personal-data scan on the staged diff before every commit, and on the outgoing range before every push.

```bash
# Preferred
gitleaks protect --staged --redact          # before commit
gitleaks detect --redact --log-opts="origin/dev..HEAD"   # before push

# Fallback when gitleaks is not installed
git diff --cached | grep -nEi '(api[_-]?key|secret|token|passw(or)?d|private key|BEGIN [A-Z ]*KEY|AKIA[0-9A-Z]{16}|eyJ[a-zA-Z0-9_-]{10,}\.)'
git diff --cached --name-only | grep -Ei '\.env($|\.)|\.pem$|\.key$|\.sql(\.gz)?$|dump'
```

Also check fixtures, seeders and test files for real personal data (national ID numbers, phone numbers, real names with addresses). Findings block the commit until fixed. If a secret was already committed: treat it as leaked — rotate first, then clean history (Part J).

## 4. Tokens and access keys

| Rule | Detail |
|---|---|
| Least privilege | Fine-grained tokens scoped to one repository / one resource and the minimum permissions (e.g. read-only contents for a deploy key) |
| Expiry | Every token has an expiry date. Record it in `prod-docs/credentials/` and in `PROJECT_CONFIG.md` Section 5 (`expires YYYY-MM-DD`) |
| Rotation | Rotate before expiry, after staff changes, and immediately after suspected exposure. Production keys SHOULD rotate at least yearly |
| One purpose | One token per purpose (deploy, CI, integration); never a personal all-access token on a server |
| Deploy keys | Read-only, per repository, per server |

## 5. Repositories

- New repositories MUST be **private** by default. Making one public requires explicit owner approval and a full-history secret scan first.
- Enable the host's secret-scanning / push-protection feature when available.
- Never paste secrets into issue trackers, pull requests or CI logs; mask CI variables.

## 6. Encryption at rest

Fields holding secrets of third parties (OAuth refresh tokens, integration API keys) or highly sensitive PII MUST be encrypted at the application layer (e.g. Laravel `encrypted` cast, a KMS-backed library). Encryption keys follow the rules above.

## 7. Framework examples

| Stack | Read secret | Note |
|---|---|---|
| Laravel | `config('services.x.key')` backed by `env('X_KEY')` in `config/*.php` only | Never call `env()` outside config files (breaks config cache) |
| Node / Nuxt / Next | `process.env.X_KEY`; Nuxt `runtimeConfig` (private keys not under `public`) | Never prefix secrets with `NEXT_PUBLIC_` / `NUXT_PUBLIC_` / `VITE_` |
| Go | `os.Getenv("X_KEY")` loaded once into a config struct | Fail fast when a required key is empty |
| Python | `os.environ["X_KEY"]`, pydantic-settings / django-environ | Do not commit `settings_local.py` with secrets |

---
Back to [Security Baseline](./README.md)
