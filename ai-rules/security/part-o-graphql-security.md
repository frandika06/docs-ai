# Part O — GraphQL Security

> **Type:** RULE (read-only)
> **Read when:** building or exposing a GraphQL API.

## 1. Rules

| Risk | Required control |
|---|---|
| Schema discovery | Introspection and playground/GraphiQL disabled in production (or restricted to admins); field suggestions off |
| Deep / expensive queries | Depth limit (e.g. 7–10), complexity/cost limit, max aliases, pagination required on lists with a max page size |
| Batching abuse | Limit operations per request; throttle login/OTP mutations per Part C even when batched |
| Authorisation | Checked in resolvers or a shared authorisation layer **per object and per field** (Part G); never only at the gateway |
| Data exposure | Do not expose internal fields (password hashes, tokens, soft-delete flags, internal IDs) in the schema; PII fields follow Part K |
| Injection | Arguments validated like any input (Part D); no string-built queries in resolvers |
| Errors | Production errors generic, no stack traces; log details server-side |
| Public clients | Persisted queries / operation allow-list for first-party clients where practical |
| Rate limiting | By cost per user/IP, not only by request count |
| CSRF | Accept only `POST` with `application/json` for mutations (no GET mutations, no form content types) |

## 2. Examples

| Stack | Controls |
|---|---|
| Apollo Server (Node) | `introspection: false` in production, `graphql-depth-limit`, a cost-analysis plugin, `csrfPrevention: true` |
| Laravel Lighthouse | `security.max_query_depth`, `max_query_complexity`, `disable_introspection`; `@can` / `@guard` directives |
| gqlgen (Go) | `extension.FixedComplexityLimit`, introspection disabled via handler options |
| Graphene / Strawberry (Python) | Depth/complexity validation rules, permission classes on fields |

---
Back to [Security Baseline](./README.md)
