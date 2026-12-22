# STANDING_RULES.md — {Project Name}

> **Type:** TEMPLATE → output: `dev-docs/ai/STANDING_RULES.md`
> The owner's permanent decisions for this project. Read at the start of every session. Precedence: above `PROJECT_CONFIG.md` and `ai-rules/`, below a direct instruction in the current conversation.

## How to maintain this file

- When the owner says "from now on…", "always…", "never…", "remember…", add a rule here **in the same batch**. Do not rely on agent memory.
- One rule per line, imperative, testable. Include the date and a short reason.
- If a rule overrides something in `ai-rules/`, name the overridden file.
- Never delete a rule silently. Mark it `RETIRED (YYYY-MM-DD): reason`.
- Do not store secrets here.

## Rules

| ID | Date | Rule | Overrides | Reason |
|---|---|---|---|---|
| SR-001 | {YYYY-MM-DD} | {e.g. All UI text uses formal Indonesian; avoid technical terms in user-facing messages.} | — | {owner request} |
| SR-002 | {YYYY-MM-DD} | {e.g. Releases only after 17:00 local time; the app is used for exams during the day.} | `workflow/03-release-sop.md` freeze window | {usage pattern} |
| SR-003 | {YYYY-MM-DD} | {e.g. Admins of a module have the same rights as Super Admin inside that module, except integration settings.} | — | {owner decision} |

## Who else pushes (remote sync check before every commit)

Platforms, cloud agents, bots and teammates that commit and push to this project's branches outside the agent's session. With any entry here, run `bash ai-rules/tools/check.sh remote` before every commit, not only at session start (`workflow/01-git-branching.md` §2, §3.1).

| Pusher | Branches | When it pushes |
|---|---|---|
| {e.g. vibe-coding platform (cloud agent)} | {dev} | {a checkpoint commit + push after each agent run} |
| {e.g. owner's laptop agent} | {dev} | {when the owner asks} |

## Reference projects (read-only pattern sources)

| Project | Path or repo | Reuse for |
|---|---|---|
| {name} | {path} | {e.g. notification module, admin console layout} |

## Retired rules

| ID | Retired on | Reason |
|---|---|---|
