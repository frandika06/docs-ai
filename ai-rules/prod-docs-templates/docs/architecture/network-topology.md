# Network Topology — {Server Name}

> **Type:** TEMPLATE → output: `prod-docs/docs/architecture/network-topology.md`
> Ports, firewall, DNS, TLS and routing. Firewall and SSH changes follow the anti-lockout procedure (`{HOST_AGENTS_FILE}` Section 4).

## 1. Interfaces and addresses

| Interface | Address | Network | Notes |
|---|---|---|---|
| `{eth0}` | `{public IP}` | public | |
| `{eth1}` | `{10.x.x.x}` | private / VPC | DB replication, backups |
| `{tailscale0 / wg0}` | `{…}` | VPN | admin access |

## 2. Listening ports (must match `ss -tlnp`)

| Port | Service | Bind | Exposure | Allowed from |
|---|---|---|---|---|
| 22 / `{ssh-port}` | sshd | 0.0.0.0 | restricted | owner IP / VPN range / jump host |
| 80 | nginx | 0.0.0.0 | public | any (redirect + ACME) |
| 443 | nginx | 0.0.0.0 | public | any |
| `{8080}` | app-a | 127.0.0.1 | local | nginx |
| `{3306}` | db | docker network | internal | app containers |

Any listening port not in this table is a finding.

## 3. Firewall

| Layer | Tool | Default policy |
|---|---|---|
| Provider / cloud | {security group / none} | {deny inbound} |
| Host | {UFW / nftables} | deny incoming, allow outgoing |

```bash
sudo ufw status numbered      # paste output below after every change
```

```
{ufw status output}
```

Docker note: ports published with `-p 0.0.0.0:…` bypass UFW. Bind internal services to `127.0.0.1` or keep them on internal docker networks.

## 4. Brute-force protection

| Jail | Max retry / find time / ban time | `ignoreip` (owner IP/VPN) |
|---|---|---|
| `sshd` | {5 / 10m / 1h} | `{owner-ip/cidr}` |
| `{nginx-login}` | {…} | |

## 5. DNS

| Record | Type | Value | Managed by | TTL |
|---|---|---|---|---|
| `{app-a.example.com}` | A | `{public IP}` | {registrar / client} | {300} |

## 6. TLS

| Hostname | Terminates at | Cert path | Renewal | Expires |
|---|---|---|---|---|
| `{app-a.example.com}` | nginx | `/etc/letsencrypt/live/{domain}/` | certbot timer | {YYYY-MM-DD} |

Details: `operations/ssl-renewal.md`.

## 7. Routing (nginx)

| Server name | Location | Upstream | Notes |
|---|---|---|---|
| `{app-a.example.com}` | `/` | `127.0.0.1:{8080}` | rate limit `{zone}` |
| `{staging-a.example.com}` | `/` | `127.0.0.1:{8081}` | `X-Robots-Tag: noindex`, basic auth |

## 8. Outbound dependencies

| Destination | Port | Purpose |
|---|---|---|
| `{git host / registry}` | 22/443 | deploy (method A/C) |
| `{smtp provider}` | 587 | mail |
| `{offsite backup}` | 443 | backups |

---
Last updated: {YYYY-MM-DD}
