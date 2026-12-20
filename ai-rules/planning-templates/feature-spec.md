# Feature Spec — {Feature Name}

> **Type:** TEMPLATE → output: `planning/features/YYYY-MM-DD-{slug}.md`
> Required for class M and L changes before coding (`workflow/07-planning-gate.md`). Keep it to about one page; link to planning files instead of copying them.

| Item | Value |
|---|---|
| Class | {M / L} |
| Status | {Draft / Approved / In progress / Done / Partially done / Cancelled} |
| Approval | {Approved by owner on YYYY-MM-DD (chat) / Spec waived by owner on YYYY-MM-DD} |
| Source | {REQ-xxx / US-xxx / owner's words, YYYY-MM-DD} |
| Module(s) | {module} → `dev-docs/modules/{module}/` |
| Repo(s) | {apps / backend / frontend} |

## 1. Goal

{1–3 sentences: what problem this solves and for whom.}

## 2. Scope

**In scope**
- {…}

**Out of scope**
- {…}

## 3. Roles and permissions

| Role | Can | New permission |
|---|---|---|
| {role} | {view / create / update / delete / approve / export} | `{module}.{action}` |

## 4. Acceptance criteria

| ID | Criterion (testable) | Type |
|---|---|---|
| AC-1 | {Given …, when …, then …} | success |
| AC-2 | {Invalid input … shows field errors, nothing is saved} | failure |
| AC-3 | {Role without `{module}.{action}` gets 403 / hidden menu} | authorisation |
| AC-4 | {Delete is a soft delete and writes an audit trail row} | data |

## 5. Data changes

| Table | Change | Notes |
|---|---|---|
| `{table}` | {new / add column / index} | UUIDv7 PK, soft delete, audit columns, FK constraints |

Migration rollback: {how}. Existing data affected: {none / backfill plan}.

## 6. Routes / API

| Method | Path | Name | Permission |
|---|---|---|---|
| GET | `/{prefix}` · `/api/v1/{prefix}` | `{module}.index` | `{module}.view` |

## 7. UI

- Screens: {list}; states: empty, loading, error, no permission
- Follows `coding-standards/15-ui-ux-standards.md`; checked at 3 widths

## 8. Security

- Relevant parts: {C, D, G, H, …} · Throttling: {which endpoints} · PII: {fields, masking} · Uploads: {rules}

## 9. Test plan

| AC | Test | Layer |
|---|---|---|
| AC-1 | `{tests/Feature/{Module}/CreateXTest}` | feature |
| AC-3 | `{tests/Feature/{Module}/AuthorisationTest}` | feature |
| AC-1 | browser check as `{role}` | browser |

## 10. Risks and rollout

- {risk → mitigation}
- {feature flag / migration order / backward compatibility}

## 11. Assumptions and open questions

- Assumption: {…} — confirmed by owner {yes / pending}

## 12. Result (filled after the work)

| AC | Status | Evidence |
|---|---|---|
| AC-1 | {PASS / FAIL / BLOCKED / NOT TESTED} | {command output summary, screenshot path} |

Commits: {hashes}. Remaining work: {…}
