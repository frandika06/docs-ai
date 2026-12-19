# Daily Summary — {Server Name} — {YYYY-MM-DD}

> **Type:** TEMPLATE → output: `{AGENT_REPORTS_DIR}/YYYY-MM/YYYY-MM-DD-00-summary.md` (or `reports/task/YYYY-MM/YYYY-MM-DD-00-summary-{server}.md` from the workspace)
> Written on days with more than one task on the server, or when the owner asks. Short: the owner should read it in two minutes.

| Field | Value |
|---|---|
| Server | `{server}` |
| Period | {YYYY-MM-DD 00:00–23:59 {TIMEZONE}} |
| Executor(s) | {…} |
| Overall | ✅ stable · ⚠️ degraded · ❌ incident |

## 1. Tasks

| Time | Task | App | Status | Report |
|---|---|---|---|---|
| {HH:MM} | {…} | `{app}` | SUCCESS | `YYYY-MM-DD-{slug}.md` |

## 2. Significant changes

- {version deployed, config changed, service added/removed}

## 3. Health (end of day)

| Metric | Start | End | Note |
|---|---|---|---|
| Disk `/` | {..%} | {..%} | |
| Memory available | | | |
| Load (15 min) | | | |
| Containers running / unhealthy | | | |
| Last backup OK | | {time} | |

## 4. Incidents and alerts

| Time | Alert / incident | Cause | Resolved | Report |
|---|---|---|---|---|
| | | | | |

## 5. Security events

{fail2ban bans count, unusual logins, scanner findings — or "none"}

## 6. Open issues

| Issue | Since | Waiting for | Next action |
|---|---|---|---|
| | | | |

## 7. Next steps

1. {…}
2. {…}
