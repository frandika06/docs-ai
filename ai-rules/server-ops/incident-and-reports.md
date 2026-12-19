# Incidents and Server Reports

> **Type:** RULE (read-only)
> **Read when:** a server or app is down/degraded, an alert fires, or you finish any task on a server.

## 1. Incident flow

```
detect → triage (read-only) → inform owner → contain → fix → verify → report → follow-up tasks
```

1. **Detect** — alert, owner message, or your own observation.
2. **Triage (read-only)** — which host, which apps, since when, scope (one app / whole host / provider). Commands from [shared-host-rules.md](./shared-host-rules.md) Section 5. Check the provider status page and network prerequisite before blaming the server.
3. **Inform** — tell the owner within minutes: what is affected, suspected cause, proposed action, risk. Short and plain.
4. **Contain** — the least invasive action that restores service: restart the single affected container/service, roll back the last deploy ([workflow/03-release-sop.md](../workflow/03-release-sop.md) Section 3), enable a maintenance page. Destructive or host-wide actions still need approval for that operation.
5. **Fix** — root cause, through the normal channels (app repo + release SOP for code; safe-change procedure for config).
6. **Verify** — health of the affected app and every other app on the host.
7. **Report** — Section 2.
8. **Follow-up** — preventive tasks in `dev-docs/ai/TASKS.md`; troubleshooting entry in the server's `docs/troubleshooting.md`.

Security incidents (suspected breach, leaked credential, defacement) additionally follow `security/part-j-incident-response.md`: preserve evidence before cleaning, rotate credentials, notify the owner first.

## 2. Where reports go

| Situation | Report location | Template |
|---|---|---|
| Agent works from the workspace (over SSH) | `reports/task/YYYY-MM/YYYY-MM-DD-{slug}.md` with `server: {alias}` in the header | [reports-templates/README.md](../reports-templates/README.md) (task report) |
| Agent runs **on the server itself** | `{AGENT_REPORTS_DIR}/YYYY-MM/YYYY-MM-DD-{slug}.md` (e.g. `/opt/reports-agent/2026-12/…`) and one line in `{AGENT_REPORTS_DIR}/changelog.md` | [prod-docs-templates/reports-agents/](../prod-docs-templates/reports-agents/_TASK_TEMPLATE.md) |
| Day with several server tasks | daily summary `YYYY-MM-DD-00-summary.md` in the same folder | [_DAILY_SUMMARY_TEMPLATE.md](../prod-docs-templates/reports-agents/_DAILY_SUMMARY_TEMPLATE.md) |
| Incident | same locations, slug `incident-{short-name}` | task template + incident section below |
| CVE advisory | `reports/task/YYYY-MM/YYYY-MM-DD-cve-{id}.md` | [cve-response.md](./cve-response.md) |
| Monthly monitoring evidence | `reports/monitoring/{YYYY-MM}-{server-or-provider}.md` | [monitoring.md](./monitoring.md) |

Server-side agent reports SHOULD be copied back into the workspace (`reports/task/YYYY-MM/`) at the next session so the history is in one place.

## 3. Incident section (add to the task report)

| Field | Value |
|---|---|
| Detected | {YYYY-MM-DD HH:MM TZ}, by {alert / owner / agent} |
| Resolved | {YYYY-MM-DD HH:MM TZ} |
| Duration / user impact | {minutes, which users, which features} |
| Root cause category | provider · network · our app · our config · capacity · security · unknown |
| Root cause | {one paragraph} |
| Actions taken | {numbered, with commands} |
| Data loss | none / {window} |
| Prevention | {tasks created, with IDs} |

## 4. Writing rules for server reports

- Evidence, not claims: command output before and after, health check results.
- Never include secret values, full `.env` contents, private keys or tokens. IPs and hostnames are allowed in `prod-docs/` and `reports/` (outside git) but MUST be removed from anything sent to third parties.
- Times in `TIMEZONE` from `PROJECT_CONFIG.md`, with the zone written.
- End with numbered next steps.
