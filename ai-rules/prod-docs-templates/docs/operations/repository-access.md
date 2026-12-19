# Repository Access — {App Name} on {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/repository-access.md`
> Record of how this server (and the workspace) reaches the code repository or image registry. Rules: `ai-rules/deployment/git-remote.md`. Credential **values** are only in `prod-docs/credentials/git.md`; this file holds names, scopes and expiry dates.

## 1. Repositories

| Code folder | Platform | Repo | Visibility | Default branches |
|---|---|---|---|---|
| `{apps}` | {GitHub / GitLab / self-hosted} | `{owner/repo}` | private | `main` (production), `dev` |

## 2. Server access

| Item | Value |
|---|---|
| Deploy method | {A git / B artifact (no git access on server) / C image} |
| Credential type | {SSH deploy key (read-only) / fine-grained token (Contents: read, this repo only) / registry pull token (read) / none} |
| Credential name on the platform | `{deploy@{server}-{app}}` |
| Key / store path on server | `{~deploy/.ssh/{app}_deploy}` / `{~deploy/.git-credentials-{app}}` (mode 600) |
| SSH host alias | `{git-{app}}` |
| Scope | {read-only, single repo} |
| Created | {YYYY-MM-DD} by {name} |
| **Expires** | {YYYY-MM-DD / deploy keys: none — review yearly} |
| Value stored in | `prod-docs/credentials/git.md` § {app} |

Public key fingerprint (not the key): `{SHA256:…}`.

## 3. Workstation access (owner)

| Item | Value |
|---|---|
| Method | {SSH key / credential manager} |
| Push rights | owner only |

## 4. Verification

```bash
ssh {server} 'ssh -T git-{app} 2>&1 | head -1'                 # method A
ssh {server} 'cd {APP_DIR} && git fetch --dry-run origin && git describe --tags'
```

## 5. Rotation log

| Date | Credential | Action | Reason | Expiry |
|---|---|---|---|---|
| {YYYY-MM-DD} | `{name}` | created / rotated / revoked | {expiry / staff change / leak} | {YYYY-MM-DD} |

Expiry reminder: tell the owner 30 days before the date above.

---
Last updated: {YYYY-MM-DD}
