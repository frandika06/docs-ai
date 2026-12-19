# TEST_ACCOUNTS — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/TEST_ACCOUNTS.md`
> One test account per role per non-production environment, so agents and stakeholders test with the right permissions. Used by self-UAT (`testing/README.md`) and staging UAT (`workflow/04-staging.md`).
> **No passwords in this file.** Write where the password lives: a `.env` key name (e.g. `SEED_PASSWORD_ADMIN`) or a file in `prod-docs/credentials/`.
> Never use the owner's or any real person's personal account for testing. Production MUST NOT contain test accounts after go-live; any temporary production test account is listed in Section 3 and removed after use.
> Update (T2): when a role is added or changed, or accounts are reseeded.

## 1. Accounts

| Environment | Role | Username / email | Password source | Scope / data | Notes |
|---|---|---|---|---|---|
| local | Super Admin | `superadmin@example.test` | `.env`: `SEED_PASSWORD_SUPERADMIN` | all modules | |
| local | {Module admin} | `{role}@example.test` | `.env`: `SEED_PASSWORD_DEFAULT` | `{module}` | |
| local | {Staff} | `{…}` | `.env`: `SEED_PASSWORD_DEFAULT` | own records | |
| staging | {role} | `{…}` | `prod-docs/credentials/staging-accounts.md` | {…} | shown in staging login helper panel |

Use reserved domains for test emails (`example.test`, `example.com`) so nothing reaches real inboxes.

## 2. Seeding

| Item | Value |
|---|---|
| Seeder | `{e.g. Database\Seeders\TestAccountSeeder}` |
| Runs in | local, staging only (guarded against production) |
| Command | `{e.g. php artisan db:seed --class=TestAccountSeeder}` |
| Login helper panel | non-production only (`APP_ENV != production`) |

## 3. Temporary production accounts

| Account | Purpose | Created | Removed | By |
|---|---|---|---|---|
| — | | | | |
