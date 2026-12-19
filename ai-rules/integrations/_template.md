# Integration — {Service Name}

> **Type:** TEMPLATE → output: `dev-docs/integrations/{service}.md`
> A versioned notebook for one external service: what we need from it, how we get it, and what happens when it fails. Never record secret values — key names and their location only.
> Update: add a row to Section 2 for every change in the provider's API or in how we use it; keep the newest version on top.

## 1. Identity

| Item | Value |
|---|---|
| Provider / owner | {vendor or internal team} |
| Purpose | {what the project uses it for} |
| Modules using it | `{module}`, … |
| Criticality | {HIGH: blocks core flows / MED / LOW} |
| Provider docs | `{URL}` or `referensi-data/vendor-docs/{file}` |
| Contact / support | {role or channel — no personal phone numbers} |
| Environments | sandbox: `{base URL}` · production: `{base URL}` |
| Package / client | `{package}` · code: `{path to client class}` |

## 2. Notebook versions

| Version | Date | Provider API version | Change | Verified by |
|---|---|---|---|---|
| 3 | {YYYY-MM-DD} | {v2.1} | {new field `x` in response; switched to cursor pagination} | {test / sandbox call on date} |
| 2 | {YYYY-MM-DD} | {v2.0} | {…} | {…} |
| 1 | {YYYY-MM-DD} | {v2.0} | initial | {…} |

## 3. Authentication

| Item | Value |
|---|---|
| Method | {OAuth2 client credentials / OIDC / API key header / mTLS / basic / IP allow-list} |
| Secrets location | `.env`: `{SERVICE_CLIENT_ID}`, `{SERVICE_CLIENT_SECRET}`; source copy: `prod-docs/credentials/{service}.md` |
| Token lifetime / refresh | {…} |
| Expiry / rotation date | {YYYY-MM-DD — add to TASKS before expiry} |
| Our IPs allow-listed | {yes / no — which environment, see prod-docs} |

## 4. Endpoints used

| Method | Endpoint | Purpose | Rate limit | Our code |
|---|---|---|---|---|
| GET | `{/v2/employees}` | {sync staff} | {…} | `{Client::employees()}` |
| POST | `{/v2/…}` | {…} | | |
| Webhook in | `{our route}` | {event} | — | signature check: {method} |

## 5. Field mapping — our needs ↔ provider data

| We need | Provider endpoint | Provider field | Transform | Notes |
|---|---|---|---|---|
| employee full name | `GET /v2/employees` | `data[].name` | trim | |
| unit code | `GET /v2/employees` | `data[].org.code` | map via `{table}` | missing for {x}% of rows |
| {need not covered} | — | — | — | **gap** — fallback in Section 6 |

## 6. Failure handling and fallback

| Scenario | Behaviour | User sees |
|---|---|---|
| Timeout / 5xx | retry {3}× with backoff, then queue for later | {"Data will sync shortly"} |
| 401 / expired credentials | alert owner, stop retries | {…} |
| 429 rate limited | respect `Retry-After` | {…} |
| Schema change / unexpected payload | reject, log sample (no PII), alert | {…} |
| Provider down for long | {fallback order, e.g. 1. API → 2. last good cache → 3. manual import from file → 4. scrape (only if permitted by provider terms and owner)} | {…} |

## 7. Testing

| Item | Value |
|---|---|
| Fake / mock | `{path to fake client or HTTP fixtures}` |
| Sandbox | {URL, test data available} |
| Contract test | {command that checks the live sandbox schema} |

## 8. Open questions

- {…} — waiting for {provider / owner} since {YYYY-MM-DD}
