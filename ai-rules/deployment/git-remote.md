# Git Remote and Repository Access

> **Type:** RULE (read-only)
> **Read when:** connecting a code folder to a remote, giving a server access to a repository, creating or rotating a deploy key or token, or when a server can no longer fetch.

This file governs **server → git host** and **workstation → git host** access. Agent → server access is [ssh-access.md](./ssh-access.md). The actual records (which key, which token, expiry) are kept in `prod-docs/docs/operations/repository-access.md`, created from [prod-docs-templates/docs/operations/repository-access.md](../prod-docs-templates/docs/operations/repository-access.md). Secret values go only to `prod-docs/credentials/`.

## 1. Detect before asking

Run inside each code folder (`apps/`, or `backend/` and `frontend/`, plus any `mobile/` or `sites/*`):

```bash
git -C {apps} remote -v
git -C {apps} branch --show-current
git -C {apps} ls-remote --heads origin 2>/dev/null | head    # reachability only; never print credentials
```

- Remote found: record platform, `owner/repo`, SSH and HTTPS URLs, default branches (`main`, `dev`) in `repository-access.md`.
- No remote: ask the owner whether a repository exists. New repositories are **private** by default ([workflow/01-git-branching.md](../workflow/01-git-branching.md) Section 6). The agent MAY run `git remote add origin {url}`; it MUST NOT push until the owner asks.
- A remote URL that embeds a token (`https://user:token@…`) is a finding: tell the owner, move the token to a credential helper, rewrite the URL without it.

## 2. Credential rules

| Rule | Detail |
|---|---|
| Least privilege | One credential per purpose. Servers get **read-only** access to **one** repository. Write access is for the owner's workstation only. |
| Prefer deploy keys | For server pulls (deploy method A), use a per-repo SSH deploy key with write access **off**. |
| Fine-grained tokens | If HTTPS is required, use a fine-grained / project-scoped token limited to the single repository with **Contents: read** (GitHub fine-grained PAT, GitLab project access token or deploy token with `read_repository`, Bitbucket repository access token with read). No classic all-repo tokens, no `workflow`/admin scopes. |
| Expiry | Every token MUST have an expiry (90–365 days). Record the expiry date in `repository-access.md` and in `PROJECT_CONFIG.md` § Integrations. Warn the owner 30 days before. |
| Storage | Values only in `prod-docs/credentials/git.md` (workspace) and the server's credential store (mode 600, deploy user). Never in a repo, a report, chat, shell history or a remote URL. |
| No git credentials needed | Deploy methods B (artifact) and C (image) need **no** git credential on the server. Prefer them when the server is shared or not ours. |
| Rotation | Rotate on expiry, on staff/vendor change, and immediately on suspected leak. Revoke the old credential after the new one works. |

## 3. Server setup — deploy key (recommended for method A)

```bash
# on the server, as the deploy user
ssh-keygen -t ed25519 -C "deploy@{server}-{app}" -f ~/.ssh/{app}_deploy -N ""
chmod 600 ~/.ssh/{app}_deploy
cat >> ~/.ssh/config <<'CFG'
Host git-{app}
  HostName github.com            # or gitlab.com / self-hosted host
  User git
  IdentityFile ~/.ssh/{app}_deploy
  IdentitiesOnly yes
CFG
cat ~/.ssh/{app}_deploy.pub      # public key only — owner adds it as a read-only deploy key on the repo
ssh -T git-{app}                 # expect a greeting without shell access
git clone git-{app}:{owner}/{repo}.git {APP_DIR}      # or: git remote set-url origin git-{app}:{owner}/{repo}.git
```

The `Host` alias per app lets several apps on one host use separate deploy keys.

## 4. Server setup — fine-grained HTTPS token (only if SSH to the git host is blocked)

```bash
# on the server, as the deploy user; the owner pastes the token at the prompt — the agent never echoes it
git config --global credential.helper 'store --file ~/.git-credentials-{app}'
chmod 600 ~/.git-credentials-{app} 2>/dev/null || true
git -C {APP_DIR} remote set-url origin https://{host}/{owner}/{repo}.git     # URL without token
git -C {APP_DIR} fetch origin                                              # prompts once, then stored
```

## 5. Workstation access

- The owner's machine uses its own SSH key or credential manager. Agents use what is configured; they do not create new keys on the owner's machine without being asked.
- Pushing follows [workflow/01-git-branching.md](../workflow/01-git-branching.md) and only happens on the owner's command.

## 6. Troubleshooting

| Symptom | Check |
|---|---|
| `Permission denied (publickey)` | `ssh -vT git-{app}`; key file mode 600; key registered on the right repo |
| `Authentication failed` (HTTPS) | token expired or revoked → owner creates a new fine-grained token → update store → update expiry record |
| `Repository not found` | token/key scoped to another repo, or repo renamed |
| Local changes block checkout on server | someone edited code on the server: stop, back up the diff (`git diff > {BACKUP_DIR}/server-diff-{date}.patch`), report to the owner; do not `reset --hard` without approval |
