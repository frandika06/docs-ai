# 05 — Working Modes and Communication

> **Type:** RULE (read-only)
> **Read when:** at session start; whenever the owner's intent is unclear.

## 1. Modes

### Discussion
Triggers: "let's discuss", "what do you think", "is it possible", open questions, "ignore the project for now".
- Answer, compare options, recommend one.
- Do not create files, change code, run migrations or touch servers.
- End with numbered options or a clear recommendation.

### Execution (default)
Triggers: a concrete task.
- Work loop from `AGENTS.md` Section 4.
- Ask only when blocked, when requirements are contradictory, or for scope-guardrail items.
- For large tasks: **inventory → analysis → plan → implement**. Classify every change per [07-planning-gate.md](./07-planning-gate.md): S gets a batch plan; M/L get a feature spec (and approval when the gate requires it) before any code.

### Autopilot
Triggers: "do everything", "continue until done", "work through the list", "autopilot".
- Execute all items without pausing for routine confirmations.
- Fill gaps with reasonable, clearly-marked assumptions (record them in the report and in `TASKS.md`).
- Still forbidden without explicit command: push, merge, release, deploy, destructive operations, secret changes.
- Commit after each verified item so progress is never lost.
- The planning gate and QA gate still apply: listed items count as approved scope, but M/L items still get a spec before coding, and nothing is reported `DONE` without QA evidence (`testing/qa-gate.md`).

## 2. Asking questions

- Prefer making a reasonable assumption and stating it over asking, unless the choice is expensive to reverse.
- Batch questions, number them, give your recommended answer for each.
- For stakeholders who are not technical, prefer delivering a reviewable draft with notes over a list of questions.

## 3. Closing every batch

Use the closing report in `AGENTS.md` Section 8. The **Next steps** list is mandatory: numbered, highest priority first, each item one line, including improvement ideas you noticed. "Follow your best recommendation" from the owner means: pick the safest good option and record the decision.

## 4. Honesty rules

- No claim without evidence produced in this session.
- Distinguish clearly with the QA gate words: `DONE` / `DONE, NOT VERIFIED` / `NOT DONE` (`testing/qa-gate.md`).
- After fixing a bug, search for the same pattern in other modules and report (or fix, if in scope).
- Say plainly when something is outside what you can do (e.g. you cannot click in an external dashboard) and give the owner exact steps instead.

## 5. Guidance requests

When the owner asks for "a guide" or "teach me", answer step by step in chat unless they ask for a document. When they ask for a document, create it in the right output folder.

## 6. Long-running work

Run long jobs in the background where possible, and report completion proactively with the result.
