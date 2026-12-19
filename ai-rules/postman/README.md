# postman/ — API Collections for External Developers

> **Type:** GUIDE (read-only) + templates → output: `dev-docs/postman/`
> **Read when:** the owner asks for a Postman collection, or external developers (mobile, partner, separate frontend team) must consume the API without code access.

Do not create these files automatically. When one agent works on both backend and frontend, the code and `planning/api-contract.md` are enough.

## 1. Template → output

| Template | Output |
|---|---|
| [_template-collection.json](./_template-collection.json) | `dev-docs/postman/{project}-api.postman_collection.json` |
| [_template-environment.json](./_template-environment.json) | `dev-docs/postman/{project}-api.{env}.postman_environment.json` (one per environment: local, staging, production) |
| [_template-developer-guide.md](./_template-developer-guide.md) | `dev-docs/postman/DEVELOPER_GUIDE.md` |

Plus a short `dev-docs/postman/README.md`: what is in the folder, how to import, when it was last synced.

## 2. Rules

1. Environment files contain **placeholders only** (`{{...}}` or empty). Never real passwords, tokens, client secrets or personal data. Developers fill values locally; values come from the owner through a secure channel, never from these files.
2. IDs in example URLs and bodies are UUIDs, matching `planning/api-contract.md`.
3. Login scripts may store the received token in an environment variable at runtime; never export an environment with a filled token.
4. Before sharing the folder with anyone, scan it for secrets and personal data.
5. Keep in sync: when an endpoint changes, update in the same batch the collection, the environment (if variables changed), `DEVELOPER_GUIDE.md` (if the contract changed) and its changelog.
6. Optional check: `newman run {collection} -e {environment}` against local or staging — never against production with write requests.
