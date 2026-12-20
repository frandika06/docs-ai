# Agent Task Log — {Server Name}

> **Type:** TEMPLATE → output: `{AGENT_REPORTS_DIR}/changelog.md`
> Index of every task done on this server by agents or people, newest first, one line per task. Details live in the linked report. Read the latest entries at the start of every session to see whether someone else is working on the host. At the start of each year, move the previous year's lines to `changelog-{YYYY}.md`.

## Format

`| YYYY-MM-DD HH:MM | executor | app | task | status | report |`

Status: `DONE` · `DONE, NOT VERIFIED` · `NOT DONE` · `ROLLED BACK` · `IN_PROGRESS` (write this line when starting a long or risky task; update it when done).

## Log

| Date / time ({TIMEZONE}) | Executor | App | Task | Status | Report |
|---|---|---|---|---|---|
| {YYYY-MM-DD HH:MM} | {agent / person} | host | Initial documentation and agent setup | SUCCESS | [{YYYY-MM}/{YYYY-MM-DD}-initial-setup.md]({YYYY-MM}/{YYYY-MM-DD}-initial-setup.md) |
