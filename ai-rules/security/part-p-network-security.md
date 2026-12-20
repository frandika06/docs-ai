# Part P — Network, SSH, Firewall and TLS

> **Type:** RULE (read-only)
> **Read when:** setting up or hardening a server, changing SSH/firewall/VPN/fail2ban, exposing a service, configuring TLS or a proxy/CDN.

Changing SSH, firewall, fail2ban or VPN is a destructive-class operation: owner approval for that specific change, and the access-path rule below (`AGENTS.md` 2.4). Operational procedures: `server-ops/README.md`.

## 1. Never lock out the current access path

Before any change to SSH, firewall, fail2ban, VPN or network config:
1. Identify the path you are using now (source IP/VPN, port, user, key).
2. Keep a **second session open** while applying the change; test a **new** connection before closing the old one.
3. Allow-list the owner's current IP/VPN range in fail2ban/firewall first.
4. Prefer changes with automatic rollback (e.g. a timed revert job) when the risk is high.
5. Record the change and the rollback command in `prod-docs/`.

## 2. SSH

| Rule | Detail |
|---|---|
| Authentication | Key-only (`PasswordAuthentication no`, `KbdInteractiveAuthentication no`); ed25519 keys; one key per person/machine |
| Root | `PermitRootLogin no` (or `prohibit-password` where tooling requires it, documented) |
| Users | Named admin users with sudo; `AllowUsers`/`AllowGroups` set |
| Port | A non-default port MAY be used to reduce noise; it is not a security control |
| Brute force | fail2ban (or equivalent) with the owner's addresses allow-listed |
| Keys | Reviewed periodically; removed when people or machines leave; deploy keys are read-only (Part A) |

## 3. Firewall and exposure

- Default deny inbound; allow-list only required ports (typically 80/443 public; SSH from admin sources/VPN only).
- Databases, Redis, queues, metrics, container daemons and admin tools are **never** exposed publicly; bind to localhost/private network.
- Admin panels of infrastructure (database UIs, dashboards, monitoring) are reachable only through VPN or an IP allow-list, plus authentication.
- Egress SHOULD be limited where practical (prevents exfiltration and SSRF pivoting).
- Document open ports per server in `prod-docs/docs/architecture/overview.md`.

## 4. VPN and admin access

- Administrative access (SSH, internal dashboards, staging when private) SHOULD go through a VPN or zero-trust tunnel (e.g. WireGuard, Tailscale-style mesh) with per-device identity and MFA where supported.
- When the VPN is a prerequisite, record it in the server registry in `prod-docs/` and ask the owner to connect it before you start; do not attempt workarounds.

## 5. TLS and edge

- TLS 1.2+ only, modern ciphers, automatic certificate renewal with expiry monitoring (Part Q).
- With a proxy/CDN in front: end-to-end TLS with certificate verification to the origin ("full/strict"); origin accepts traffic only from the proxy where possible; real client IP taken only from trusted proxy headers.
- A WAF / DDoS protection layer SHOULD front public applications; rate limits in the app still apply.
- Proxy/CDN, DNS and cache configuration in detail (e.g. Cloudflare): `ai-rules/deployment/edge-and-dns.md`.

## 6. Segmentation

Separate public-facing services from data stores (private network/subnet or host-level firewall rules). Staging and production MUST NOT share databases or credentials (`workflow/04-staging.md`).

---
Back to [Security Baseline](./README.md)
