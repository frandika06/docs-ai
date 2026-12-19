# TLS Certificate Renewal — {Domain(s)}

> **Type:** TEMPLATE → output: `prod-docs/docs/operations/ssl-renewal.md`
> Host-level; nothing ships in the repo. If TLS terminates elsewhere (load balancer, CDN, client reverse proxy), document who renews it and monitor expiry anyway.

## 1. Certificates

| Hostname(s) | Issuer | Method | Terminates at | Expires | Auto-renew | Owner |
|---|---|---|---|---|---|---|
| `{app.example.com}` | {Let's Encrypt} | {certbot nginx / webroot / DNS-01 / acme.sh / Caddy / Traefik} | {nginx on host} | {YYYY-MM-DD} | {certbot.timer} | ours |
| `{example.com}` | {commercial CA} | manual | {client load balancer} | {YYYY-MM-DD} | no | client — remind 30 days before |

Paths: `/etc/letsencrypt/live/{domain}/` (certbot). Private keys never leave the server and are never printed. DNS API tokens for DNS-01 are `prod-docs/credentials/` entries.

## 2. Install (certbot example)

```bash
sudo certbot certonly --webroot -w /var/www/letsencrypt -d {app.example.com}     # or --nginx
sudo nginx -t && sudo systemctl reload nginx
```

Renewal hook so nginx picks up the new certificate:

```bash
# /etc/letsencrypt/renewal-hooks/deploy/reload-nginx.sh  (mode 755)
#!/bin/sh
nginx -t && systemctl reload nginx
```

## 3. Verify

```bash
sudo certbot certificates
sudo certbot renew --dry-run
systemctl list-timers | grep -i certbot
echo | openssl s_client -connect {app.example.com}:443 -servername {app.example.com} 2>/dev/null | openssl x509 -noout -dates
```

## 4. Monitoring

Expiry is monitored externally per [server-ops/monitoring.md](../../server-ops/monitoring.md): warning < 21 days, critical < 7 days. A Let's Encrypt cert with < 30 days left means renewal is failing — investigate immediately.

## 5. Troubleshoot

| Symptom | Check |
|---|---|
| Dry-run fails (HTTP-01) | port 80 reachable? `/.well-known/acme-challenge/` not redirected/blocked by app or firewall |
| Renewed but old cert served | deploy hook missing → reload nginx |
| Rate limited | too many attempts; use `--staging` while debugging |
