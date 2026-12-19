# Audit Report Template

> **Type:** TEMPLATE → output: `reports/audit/YYYY-MM-DD-{module|topic}.md`
> **Read when:** the owner asks for an audit, review, assessment, pentest of the project's own application, or a go-live / readiness check.

## 1. Audit types

| Type | Question it answers | Typical inputs |
|---|---|---|
| `functional` | Does the module do what `planning/` says, for every role? | PRD, module docs, UAT per role (`testing/uat.md`) |
| `security` | Self-assessment / gray-box penetration test of **our own** app against the baseline | `security/README.md`, `security/part-r-standards-mapping.md`, source code, test accounts |
| `readiness` | Can it go live / be handed over / survive the coming peak? | release SOP go-live list, operations docs, backups, monitoring, load test |
| `code` | Structure, standards, debt | `coding-standards/CODING_STANDARDS.md` |

## 2. Rules

1. **Scope first.** State target (module, URL, environment, commit/tag), period and type. Test only systems this project owns.
2. **Security testing** runs against local or staging. Testing production requires explicit owner approval naming the window; never run destructive payloads, denial-of-service or mass data extraction against production.
3. **Use test accounts** (one per role, `dev-docs/ai/TEST_ACCOUNTS.md`), never real users' or the owner's personal accounts.
4. **Every finding has evidence**: request/response excerpt, screenshot path in `.artifacts/`, file and line, or command output. Mask secrets and personal data.
5. **Severity** uses the scale below; security findings also cite the baseline reference (OWASP Top 10 / API Top 10 / ASVS requirement / ISO 27001 Annex A control).
6. **Status is only `Fixed` with re-test evidence.** After fixing a finding, search the codebase for the same pattern and record the result.
7. The audit file is internal. An external version follows `external-package.md` (remove exploit detail the recipient does not need).

| Severity | Meaning |
|---|---|
| Critical | Exploitable now; data breach, takeover or outage likely. Fix before anything else; owner informed immediately |
| High | Serious impact or easy exploitation; fix before next release |
| Medium | Limited impact or needs preconditions; schedule |
| Low | Hardening, best practice |
| Info | Observation, no direct risk |

Status values: `Open` · `In progress` · `Fixed` (re-tested) · `Accepted risk` (owner decision, dated) · `False positive`.

---

~~~~markdown
---
date: {YYYY-MM-DD}
type: {functional | security | readiness | code}
target: {module / app / URL}
environment: {local | staging | production (approved YYYY-MM-DD)}
version: {tag or commit}
auditor: {owner / agent role}
---

# {Audit title}

## 1. Summary

{Three to five sentences: scope, overall verdict, counts per severity, top risks.}

| Critical | High | Medium | Low | Info |
|---|---|---|---|---|
| {0} | {0} | {0} | {0} | {0} |

Verdict: {ready / ready with conditions / not ready}

## 2. Scope and method

- In scope: {modules, endpoints, roles}
- Out of scope: {...}
- Method: {checklist used, tools, manual tests, roles tested}
- Accounts: {roles from TEST_ACCOUNTS.md}

## 3. Findings

| ID | Severity | Area | Finding | Evidence | Reference | Fix | Status |
|---|---|---|---|---|---|---|---|
| F-01 | {High} | {auth} | {Login has no lockout} | {.artifacts/audit-YYYY-MM-DD/f01.png; 20 attempts accepted} | {ASVS: Authentication; A07:2025} | {Throttle per PROJECT_CONFIG} | {Open} |

### F-01 {Title}

- **Description:** {what and where}
- **Impact:** {what an attacker / user could do}
- **Reproduction:** {numbered steps}
- **Recommendation:** {fix}
- **Re-test:** {date, result, evidence}
- **Same pattern elsewhere:** {searched where, result}

## 4. Checklist results

| Item | Result | Note |
|---|---|---|
| {e.g. Security headers present} | ✅ / ❌ / N/A | |

## 5. Follow-up

1. {Prioritised action, owner, target date}
~~~~
