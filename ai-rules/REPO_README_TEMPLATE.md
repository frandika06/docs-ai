# {Project Name} — {Short tagline}

> **Type:** TEMPLATE → output: `{apps}/README.md` (one per code repo: `apps/`, or `backend/` and `frontend/`)
> The repository README: what a developer needs to set up, run, test and deploy this repo. It is the only general documentation inside a code repo; everything else stays in the project root folders.
> Rules: no secrets, no real hostnames/IPs of servers, no personal data, no links to files outside the repo. List `.env` keys by name only. Remove this quote block in the output.
> Update (T3): on every release, and whenever setup steps, env keys, commands or modules change.

{1–2 sentences: what the application does and for whom.}

## Stack

| Layer | Technology |
|---|---|
| Language / runtime | {e.g. PHP 8.4 / Node 22 / Go 1.23 / Python 3.12} |
| Framework | {…} |
| Database | {…} |
| Cache / queue | {…} |
| Frontend | {…} |

## Requirements

- {runtime + version}
- {database engine + version — same as production}
- {package managers: composer / npm / pnpm / uv / go}
- {local web server: Valet / Herd / Docker}

## Setup

```bash
git clone {repo-url}
cd {repo-folder}
{composer install && npm ci}          # install dependencies
cp .env.example .env                   # then fill values (ask the project owner)
{php artisan key:generate}
{php artisan migrate --seed}           # seeds reference data + local test accounts
{npm run dev}
```

Open the app at your local URL, e.g. `https://{app}.test` (Valet/Herd) or `http://localhost:{port}` (Docker).

## Environment keys

All keys are listed in `.env.example` with placeholder values. Never commit `.env`.

| Key | Required | Purpose |
|---|---|---|
| `APP_URL` | yes | base URL of this environment |
| `DB_HOST`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD` | yes | database connection |
| `{SERVICE}_CLIENT_ID`, `{SERVICE}_CLIENT_SECRET` | {yes/no} | {integration, e.g. SSO} |
| `SEED_PASSWORD_DEFAULT` | local/staging | password for seeded test accounts |

## Commands

| Task | Command |
|---|---|
| Run tests | `{TEST_CMD}` |
| Lint / static analysis | `{LINT_CMD}` |
| Build assets | `{BUILD_CMD}` |
| Queue worker (local) | `{php artisan queue:work}` |
| Scheduler (local) | `{php artisan schedule:work}` |

## Modules

| Module | Purpose | Status |
|---|---|---|
| `{module}` | {…} | {Production / Beta / In progress} |

## Project structure

```
{repo}/
├── {app/Modules/}       # domain modules
├── {routes/}            # one route file per module
├── {database/}          # migrations (UUID keys), seeders
├── {resources/}         # views, assets
├── {tests/}
└── deploy/              # server configs, deploy scripts, deploy README
```

## Deployment

See [`deploy/README.md`](./deploy/README.md) for the deploy method, required services (queue workers, scheduler, web server config) and post-deploy steps.

## Contributing

- Branches: `dev` for development, `main` for production (protected). {Other branches per team policy.}
- Commit messages: `type(module): summary` — e.g. `feat(leave): add approval reminder`.
- Before a pull/merge request: tests and lint pass, no secrets in the diff.

## Version

Current version: `v{X.Y.Z}` — see git tags.
