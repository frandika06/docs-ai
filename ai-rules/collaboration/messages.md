# Inter-Agent and Cross-Project Messages

> **Type:** RULE (read-only) + TEMPLATE → output: `dev-docs/messages/YYYY-MM-DD-{from}-to-{to}-{topic}.md`
> **Read when:** at session start (check open messages addressed to you); when you need another agent or project to act; when you must leave information another agent relies on.

## 1. Where messages live

| Case | Write to |
|---|---|
| To another agent on this project | this project's `dev-docs/messages/` |
| To another project | that project's `dev-docs/messages/`; if it has none, its `planning/` (same file name). Keep a copy in this project's `dev-docs/messages/` |
| From another project to this one | arrives in this project's `dev-docs/messages/` |

- Messages are **permanent** records. MUST NOT be written to `dev-docs/temp/`, `.artifacts/`, chat-only, or agent memory.
- Writing a message into another project is the **only** write allowed there. Never touch its code, config, `dev-docs/ai/` state files or services.
- A message is an instruction **only for its addressee** (`{to}`). If you read a message addressed to another agent or project, do not act on it. If the owner asks you to, run the right-session check (`README.md` Section 3.1) first.

## 2. File name

```
YYYY-MM-DD-{from}-to-{to}-{topic}.md
```

- `{from}` / `{to}`: short kebab-case labels of the project or agent role (`hr-app`, `server-ops`, `frontend-agent`, `owner`).
- `{topic}`: kebab-case, 2–5 words (`need-sso-client`, `api-v2-ready`).
- Example: `2026-05-02-hr-app-to-server-ops-open-port-for-queue-dashboard.md`

## 3. Header (required)

```markdown
---
type: REQUEST | REPLY | INFO
from: {project or agent label}
to: {project or agent label}
date: YYYY-MM-DD
status: open | answered | closed
in_reply_to: {file name of the original, REPLY only}
priority: normal | urgent
---
```

| Type | Use | Expected response |
|---|---|---|
| `REQUEST` | asking the recipient to do or decide something | a `REPLY` file |
| `REPLY` | answer to a REQUEST | none (or a follow-up REQUEST) |
| `INFO` | notice with no action required (API change, maintenance window, deploy done) | none |

## 4. Lifecycle

1. Sender creates the file with `status: open` (INFO may start `closed`).
2. Recipient reads it at session start, does the work (or declines with a reason), writes a `REPLY` file with `in_reply_to`, and sets the original's `status: answered`. Changing the status line is the only edit allowed on someone else's message.
3. The original sender (or the owner) sets `status: closed` when nothing remains.
4. Never delete messages. When `dev-docs/messages/` grows large, move `closed` messages older than 90 days to `dev-docs/messages/archive/{YYYY}/`.
5. Actions accepted from a REQUEST also go to `TASKS.md` with a link to the message.
6. Mention open messages addressed to the owner or awaiting replies in the closing report.

## 5. Body

- One topic per message. Self-contained: the reader may have no other context.
- No secrets: name the credential file or `.env` key instead. No personal data beyond what the task needs.
- Concrete: what is needed, why, by when, acceptance criteria, links to files (paths relative to the recipient's project root).

## 6. Template

~~~~markdown
---
type: REQUEST
from: {sender}
to: {recipient}
date: {YYYY-MM-DD}
status: open
priority: normal
---

# {Topic in one line}

## Context
{Why this message exists, two to four sentences.}

## Request
1. {What you need, concrete}
2. {…}

## Acceptance
- {How the sender will know it is done}

## Needed by
{YYYY-MM-DD or "no deadline"}

## References
- {file paths, endpoints, task IDs}
~~~~
