# Infrastructure Changelog — {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/changelog.md`
> Changes to the server's architecture, components, configuration, security and operations. Application releases are listed only as one line with the version (details live in the app's own changelog). Newest first. When the file passes one year of entries, move older years to `changelog-{YYYY}.md`.

## Entry format

```markdown
### YYYY-MM-DD — {short title}
- **Category:** architecture | tech-stack | configuration | security | operations | release
- **Change:** {what changed, before → after}
- **Why:** {reason / request / incident}
- **Impact:** {downtime, affected apps, none}
- **Rollback:** {how to undo, or "n/a"}
- **By / report:** {name or agent} — `{AGENT_REPORTS_DIR or reports/task}/YYYY-MM/YYYY-MM-DD-{slug}.md`
- **Docs updated:** {files}
```

## Entries

### {YYYY-MM-DD} — Initial documentation
- **Category:** operations
- **Change:** server documented from `prod-docs-templates/`
- **Why:** onboarding
- **Impact:** none
- **Rollback:** n/a
- **By / report:** {name} — `{report path}`
- **Docs updated:** all

## Rules

- Record **before** closing the task, in the same session.
- Security-relevant changes (firewall, SSH, users, TLS, secrets rotation — never the secret values) are always recorded.
- One entry per logical change; link the report rather than repeating it.
