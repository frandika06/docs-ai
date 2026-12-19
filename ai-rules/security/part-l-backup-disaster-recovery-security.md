# Part L — Backup and Disaster Recovery

> **Type:** RULE (read-only)
> **Read when:** setting up backups, before risky changes or releases, testing restores, decommissioning an application or server.

Operational backup documentation is written from `operations/` templates into `prod-docs/`; this Part sets the security requirements.

## 1. Requirements

| Item | Rule |
|---|---|
| Layers | **3-2-1** (3 copies, 2 media, 1 offsite) SHOULD be met. Minimum: **two layers** — automated server-side backup + automated offsite copy (different provider/location). A periodic offline copy (e.g. monthly to an encrypted external drive) is recommended. |
| Scope | Databases, uploaded files/private storage, `.env` and configuration (stored encrypted, separately from data), TLS/proxy configs |
| Encryption | Every backup leaving the server is encrypted (e.g. `age`, `gpg`, `restic`/`borg` repository encryption, AES-256). Keys in `prod-docs/credentials/`, never next to the backup. |
| Access | Backup storage is private; the server's backup credential can write but SHOULD NOT delete (append-only / object lock / separate pruning credential) to survive ransomware |
| Integrity | Checksums (SHA-256) recorded; backup job alerts on failure or missing run (Part Q) |
| Retention | Default: 7 daily, 4 weekly, 12 monthly — tune per project and law; document in `prod-docs/` |
| Restore test | At least one test restore before go-live, then at least quarterly, into an isolated environment; record date, duration and result |
| Objectives | RPO and RTO agreed with the owner and documented |

## 2. Before risky operations

A fresh backup (with recorded path, size and checksum) is required before: releases with migrations, data fixes, bulk imports, server upgrades, and decommissioning (`AGENTS.md` 2.4, `workflow/03-release-sop.md`). No backup = no operation.

## 3. Restoring

- Restores to production need owner approval; first restore to an isolated environment and verify.
- Restored copies outside production follow Part K masking rules.

## 4. Decommissioning

1. Final structured backup (database + files + config), encrypted, verified by a test restore.
2. Record location, retention end date and key reference in `prod-docs/`.
3. Only then drop databases/storage — with explicit owner approval.

## 5. Example

```bash
# Database dump, compressed and encrypted to a public key (no secret on the command line)
mysqldump --defaults-extra-file=/etc/{app}/backup.cnf --single-transaction {db} \
  | gzip | age -r "$BACKUP_AGE_RECIPIENT" > /var/backups/{app}/{db}-$(date +%F).sql.gz.age
sha256sum /var/backups/{app}/{db}-$(date +%F).sql.gz.age >> /var/backups/{app}/SHA256SUMS
```

---
Back to [Security Baseline](./README.md)
