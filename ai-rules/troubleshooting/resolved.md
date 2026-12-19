# Resolved Issues Archive Template

> **Type:** TEMPLATE → output: `dev-docs/troubleshooting/resolved.md`
> **Read when:** moving an issue out of `dev-docs/troubleshooting/README.md` (fixed and stable for more than one month, or no longer relevant); searching for how a past problem was solved.

## Rules

- Append only; never delete entries. They help when a similar problem returns.
- Keep each entry to one row; link to `issues/YYYY-MM-DD-{slug}.md` for detail.
- When the archive passes ~300 lines, split by year: `resolved-{YYYY}.md`, and keep this file as an index.

---

~~~~markdown
# Resolved Issues — {Project Name}

## Dependency conflicts

| Date resolved | Packages | Conflict | Resolution | Details |
|---|---|---|---|---|
| {YYYY-MM-DD} | {pkg-a vs pkg-b} | {…} | {…} | {link or —} |

## Performance

| Date resolved | Area | Problem | Solution | Details |
|---|---|---|---|---|
| {YYYY-MM-DD} | {module / query} | {N+1 query, slow report} | {eager loading, index, cache} | |

## General

| Date resolved | Symptom | Root cause | Solution | Details |
|---|---|---|---|---|
| {YYYY-MM-DD} | {…} | {…} | {…} | |
~~~~
