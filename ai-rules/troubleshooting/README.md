# Troubleshooting Log Template

> **Type:** TEMPLATE → output: `dev-docs/troubleshooting/README.md` (with `dev-docs/troubleshooting/resolved.md` and `dev-docs/troubleshooting/issues/`)
> **Read when:** you spent noticeable time on a non-obvious error; before debugging a symptom (check whether it is already known).

## Rules

1. **Scope.** This log covers development and application problems (build, tests, local environment, framework gotchas, application bugs with a non-obvious cause). Server and production operations problems go to `prod-docs/docs/troubleshooting.md` (see `prod-docs-templates/`). Product defects awaiting a fix are tracked in `KNOWN_ISSUES.md`; this log records *how to diagnose and fix*.
2. **Record when** an error took real investigation, the fix is not obvious from the message, or it is likely to recur for another agent. Record in the same batch as the fix.
3. **Before debugging**, search this folder for the symptom.
4. **Anti-bloat.** `README.md` holds the quick-reference table (max ~15 rows) and open/recent issues only. Long write-ups go to `issues/YYYY-MM-DD-{slug}.md`. An issue fixed and stable for more than one month, or no longer relevant (environment changed, dependency upgraded), moves to `resolved.md`.
5. No secrets or personal data in logs, commands or stack traces; mask values.

---

~~~~markdown
# Troubleshooting — {Project Name}

> Development and application issues. Server issues: `prod-docs/docs/troubleshooting.md`. Archive: [resolved.md](./resolved.md).

## Quick reference

| Symptom (error text or behaviour) | Fix | Details |
|---|---|---|
| {`SQLSTATE[HY000] ... Connection refused` in tests} | {start the test DB service; check DB_HOST in .env.testing} | — |
| {Page blank, console shows CSP violation} | {move inline script to a bundled file / add nonce} | [issues/{YYYY-MM-DD}-{slug}.md](./issues/{YYYY-MM-DD}-{slug}.md) |

## Open and recent issues

| # | Date | Symptom | Status | Details |
|---|---|---|---|---|
| 1 | {YYYY-MM-DD} | {symptom} | {Open / Investigating / Fixed YYYY-MM-DD} | {link or —} |

## Environment gotchas

| Gotcha | Environment | Detail |
|---|---|---|
| {Local DB engine differs from production} | {local} | {use the same engine/version; see testing/README} |

## Debugging commands

| Purpose | Command |
|---|---|
| {List routes} | {e.g. php artisan route:list / framework equivalent} |
| {Clear caches} | {…} |
| {Failed jobs} | {…} |
| {Tail application log} | {…} |
~~~~

### Template: `issues/YYYY-MM-DD-{slug}.md`

~~~~markdown
# {Short symptom}

- **Date:** {YYYY-MM-DD} · **Repo / module:** {…} · **Status:** {Open | Fixed}
- **Symptom:** {exact error text (masked) and when it occurs}
- **Root cause:** {…}
- **Fix:** {what changed; commit hash}
- **How to verify:** {command / steps}
- **Prevention:** {test added, check added, pattern searched elsewhere}
~~~~
