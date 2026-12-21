# QA Gate and Definition of Done

> **Type:** RULE (read-only)
> **Read when:** before saying a task is done, passing, fixed or ready; before every commit of a feature or fix; when writing the closing report or a task report.

An agent MUST NOT say "done", "pass", "fixed", "works" or "ready" unless this gate is met with evidence produced in the current session. How to run tests: [README.md](./README.md). Self-UAT and browser checks: [uat.md](./uat.md).

## 1. Status vocabulary (use exactly these words)

**Per check / acceptance criterion**

| Status | Meaning |
|---|---|
| `PASS` | The check ran in this session and the result matched the expectation. Evidence attached. |
| `FAIL` | The check ran and the result did not match. |
| `BLOCKED` | The check could not run because of something outside the agent's control (missing access, service down, missing data). Reason stated. |
| `NOT TESTED` | The check was not run. Reason stated. Never hidden or omitted. |

**Per task**

| Status | Allowed when |
|---|---|
| `DONE` | Every acceptance criterion is `PASS` and the Definition of Done (Section 3) is met |
| `DONE, NOT VERIFIED` | Code is complete but at least one check is `BLOCKED` or `NOT TESTED`; the list of unverified items is given |
| `NOT DONE` | Any `FAIL`, or work is incomplete |

Words like "should work", "probably fixed", "looks good" are not statuses. Do not use them in place of a check.

## 2. Tests ship with the code

1. Every M/L change (`workflow/07-planning-gate.md`) ships with automated tests in the same batch. Tests written "later" do not count.
2. Minimum per feature (from [README.md](./README.md) Section 2): success path, validation failure, unauthorised role (403), unauthenticated (401/redirect), and side effects (audit trail row, soft delete, queued notification, file stored privately).
3. **Every bug fix starts with a reproduction**: a test (or, if impossible, a recorded manual step) that fails before the fix and passes after it.
4. Each `AC-n` in the feature spec is mapped to at least one test or recorded check.
5. Coverage: new and changed code SHOULD reach `COVERAGE_MIN_CHANGED` (`PROJECT_CONFIG.md`, default 80%) when the stack reports coverage. A lower number is reported, not hidden.
6. A failing test is never skipped, deleted or weakened to pass the gate. If the test itself is wrong, fix it and explain why in the commit body.

## 3. Definition of Done (feature or fix)

All items are required unless marked "if applicable". An item that does not apply is written as `n/a` with a reason, not dropped.

**Planning**
- [ ] Spec exists and is approved (M/L), or a batch plan was given (S)
- [ ] Built scope matches the spec; differences are listed

**Code**
- [ ] Follows `coding-standards/` (structure per module, grouped routes, layers, size limits)
- [ ] Data model baseline: UUID keys, soft delete, audit columns, audit trail (if the change touches data)
- [ ] API responses and errors per `coding-standards/13-api-standards.md` (if applicable)
- [ ] Errors handled and logged per `coding-standards/14-logging-and-errors.md`
- [ ] Security baseline items relevant to the change (`security/part-i-security-pre-merge-checklist.md`)
- [ ] No debug output, commented-out code, stray `TODO` without a `TECHNICAL_DEBT.md` entry, or hard-coded secrets
- [ ] No `TODO-DATA` placeholder in anything final (production seeders, client documents, reports, release); placeholders in drafts or demo data are listed in `KNOWN_ISSUES.md`

**Verification**
- [ ] New tests written per Section 2, and they pass
- [ ] Tests of every touched module pass; lint and type/static checks pass; build passes (if applicable)
- [ ] Migrations run up and down on the test database (if applicable)
- [ ] Self-UAT per [uat.md](./uat.md): each affected role, success and failure paths, side effects checked in the database
- [ ] Browser check of changed screens: zero console errors, 3 widths (if UI changed)
- [ ] Regression: related flows that share the changed code still work

**Documentation**
- [ ] Documentation tier updated (`workflow/06-documentation-sync.md`)
- [ ] `bash ai-rules/tools/check.sh` has no `FAIL` (warnings explained)
- [ ] Spec result table filled (M/L)

## 4. Evidence

Evidence is something produced in this session that another person can check:

| Kind | Example |
|---|---|
| Command result | `TEST_CMD --filter=Invoice` → `24 passed, 0 failed (3.1s)` |
| HTTP check | `POST /api/v1/invoices` as `viewer` → `403 FORBIDDEN` |
| Database check | `audit_logs` row with `event=invoice.deleted`, `invoices.deleted_at` set |
| Screenshot | `.artifacts/2026-04-17/invoice-create-mobile.png` |
| Static check | `LINT_CMD` → `0 errors` |
| Workspace check | `bash ai-rules/tools/check.sh` → `0 fail, 0 warn` |

Never paste secrets or real personal data as evidence. Summarise long output; keep the counts and failures.

## 5. Reporting format

Use this table in the closing report (`AGENTS.md` Section 8, Verification) and in the task report (`reports-templates/task-report-template.md`, Section 5):

| Check | Status | Evidence |
|---|---|---|
| AC-1 create invoice (admin) | PASS | feature test `CreateInvoiceTest` + `.artifacts/…/create.png` |
| AC-3 viewer cannot delete | PASS | `DELETE /invoices/{id}` → 403 |
| Export to Excel | NOT TESTED | queue worker not running locally; owner to check on staging |
| Full suite | PASS | `TEST_CMD` → 412 passed |

End with the task status from Section 1: `DONE`, `DONE, NOT VERIFIED` (list the items) or `NOT DONE` (list the failures).

## 6. When the gate fails

1. `FAIL`: stop, fix, re-run the failed check and the tests of the touched modules. Do not commit a known failure to `dev` unless the owner agrees; if so, the commit body says what fails.
2. `BLOCKED`: say what is needed to unblock (access, data, service) and who can provide it.
3. Three fix attempts without progress on the same failure: stop, report what was tried, and propose options instead of continuing to guess.
4. **Gates read the exit status of the check itself.** Never chain `test-cmd | grep "Tests:" && git push` or `check.sh | tail -1 && git commit`. A pipeline returns the status of its last command, so a failing run still continues. Capture the status, then act only when it is zero:
   ```bash
   out="$(bash ai-rules/tools/check.sh staged secrets)"; rc=$?; echo "$out" | tail -3
   [ "$rc" -eq 0 ] && git commit -m "..."
   ```
   The same applies to `TEST_CMD` before a push or release. In zsh, do not name the variable `status`: it is read-only. A false positive is fixed by changing the code or test so the pattern no longer matches. It is never fixed by bypassing the gate.
