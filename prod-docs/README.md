# prod-docs/ -- Output AI (Dokumentasi Server Production)

> Folder ini adalah OUTPUT. AI membuat dokumentasi server production di sini dari template di `ai-rules/prod-docs-templates/`.
> Setelah dibuat, user men-copy folder ini ke server production via SCP.

## Files Expected Here (dibuat oleh AI)

AI membaca template dari `ai-rules/prod-docs-templates/`, lalu membuat file:
- `AGENTS.md` -- Kontrak kerja AI di server
- `README.md` -- Panduan penggunaan
- `docs/` -- Dokumentasi teknis server (architecture, tech-stack, operations)
- `reports-agents/` -- Audit log tasks di server

## Cara Pakai

1. AI buat dokumentasi di folder ini
2. User copy ke server: `scp -r prod-docs/ user@server:/root/`
3. Di server, AI agent membaca docs ini untuk maintenance server
