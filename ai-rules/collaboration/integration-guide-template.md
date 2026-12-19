# Integration Guide Template (for Apps and Agents Consuming This App)

> **Type:** TEMPLATE → output: `dev-docs/integrations/consumers/{consumer-app}.md` (copy to the consumer's `dev-docs/messages/` as an INFO message when issued)
> **Read when:** another application or agent needs to call this application's API, receive its webhooks or read its data.

## Rules

1. **One credential per consuming app** (API token, OAuth client, service account). Never share one token between apps; never reuse a human user's credentials.
2. **Least privilege**: grant only the scopes the consumer needs; read-only by default.
3. **Expiry and revocation**: every credential has an expiry or review date and can be revoked without affecting other consumers. Record issue/rotation/revocation in the log below.
4. **Secret values are never in this guide or in messages.** Store them in `prod-docs/credentials/{consumer-app}.md` and deliver them to the consumer's owner through the channel the owner chooses; the consumer keeps them in its `.env`.
5. Throttling, audit trail and the API security baseline apply to integration traffic (`security/README.md`).
6. Breaking changes are announced to every consumer with an INFO message before release, with a migration window.

---

~~~~markdown
# Integration Guide — {Consumer App} → {This App}

| Item | Value |
|---|---|
| Consumer | {app / agent, owner role} |
| Purpose | {what the consumer does with this app} |
| Environments | {staging base URL} · {production base URL} |
| Auth method | {Bearer token / OAuth2 client credentials / HMAC-signed webhook} |
| Credential | `prod-docs/credentials/{consumer-app}.md` (value never here) |
| Scopes | {e.g. employees:read, attendance:read} |
| Expiry / review | {YYYY-MM-DD} |
| Rate limit | {e.g. 60/min} |
| Contact | {role} via `dev-docs/messages/` |

## Endpoints / events

| Method | Path / event | Scope | Purpose | Notes |
|---|---|---|---|---|
| GET | /api/v1/{resource} | {scope} | {…} | paginated, filters: {…} |

## Request and response examples

```http
GET /api/v1/{resource}?page=1
Authorization: Bearer <token from consumer .env: {KEY_NAME}>
Accept: application/json
```

```json
{ "data": [ { "id": "{uuid}", "...": "..." } ], "meta": { "page": 1 } }
```

## Errors

| Status | Meaning | Consumer action |
|---|---|---|
| 401 | missing/expired token | rotate via owner |
| 403 | scope not granted | request scope (message) |
| 422 | validation error | fix payload |
| 429 | rate limit | back off, retry after `Retry-After` |

## Credential log

| Date | Action (issued / rotated / scope changed / revoked) | By | Reason |
|---|---|---|---|
~~~~
