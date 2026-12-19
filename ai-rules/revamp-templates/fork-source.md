# Fork Source — {New Project} from {Source Project}

> **Type:** TEMPLATE → output: `revamp/fork-source.md`
> Use when the owner says to start from, copy, fork or adapt one of their own projects. Records what was taken, what was removed and what must change, so the new project does not carry hidden baggage.
> The source project is read-only: never edit it, its docs or its database. Copy code into the new repo as a fresh history (no shared remote) unless the owner asks for a git fork.
> You MAY remove features that the new project does not need — trimming is expected; list every removal below.

## 1. Source

| Item | Value |
|---|---|
| Source project | {name} — path or repo `{…}` |
| Source commit / tag | `{hash}` / `v{x.y.z}` |
| Copied on | {YYYY-MM-DD} |
| Owner instruction | "{quote of the request}" |
| License / ownership check | {owner's own code / client-owned — permission confirmed on {date}} |

## 2. Kept

| Module / component | Changes needed |
|---|---|
| `core` (auth, roles, audit, settings) | rename branding, reset permissions seed |
| `{module}` | {…} |

## 3. Removed

| Module / feature | Reason | Removed in commit |
|---|---|---|
| `{module}` | not in scope for {new project} | `{hash}` |

## 4. Must be replaced (never reused)

- [ ] `.env` values, app keys, OAuth clients, API keys, deploy keys — new ones for this project
- [ ] Seeders with the source project's data, test accounts, fixtures
- [ ] Branding, app name, emails, legal text, domains
- [ ] Database: fresh migrations; no copy of the source database
- [ ] Integrations pointing at the source project's endpoints
- [ ] `deploy/` configs (hostnames, paths, service names)
- [ ] Git history and remote (fresh repo, private)

## 5. Docs

| Source doc | Use in new project |
|---|---|
| source `dev-docs/modules/{module}/` | adapted into this project's `dev-docs/modules/` (verify against copied code) |
| source `STANDING_RULES.md` | not inherited — ask the owner which rules apply |

## 6. Follow-ups

1. {…}
