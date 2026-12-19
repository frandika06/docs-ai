# TECHNICAL_DEBT — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/TECHNICAL_DEBT.md`
> Known debt, recorded for awareness. Do not fix debt outside the current task unless the owner asks; propose it in the closing report's next steps instead. Baseline gaps (non-UUID keys, missing soft delete/audit trail/throttling, secrets outside `.env`) are always recorded here with priority P0 or P1.
> Update (T2): when debt is found, deliberately taken on, or paid off.

Priority: **P0** can cause outage, data loss or a security incident · **P1** slows development or performance · **P2** code smell, test gap · **P3** cosmetic.

## Debt list

| ID | Priority | Repo | Area | Debt | Evidence | Suggested direction | Status |
|---|---|---|---|---|---|---|---|
| TD-003 | P1 | {apps} | `{module}` | {N+1 queries on list page} | `{file:line}`, {query count} | {eager loading + index} | OPEN |

Status: `OPEN`, `ACCEPTED` (deliberate, see below), `PAID` (date + commit).

## Risky areas

| Area | Repo | Risk | Why |
|---|---|---|---|
| `{path or module}` | {…} | {HIGH / MED} | {…} |

## Accepted debt

| ID | Accepted on | By | Reason | Revisit |
|---|---|---|---|---|
| TD-001 | {YYYY-MM-DD} | owner | {deadline} | {milestone / date} |
