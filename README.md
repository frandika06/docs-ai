# docs-ai — Template Dokumentasi untuk AI-Assisted Development (Vibe Coding)

> **Status:** Template Project — Copy folder `dev-docs/` dan `planning/` ke project baru untuk memberikan panduan ke AI agent.

---

## Apa Ini?

Ini adalah **template dokumentasi** yang akan diisi oleh AI agent selama development project. Template ini dirancang untuk **vibe coding** — development berbantuan AI di mana AI agent bekerja secara mandiri dengan kontrak kerja yang jelas.

Dua set dokumentasi dengan tujuan berbeda:

| Folder | Purpose | Kapan Dipakai |
|--------|---------|--------------|
| **`revamp/`** | Analisis old system + rencana migrasi | Hanya jika project hasil revamp/migrasi dari sistem lama |
| **`planning/`** | Cetak biru — apa yang akan dibangun | Sebelum development dimulai |
| **`dev-docs/`** | Living documentation — apa yang sedang/sudah dibangun | Selama development, diupdate AI setiap task |

Plus **`AGENTS.md`** di root — kontrak kerja universal yang dibaca pertama kali oleh AI agent.

---

## Cara Pakai

### Untuk Project Baru (New)

```bash
# 1. Copy template ke project baru
cp -r planning/ /path/to/new-project/
cp -r dev-docs/ /path/to/new-project/
cp AGENTS.md /path/to/new-project/

# 2. AI agent akan membaca AGENTS.md pertama kali
# 3. AI akan mengisi planning/ dan dev-docs/ sesuai kondisi project
```

### Untuk Revamp / Migrasi (Rewrite)

```bash
# 1. Copy semua ke project root
cp -r revamp/ planning/ dev-docs/ AGENTS.md /path/to/project/

# 2. AI baca revamp/old-system.md → isi audit sistem lama
# 3. AI isi revamp/gap-analysis.md + migration-strategy.md
# 4. AI isi planning/ (cetak biru sistem baru)
# 5. AI mulai coding di backend/ + frontend/
# 6. Dev-docs hidup selama development project baru
```

### Untuk Adopsi Project Existing (Non-Vibe → Vibe)

```bash
# 1. Copy hanya dev-docs/ dan AGENTS.md (planning/ dan revamp/ tidak perlu)
cp -r dev-docs/ /path/to/existing-project/
cp AGENTS.md /path/to/existing-project/

# 2. AI membaca AGENTS.md pertama kali
# 3. AI melakukan "onboarding analysis":
#    - Baca seluruh codebase yang sudah ada
#    - Isi PROJECT_CONTEXT.md, PROJECT_MENTAL_MODEL.md, MODULE_MAP.md
#    - Isi semua file architecture/ (api-flow, backend-structure, database, frontend)
#    - Isi CODING_RULES.md dari konvensi yang ditemukan
#    - Isi CURRENT_STATE.md dengan snapshot kondisi existing
#    - Isi TECHNICAL_DEBT.md dari code smell yang ditemukan
#    - Buat folder modules/{modul}/ dan dokumentasikan per modul
# 4. Setelah onboarding selesai, AI siap melanjutkan development/maintenance
```

**Kenapa tidak perlu planning/:** Project sudah ada, sudah jalan. Planning adalah cetak biru untuk yang BELUM dibangun. AI cukup baca kode dan dokumentasikan apa yang ada.

**Kenapa tidak perlu revamp/:** Tidak ada migrasi/rewrite. Hanya melanjutkan development dari kondisi existing.

---

## Struktur Lengkap

```
docs-ai/
├── README.md                    ← File ini
├── AGENTS.md                    ← Kontrak kerja AI (root, dibaca pertama)
├── revamp/                      ← Analisis old system + rencana migrasi
│   ├── README.md
│   ├── old-system.md             ← Audit sistem lama
│   ├── gap-analysis.md           ← Gap old vs new
│   ├── migration-strategy.md     ← Strategi transisi
│   └── data-migration.md         ← Migrasi data
├── planning/                    ← Cetak biru (8 file)
│   ├── README.md
│   ├── prd.md                   ← Product Requirements Document
│   ├── architecture.md          ← Tech stack + system design
│   ├── database.md              ← ERD + schema plan
│   ├── modules.md               ← Module/feature breakdown
│   ├── api-contract.md          ← API contract (fullstack)
│   ├── wireframe.md             ← UI/UX plan
│   └── timeline.md              ← Milestones + release plan
└── dev-docs/                    ← Living documentation (36 file)
    ├── CHANGELOG.md
    ├── ai/                      ← Onboarding, tracking, laporan
    ├── architecture/            ← API flow, backend, frontend, database
    ├── decisions/               ← ADR template
    ├── deployment/              ← Deploy + SSH + maintenance
    ├── integrations/            ← Third-party API docs
    ├── modules/                 ← Module docs (split-per-concern)
    ├── security/                ← Auth & security guide
    ├── temp/                    ← AI scratchpad
    ├── testing/                 ← Testing guide
    └── troubleshooting/         ← Known gotchas & fixes
```

---

## Fitur Utama Template

### Untuk AI Agent
- **Onboarding cepat** — `START_HERE.md` sebagai titik masuk
- **Kontrak kerja jelas** — `AGENTS.md` root menetapkan batasan dan aturan
- **Split-per-concern** — file dokumentasi dipecah per aspek agar AI tidak kehabisan context window
- **Anti-monster rule** — arsip otomatis untuk file yang tumbuh tak terbatas (commit log per hari, changelog per tahun, task archive)
- **Laporan wajib** — setiap push/merge wajib buat laporan task dengan before-vs-after snapshot
- **Commit log** — tracking commit harian untuk referensi rollback

### Untuk Human Developer
- **Planning docs** — PRD, arsitektur, database plan, API contract, wireframe
- **Visibility** — lihat semua yang dikerjakan AI via `reports/Task/`
- **Rollback safety** — `COMMIT_LOG.md` dengan hash tiap commit, bisa minta revert spesifik
- **Maintenance mode** — template KAK dan SOP backup untuk project pemerintah/tahunan
- **SSH/devops** — aturan akses server via `deployment/ssh-access.md`

---

## Prinsip Desain

1. **AI membaca seminimal mungkin** — split-per-concern + anti-monster rule
2. **AI tidak mengubah kontrak** — file `GUIDANCE` tidak boleh di-overwrite AI
3. **Human tetap in control** — semua keputusan besar tetap minta persetujuan
4. **Dokumentasi adalah side-effect** — AI otomatis update docs setiap selesai task
5. **Stack-agnostic** — placeholder `{cd apps|cd backend}` untuk monolith dan fullstack

---

## Kontribusi

Template ini open-source dan bisa dikembangkan lebih lanjut. Jika ada masukan atau perbaikan, silahkan buat issue atau PR di repository ini.

---

**Repository:** [github.com/frandika06/docs-ai](https://github.com/frandika06/docs-ai)  
**Last Updated:** 2026-06-08
