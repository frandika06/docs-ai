# Legacy System Audit — {Legacy System Name}

> **Type:** TEMPLATE → output: `revamp/old-system.md` (one per source system in a merger: `revamp/old-system-{name}.md`)
> What the existing system does and how, written before new code. Sources: code in `old_apps/{name}/` (read-only), database dump in `backup/db/` (never in a repo), stakeholder material in `referensi-data/`.
> Record facts only; anything not verified by running the system is marked **Assumption (from code reading)**. No credentials, hostnames or personal data.

## 1. Identity

| Item | Value |
|---|---|
| Name | {…} |
| Built / last major change | {YYYY} / {YYYY} |
| Code location | `old_apps/{name}/` |
| Database dump | `backup/db/{name}-{YYYY-MM-DD}.sql.gz` ({size}) |
| Type | {monolith / fullstack / other} |
| Still in production | {yes / no}; users: {approx.} |

## 2. Stack

| Layer | Technology | Version | Supported upstream |
|---|---|---|---|
| Backend | {…} | {…} | ✅ / ❌ |
| Frontend | {…} | {…} | |
| Database | {…} | {…} | |
| Runtime / web server | {…} | {…} | |

## 3. Features

| # | Module / feature | Used | Users | Pain level | Notes |
|---|---|---|---|---|---|
| 1 | {…} | {active / rarely / unused} | {roles} | {low / med / high} | {…} |

## 4. Data

| Table | Rows (approx.) | Critical | PII | Notes |
|---|---|---|---|---|
| `{table}` | {…} | ✅ | ✅ / ❌ | {ID type, encoding issues, orphan rows} |

Total size: {…}. Character set / collation: {…}. ID style: {integer auto-increment / other}.

## 5. Architecture

{Pattern, directory layout summary, where business logic lives, background jobs, cron.}

| Dependency | Version | Purpose | Replace with |
|---|---|---|---|
| {…} | {…} | {…} | {…} |

## 6. Security findings

| Finding | Severity | Note for the new system |
|---|---|---|
| {e.g. MD5 password hashes} | High | force reset / rehash on first login |
| {e.g. uploads publicly reachable} | High | private storage + authorised route |

## 7. Integrations

| Integration | Type | Critical | Notes |
|---|---|---|---|
| {…} | {API / SMTP / SSO / file drop} | ✅ / ❌ | {…} |

## 8. Pain points and reasons for the revamp

| # | Pain point | Impact | Priority |
|---|---|---|---|
| 1 | {…} | {…} | {…} |

Why rebuild rather than refactor: {…}

## 9. Users and stakeholders

| Role | Count | Critical needs |
|---|---|---|
| {…} | {…} | {…} |
