# dev-docs/ -- Output AI (Living Documentation)

> Folder ini adalah OUTPUT. AI membuat dan mengupdate dokumentasi di sini dari template di `ai-rules/`.
> **JANGAN** memodifikasi file di `ai-rules/` -- baca saja.

## Folder Structure (dibuat oleh AI)

| Sub-folder | Dibuat Dari Template | Purpose |
|------------|---------------------|---------|
| `ai/` | `ai-rules/dev-docs-ai-templates/` | Project context, module map, task tracking |
| `architecture/` | `ai-rules/architecture-templates/` | API flow, backend/frontend structure |
| `modules/` | `ai-rules/modules-template/` | Per-module documentation |
| `integrations/` | `ai-rules/integrations/` | Third-party API docs |
| `decisions/` | `ai-rules/decisions/` | Architecture Decision Records |
| `temp/` | -- | AI scratchpad |
| `postman/` | `ai-rules/postman/` | Postman collections (jika ada external dev) |

## Files Expected at Root

| File | Purpose |
|------|---------|
| `CHANGELOG.md` | Log perubahan kronologis -- lihat `ai-rules/dev-docs-ai-templates/VERSION-template.md` untuk aturan versioning |

**AI WAJIB:** Baca template dari `ai-rules/`, lalu BUAT/UPDATE file di folder ini.

## Templates Source

Seluruh template untuk folder ini ada di `ai-rules/`:
- `ai-rules/dev-docs-ai-templates/` → `dev-docs/ai/`
- `ai-rules/architecture-templates/` → `dev-docs/architecture/`
- `ai-rules/modules-template/` → `dev-docs/modules/`
- `ai-rules/integrations/` → `dev-docs/integrations/`
- `ai-rules/decisions/` → `dev-docs/decisions/`
- `ai-rules/postman/` → `dev-docs/postman/`
