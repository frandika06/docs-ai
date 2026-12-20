# {Task Title}

> **Type:** TEMPLATE → output: `{AGENT_REPORTS_DIR}/YYYY-MM/YYYY-MM-DD-{slug}.md` (agent on the server) or `reports/task/YYYY-MM/YYYY-MM-DD-{slug}.md` (agent in the workspace, over SSH)
> One report per task, written before the session ends. Descriptive and technical: a reader must understand what happened, why, and what it changed — not just a command dump. No secret values. Times with zone.

| Field | Value |
|---|---|
| Date / time | {YYYY-MM-DD HH:MM {TIMEZONE}} – {HH:MM} |
| Server | `{server}` |
| App(s) | `{app}` / host-wide |
| Executor | {agent name / person} |
| Requested by | {owner — quote of the instruction, short} |
| Approval | {not needed / "approved {operation}" by {name} at {time}} |
| Type | change · deploy · incident · investigation · maintenance · cve |
| Status | DONE · DONE, NOT VERIFIED · NOT DONE · ROLLED BACK |

## 1. Background and goal

{Why this task: problem, request, alert. What success looks like.}

## 2. Before

```
{relevant state: docker ps / systemctl status / versions / df -h / config excerpt}
```

Issues observed: {bullets}

## 3. Plan

- Approach and why: {…}
- Risks and how they were handled: {…}
- Backup taken: `{path}` ({size}, sha256 `{first 12 chars}`) / not needed because {…}
- Rollback prepared: {…}

## 4. Execution

1. **{Step}** — {what and why}
   ```bash
   {command}
   ```
   ```
   {relevant output}
   ```
2. **{Step}** — {…}

Config changes (before → after):

```diff
- {old line}
+ {new line}
```

Errors met and how they were solved: {…}

## 5. After and evidence

```
{docker ps / systemctl status / curl -fsS …/health / ss -tlnp / resource usage}
```

| Check | Result |
|---|---|
| Target app health | ✅ / ❌ |
| Other apps on host healthy | ✅ / ❌ |
| Error log clean (last 10 min) | ✅ / ❌ |

## 6. Impact

| Area | Impact |
|---|---|
| Users | {downtime minutes / none} |
| Other apps / services | {…} |
| Performance | {…} |
| Security | {…} |

## 7. Remaining risk and monitoring

{What could still go wrong; what to watch and for how long.}

## 8. Rollback

```bash
{exact commands to return to the "before" state}
```

## 9. Incident details (incidents only)

| Detected | Resolved | Duration | Root cause category | Data loss |
|---|---|---|---|---|
| {time} | {time} | {min} | provider · network · our app · our config · capacity · security · unknown | none / {window} |

## 10. Docs updated

- [ ] `changelog.md` (infra) · [ ] `troubleshooting.md` · [ ] `tech-stack/{…}.md` · [ ] `operations/{…}.md` · [ ] none — reason: {…}

## 11. Next steps

1. {highest priority}
2. {…}
