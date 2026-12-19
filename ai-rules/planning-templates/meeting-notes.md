# Meeting — {Topic} ({YYYY-MM-DD})

> **Type:** TEMPLATE → output: `planning/meetings/YYYY-MM-DD-{topic}.md`
> The agent's summary of a meeting. Raw material (recordings, transcripts, the owner's notes) stays in `referensi-data/meetings/` and is read-only. After writing the summary, copy every request to `planning/requests-log.md` and every decision to `planning/decisions-log.md` in the same batch.
> Use names and roles only as needed for accountability; do not copy personal data (phone numbers, ID numbers) into this file.

| Item | Value |
|---|---|
| Date / time | {YYYY-MM-DD HH:mm} ({TIMEZONE}) |
| Participants | {name — role}, {name — role} |
| Raw source | `referensi-data/meetings/{file}` |
| Summary written by | {agent} on {YYYY-MM-DD} |

## 1. Summary

{3–6 sentences: purpose of the meeting and the outcome.}

## 2. Decisions

| # | Decision | Decided by | Logged as |
|---|---|---|---|
| 1 | {…} | {…} | DEC-{nnn} |

## 3. Requests

| # | Request | Requested by | Logged as |
|---|---|---|---|
| 1 | {…} | {…} | REQ-{nnn} |

## 4. Action items

| # | Action | Owner | Due | Task |
|---|---|---|---|---|
| 1 | {…} | {person / agent} | {YYYY-MM-DD} | TASK-{nnn} |

## 5. Open questions

- {question} — waiting for {who}

## 6. Uncertain points

Items the agent could not resolve from the raw source (unclear audio, conflicting statements). Confirm with the owner before acting.

- {…}
