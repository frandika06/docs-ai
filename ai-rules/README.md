# ai-rules/ -- Master Template untuk Vibe Coding

> **Status:** IMMUTABLE -- AI TIDAK BOLEH mengubah file apapun di folder ini.
> **Purpose:** Semua panduan, aturan, dan template yang dibutuhkan AI untuk bekerja.

## Cara Pakai AI

1. **PERTAMA KALI:** Baca `AGENTS.md` di folder ini
2. Baca file ini untuk memahami struktur ai-rules
3. Setiap kali butuh aturan: cari di sub-folder yang sesuai
4. Setiap kali butuh buat output: cari template di `*-templates/`

## Struktur ai-rules

| Sub-folder | Jenis | Purpose |
|------------|-------|---------|
| `AGENTS.md` | Kontrak | Root AI contract -- WAJIB dibaca pertama kali |
| `README.md` | Panduan | File ini -- overview struktur |
| `planning-templates/` | Template Output | AI baca -> buat `planning/` output |
| `dev-docs-ai-templates/` | Template Output | AI baca -> buat `dev-docs/ai/` output |
| `architecture-templates/` | Template Output | AI baca -> buat `dev-docs/architecture/` output |
| `modules-template/` | Template Output | AI baca -> buat `dev-docs/modules/` output |
| `revamp-templates/` | Template Output | AI baca -> buat `revamp/` output (skenario Revamp/Merger) |
| `prod-docs-templates/` | Template Output | AI baca -> buat `prod-docs/` output (server production) |
| `reports-templates/` | Template Output | AI baca -> buat `reports/` output |
| `coding-standards/` | Aturan | Coding rules -- AI WAJIB ikuti |
| `security/` | Aturan | Security standards -- AI WAJIB terapkan |
| `operations/` | Template | Templates untuk docs/operations/ |
| `deployment/` | Aturan + Template | SSH access, git remote, deployment rules |
| `postman/` | Template | Postman collection templates |
| `testing/` | Aturan | Testing guide |
| `troubleshooting/` | Aturan | Troubleshooting guide |
| `integrations/` | Template | Integration docs template |
| `decisions/` | Template | ADR template |
| `reference/` | Data User | User knowledge artifacts -- READ-ONLY |

## Aturan Emas

1. **AI TIDAK BOLEH mengubah file apapun di `ai-rules/`**
2. **AI BOLEH membaca semua file di `ai-rules/`**
3. **Output AI diletakkan di folder terpisah** -- di ROOT project (paralel dengan `ai-rules/`):
   - `planning/` -- dari template `ai-rules/planning-templates/`
   - `dev-docs/` -- dari template `ai-rules/dev-docs-ai-templates/`, `architecture-templates/`, `modules-template/`
   - `revamp/` -- dari template `ai-rules/revamp-templates/`
   - `prod-docs/` -- dari template `ai-rules/prod-docs-templates/`
   - `reports/` -- dari template `ai-rules/reports-templates/`
4. **Jika ragu, baca ulang template di `ai-rules/`** -- template SELALU utuh

## Target Folder Structure (Project Client)

```
ai-rules/ -- IMMUTABLE (hasil copy dari template)
apps/ (atau backend/ + frontend/) -- Kode aplikasi (git repo)
planning/ -- OUTPUT (dibuat AI saat skenario New/Revamp/Merger)
dev-docs/ -- OUTPUT (dibuat AI -- living documentation)
revamp/ -- OUTPUT (dibuat AI saat skenario Revamp/Merger)
prod-docs/ -- OUTPUT (dibuat AI saat production-ready)
reports/ -- OUTPUT (dibuat AI -- laporan task/maintenance)
```
