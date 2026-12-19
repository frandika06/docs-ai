# Integrations Index — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/integrations/README.md` (index) and `dev-docs/integrations/{service}.md` (one per service, from [`_template.md`](./_template.md))
> Every external system the project talks to: APIs, SSO, webhooks, SMTP/messaging, payment, external databases, scraped sources. The index has one line per service; details live in the service file.
> Update (T2): when an integration is added, removed, or its endpoints, auth or fallback change. Add a new notebook version (template Section 2) whenever the provider's behaviour changes.

## Index

| Service | Type | Used by modules | Criticality | Status | Detail |
|---|---|---|---|---|---|
| {SSO provider} | OIDC | core | HIGH | live | [`{sso}.md`](./{sso}.md) |
| {payroll API} | REST | `{payroll}` | MED | sandbox | [`{payroll-api}.md`](./{payroll-api}.md) |

Status: `planned`, `sandbox`, `live`, `degraded`, `retired`.

## Rules for agents

- [ ] Secrets only in `.env`; every key added to `.env.example` with a placeholder in the same batch. Docs name the key, never the value.
- [ ] Integration settings that admins must change at runtime MAY be stored encrypted in the database via an admin UI, if `STANDING_RULES.md` allows it; record which keys are stored that way.
- [ ] Use the project's existing HTTP client; set timeouts and retries; never call external services inside a DB transaction.
- [ ] Every integration has a documented fallback (template Section 6) and logs failures without secrets or full personal data.
- [ ] Tests use fakes/mocks or the provider sandbox — never live production endpoints.
- [ ] Do not change another team's or vendor's system; agree changes through the owner.
- [ ] Before adding a new integration, dependency or external script: owner approval.
