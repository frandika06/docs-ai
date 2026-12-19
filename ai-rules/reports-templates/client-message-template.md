# Client Message Template

> **Type:** TEMPLATE → output: printed in chat for the owner to copy, and stored in the task report (section "Client message")
> **Read when:** after each delivery or release that users or stakeholders will notice.

## Rules

1. Plain text only: no markdown, no tables, no code blocks inside the message. It must paste cleanly into chat apps and email.
2. Short: 3–10 lines. Non-technical. Describe effects for users, not implementation.
3. Say what changed, what the reader needs to do (if anything), and where to check.
4. No internal names (repos, branches, servers, tools), no commit hashes, no mention of AI.
5. Language and tone: `LANGUAGE` from `PROJECT_CONFIG.md`, polite and neutral; follow any tone rule in `STANDING_RULES.md`.
6. Never claim something is live unless the release was verified (smoke test passed).

## Template

```text
{Greeting},

{The system name} has been updated today ({date}{, time if relevant}).

What's new:
1. {Change in user terms}
2. {Change in user terms}

{What users need to do, e.g. "No action needed." or "Please log in again."}
{Where to check, e.g. "You can see it in menu Reports > Monthly."}

{Closing, sender name}
```

## Example

```text
Good afternoon,

The HR application has been updated today (17 April).

What's new:
1. Contract renewal reminders are now sent 30 days before a contract ends.
2. The employee list can be exported to Excel.

No action is needed. The reminders appear on the dashboard for HR admins.

Thank you.
```
