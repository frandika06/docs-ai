# Maintenance Scope of Work — {Project Name} {YYYY}

> **Type:** TEMPLATE → output: `reports/maintenance/{YYYY}/scope-of-work.md`
> The yearly maintenance plan, derived from the contract (e.g. Terms of Reference / KAK) or drafted by the agent from the current state and approved by the owner. Replace every `{…}`. Write in `LANGUAGE` from `PROJECT_CONFIG.md`.

## General information

| Item | Value |
|---|---|
| Project | {project name} |
| Contract / budget year | {YYYY} |
| Reporting period | {month}–{month} {YYYY} (as stated in the contract) |
| Contract reference | {document name in referensi-data/, or "none"} |
| Responsible party | {company / team} |
| Status | Draft · Approved by owner on {YYYY-MM-DD} |

## 1. Background

{Why maintenance is needed this year: current condition, known problems, end-of-life components, upgrade needs, client requests.}

## 2. Objectives

1. {e.g. guarantee recoverable production data}
2. {e.g. upgrade runtime to a supported version}
3. {e.g. close high-risk security findings}

## 3. Scope

| Code | Scope | Target | Method | Deliverable | Verification |
|---|---|---|---|---|---|
| A | **Production backup (mandatory)** | full application and database backup | per `ai-rules/deployment/maintenance/backup-procedure.md` | backup set with checksums, stored locally and offsite | checksum match + restore test |
| B | {e.g. Security updates} | {OS and runtime patches} | {staged, outside business hours} | {patched servers} | {versions before/after, health checks} |
| C | {e.g. Framework upgrade} | {…} | {per `workflow/09-stack-upgrade.md` + release SOP} | {release v…} | {test suite, UAT} |
| D | {…} | | | | |

## 4. Approach

- Remote work over SSH within `SERVER_ACCESS`; code changes only through the repository and `workflow/03-release-sop.md`.
- Each step verified before the next; backup before every production change.
- Changes scheduled within the safe window: {e.g. after 17:00 {TIMEZONE}, not during exam periods}.

## 5. Timeline

| Scope | {Month 1} | {Month 2} | {Month 3} | {Month 4} |
|---|---|---|---|---|
| A — Backup | ■ | | | |
| B — {…} | | ■ | | |
| C — {…} | | | ■ | ■ |

## 6. Acceptance criteria

- [ ] {e.g. backup restorable, verified by restore test}
- [ ] {e.g. no critical/high vulnerabilities open on production}
- [ ] {e.g. all scope reports delivered}

## 7. Risks and mitigation

| Risk | Impact | Mitigation |
|---|---|---|
| {upgrade breaks a feature} | {downtime} | {staging test, rollback to previous tag} |
| {server not reachable — VPN/provider} | {delay} | {owner arranges access; schedule buffer} |

## 8. Attachments

- Backup procedure: `ai-rules/deployment/maintenance/backup-procedure.md`
- {contract / ToR reference}
