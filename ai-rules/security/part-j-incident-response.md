# Part J — Incident Response and Vulnerability Advisories

> **Type:** RULE (read-only)
> **Read when:** a breach or compromise is suspected, a secret has leaked, production behaves suspiciously, or a CVE/advisory affects the stack.

## 1. Severity

| Level | Examples | Act within |
|---|---|---|
| Critical | Data breach, production compromise, ransomware, leaked production secret, actively exploited CVE in the stack | Immediately — tell the owner now |
| High | Unauthorised access, privilege escalation, exposed admin panel, critical CVE with public exploit | 1 hour |
| Medium | Suspicious activity, brute-force waves, policy violation, high CVE without known exploit | Same day |
| Low | Informational events, low CVEs | Next planned batch |

## 2. Response steps

Agents act only within `SERVER_ACCESS` and with owner approval for any production change (`AGENTS.md` 2.4). Never lock out the current access path while containing.

1. **Report** — tell the owner immediately: what was observed, evidence, suspected scope, recommended first action. Do not wait to finish the investigation.
2. **Preserve evidence** — copy relevant logs, audit entries and timestamps to `.artifacts/incident-{YYYY-MM-DD}/` before changing anything, and reference them from the incident report (Section 5). Do not include secret values.
3. **Contain** (owner-approved) — revoke/rotate leaked credentials, disable compromised accounts, block abusive IPs, take the affected feature offline or enable maintenance mode.
4. **Eradicate** — fix the root cause (patch, config, code), remove backdoors, review for persistence (cron, users, SSH keys, web shells).
5. **Recover** — restore from a known-good backup if integrity is in doubt (Part L), verify, monitor closely for 72 hours.
6. **Notify** — if personal data is affected, the owner decides on notifying authorities and data subjects within the deadline of the applicable law (often 72 hours from awareness). Prepare the facts: data categories, number of subjects, consequences, measures taken.
7. **Learn** — incident report with timeline, root cause, impact, fixes, and follow-up tasks; update controls/checklists.

## 3. Leaked secret playbook

1. Rotate the secret at the provider first (new value into `.env` / `prod-docs/credentials/`), then deploy.
2. Revoke the old value; check provider logs for use since the leak.
3. Remove from history only after rotation (`git filter-repo` on a coordinated basis — owner approval, force-push rules in `workflow/01-git-branching.md`).
4. Record in the incident report by key name only.

## 4. CVE / advisory response

When a vulnerability advisory affects a component in use (framework, language runtime, web server, database, OS package, container base image, library):

1. Identify affected projects/servers and versions (lock files, `--version`, package manager).
2. Rate exposure: reachable from the internet? exploit public? mitigations in place?
3. Patch on `dev` → test → release via `workflow/03-release-sop.md` (hotfix if Critical/High).
4. For servers, follow the cross-server advisory playbook in `server-ops/README.md` and produce an affected/patched matrix report.
5. Record the advisory ID, decision and date in the report; temporary mitigations and accepted risks go to `KNOWN_ISSUES.md` with a due date.

## 5. Incident report

Path: `reports/task/YYYY-MM/YYYY-MM-DD-incident-{slug}.md` (format: `reports-templates/README.md`). Minimum sections: summary, timeline (with `TIMEZONE`), impact, root cause, actions taken, evidence references, follow-ups, notification decision.

---
Back to [Security Baseline](./README.md)
