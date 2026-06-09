# docs-ai — Template Dokumentasi untuk AI-Assisted Development (Vibe Coding)

> **Status:** Template Project — Support 5 skenario: New, Revamp, Merger, Adopsi, Maintenance. Lihat [Decision Flowchart](#5-skenario--flow-dan-decision-matrix) di bawah.

---

## Apa Ini?

Template dokumentasi untuk **vibe coding** — development berbantuan AI di mana AI agent bekerja mandiri dengan kontrak kerja yang jelas. Mencakup seluruh lifecycle project dari perencanaan hingga maintenance.

**3 folder inti + AGENTS.md:**

| Folder | Purpose | Kapan Dipakai |
|--------|---------|--------------|
| **`AGENTS.md`** | Kontrak kerja AI — dibaca pertama kali oleh AI agent | Selalu (semua skenario) |
| **`revamp/`** | Analisis old system + rencana migrasi | Revamp 1:1 atau Merger N:1 |
| **`planning/`** | Cetak biru — apa yang akan dibangun + PROJECT BRIEF | New project atau revamp/merger |
| **`dev-docs/`** | Living documentation — diupdate AI setiap task | Selalu (semua skenario) |

**Output tambahan (dibuat AI saat runtime):**

| Folder | Purpose | Kapan Dibuat |
|--------|---------|-------------|
| **`reports/task/`** | Laporan setiap push/merge | Otomatis oleh AI |
| **`reports/maintenance/`** | Laporan maintenance tahunan | Jika `MAINTENANCE_ACTIVE: true` |

---

## 5 Skenario — Flow dan Decision Matrix

### Decision Flowchart

```mermaid
flowchart TB
    START["APA KONDISI PROJECT KAMU?"]
    
    START --> NEW["NEW PROJECT<br/>Belum ada kode"]
    START --> REVAMP["REVAMP 1:1<br/>1 old app direwrite<br/>ke 1 new app"]
    START --> MERGER["MERGER N:1<br/>N apps digabung<br/>ke 1 app utama"]
    START --> ADOPSI["ADOPSI<br/>Existing app non-vibe<br/>di-adopsi ke vibe coding"]
    START --> MAINT["MAINTENANCE<br/>Project mature,<br/>perawatan tahunan"]
    
    NEW --> NEW_FLOW["planning/ → coding → dev-docs/"]
    REVAMP --> REVAMP_FLOW["revamp/ → planning/ → coding → dev-docs/"]
    MERGER --> MERGER_FLOW["revamp/ (merger-plan) → planning/ → coding → dev-docs/"]
    ADOPSI --> ADOPSI_FLOW["dev-docs/ onboarding analysis → coding"]
    MAINT --> MAINT_FLOW["dev-docs/deployment/ → baca KAK → eksekusi scope"]
    
    NEW_FLOW --> HUB["dev-docs/ (Living Docs)<br/>AI update setiap task"]
    REVAMP_FLOW --> HUB
    MERGER_FLOW --> HUB
    ADOPSI_FLOW --> HUB
    MAINT_FLOW --> HUB
    
    HUB --> AGENTS["AGENTS.md (Kontrak AI)<br/>Branch policy · git location · scope guardrails · merge policy"]
    
    style START fill:#1a1a2e,stroke:#e94560,color:#fff
    style NEW fill:#0f3460,stroke:#533483,color:#fff
    style REVAMP fill:#0f3460,stroke:#533483,color:#fff
    style MERGER fill:#0f3460,stroke:#533483,color:#fff
    style ADOPSI fill:#0f3460,stroke:#533483,color:#fff
    style MAINT fill:#0f3460,stroke:#533483,color:#fff
    style HUB fill:#16213e,stroke:#0f3460,color:#fff
    style AGENTS fill:#e94560,stroke:#1a1a2e,color:#fff
```

### Decision Matrix

| # | Skenario | Ciri | Folder Dipakai | Alur AI | Pertanyaan Kunci |
|---|----------|------|---------------|---------|-----------------|
| 1 | **New Project** | Belum ada kode sama sekali | `planning/` → `dev-docs/` | Baca planning → coding → update dev-docs | "Apa yang mau dibangun?" |
| 2 | **Revamp 1:1** | 1 old system direwrite ke 1 new system | `revamp/` → `planning/` → `dev-docs/` | Audit old → gap analysis → blueprint → coding | "Kenapa rewrite? Apa yg berubah?" |
| 3 | **Merger N:1** | Beberapa aplikasi terpisah digabung ke 1 | `revamp/` (merger-plan) → `planning/` → `dev-docs/` | Audit all apps → overlap check → merge plan → coding | "Mana app target? Mana yg di-drop?" |
| 4 | **Adopsi** | Existing app, sebelumnya non-vibe | `dev-docs/` saja | Onboarding analysis 10-step → coding | "Monolith atau fullstack? Stack apa?" |
| 5 | **Maintenance** | Project mature, perawatan tahunan | `dev-docs/deployment/` + `reports/` | Baca KAK → eksekusi scope → laporan | "MAINTENANCE_ACTIVE? Scope apa?" |

### Folder Selection Matrix

| Folder | Skenario 1 NEW | Skenario 2 REVAMP | Skenario 3 MERGER | Skenario 4 ADOPSI | Skenario 5 MAINTENANCE |
|--------|:---:|:---:|:---:|:---:|:---:|
| `AGENTS.md` | ✅ | ✅ | ✅ | ✅ | ✅ |
| `revamp/` | ❌ | ✅ | ✅ | ❌ | ❌ |
| `planning/` | ✅ | ✅ | ✅ | ❌ | ❌ |
| `dev-docs/` | ✅ | ✅ | ✅ | ✅ | ✅ |
| `reports/task/` | ✅ | ✅ | ✅ | ✅ | ❌ |
| `reports/maintenance/` | ❌ | ❌ | ❌ | ❌ | ✅ |

### Perbandingan Detail

| Aspek | New | Revamp 1:1 | Merger N:1 | Adopsi | Maintenance |
|-------|-----|-----------|-----------|--------|-------------|
| **Starting point** | Kosong | 1 old app | N apps terpisah | 1+ app existing | App production |
| **End state** | 1 app baru (monolith atau fullstack) | 1 app baru (fullstack: BE+FE dari 1 old monolith) | 1 app (dari N) | 1+ app (sama) | Sama (di-upgrade) |
| **Old system** | — | READ-ONLY | READ-ONLY | Aktif | Aktif |
| **New system** | Baru | Baru | App target + modul baru | Sama | Sama |
| **AI task pertama** | Isi planning | Audit old system | Audit semua apps | Onboarding analysis | Baca KAK |
| **Data migration** | — | ✅ | ✅ (multi-source) | — | — |
| **Backup production** | — | Optional | ✅ Wajib | — | ✅ Scope A wajib |
| **Decommission old** | — | ✅ | ✅ (N apps) | — | — |
| **Dokumen kunci** | prd.md | old-system.md | merger-plan.md | START_HERE.md | backup-procedure.md |

---

## Cara Pakai

### Untuk Project Baru via PROJECT BRIEF (Rekomendasi — Paling Cepat)

**Dua mode — pilih salah satu:**

#### Mode A: Manual (User isi brief sendiri)

```bash
# 1. Copy template ke project baru
cp -r planning/ dev-docs/ AGENTS.md /path/to/new-project/

# 2. Copy & isi template brief
cp planning/_PROJECT_BRIEF_TEMPLATE.md /path/to/new-project/planning/PROJECT_BRIEF.md
# Edit PROJECT_BRIEF.md — isi sesuai project kamu (~10 menit)

# 3. Prompt AI
"baca PROJECT_BRIEF.md, lalu isi semua planning/ dan dev-docs/ai/ sesuai brief ini"
```

#### Mode B: Interaktif (AI yang bertanya)

```bash
# 1. Copy template ke project baru
cp -r planning/ dev-docs/ AGENTS.md /path/to/new-project/

# 2. Langsung prompt AI tanpa mengisi file apapun:
"saya mau bikin aplikasi [deskripsi singkat]. Setup project ini untuk vibe coding."

# 3. AI akan mendeteksi tidak ada PROJECT_BRIEF.md, lalu bertanya interaktif
#    (2-3 pertanyaan per round, 13 section brief — vision, tech stack,
#     MVP features, non-goals, user roles, business rules, workflows,
#     integrations, architecture decisions, success criteria, timeline)
# 4. AI menulis PROJECT_BRIEF.md dari jawaban user (lengkap 13 section)
# 5. AI langsung memproses: isi semua planning/ + dev-docs/ai/
# 6. AI konfirmasi ke user → approve → mulai coding
```

**Kapan pakai mode A vs B:**
- Mode A: Kamu sudah jelas visinya, mau nulis sendiri
- Mode B: Kamu mau interaktif, biar AI yang menggali kebutuhan

### Untuk Project Baru (Manual)

```bash
# 1. Copy template ke project baru
cp -r planning/ /path/to/new-project/
cp -r dev-docs/ /path/to/new-project/
cp AGENTS.md /path/to/new-project/

# 2. Isi planning/ secara manual atau prompt AI per file
# 3. AI agent akan membaca AGENTS.md + planning/ pertama kali
# 4. AI mulai coding sesuai planning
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

### Untuk Server Production (Dokumentasi Server)

```bash
# 1. Copy prod-docs/ ke server production
scp -r prod-docs/ user@server:/root/

# 2. SSH ke server dan setup
ssh user@server
cd /root
mv prod-docs docs-ai  # atau nama lain sesuai preferensi

# 3. Fill in server information
nano docs-ai/AGENTS.md  # Update server info di bagian atas
nano docs-ai/docs/README.md  # Update quick reference

# 4. Fill in documentation (ikuti checklist di prod-docs/README.md)
# Phase 1: Architecture (overview, network-topology)
# Phase 2: Tech stack (per komponen: nginx, docker, app, database)
# Phase 3: Operations (deployment, backup, monitoring, security)
# Phase 4: Troubleshooting & changelog
```

**Kapan pakai prod-docs/:**
- Server sudah ada aplikasi yang running di production
- AI agent akan melakukan maintenance/deployment ke server
- Butuh dokumentasi terstruktur agar AI dan tim bisa understand server dengan cepat
- Ingin track semua perubahan yang dilakukan di server

**Kenapa prod-docs/ terpisah dari dev-docs/:**
- `dev-docs/` = dokumentasi development (kode, arsitektur aplikasi, modules)
- `prod-docs/` = dokumentasi server production (infrastruktur, deployment, operations)
- Konteks berbeda: development vs operations
- Audience berbeda: developer vs DevOps/SysAdmin

**Perbedaan dengan dev-docs/operations/:**
- `dev-docs/operations/` = panduan umum cara setup (template, best practices)
- `prod-docs/docs/operations/` = dokumentasi spesifik server ini (konfigurasi aktual, credentials, topology)

---

## Struktur Lengkap

```
docs-ai/
├── README.md                    ← File ini
├── AGENTS.md                    ← Kontrak kerja AI (root, dibaca pertama)
├── prod-docs/                   ← Template dokumentasi server production
│   ├── README.md                ← Cara pakai template production
│   ├── AGENTS.md                ← Kontrak kerja AI di server production
│   ├── docs/
│   │   ├── README.md            ← Index dokumentasi teknis server
│   │   ├── changelog.md         ← Log perubahan teknologi/arsitektur
│   │   ├── troubleshooting.md   ← Common issues & solutions
│   │   ├── architecture/
│   │   │   ├── overview.md      ← Arsitektur umum server
│   │   │   └── network-topology.md  ← Network setup & routing
│   │   ├── tech-stack/
│   │   │   ├── _TEMPLATE.md     ← Template dokumentasi komponen
│   │   │   └── {app}.md         ← Dokumentasi per aplikasi/komponen
│   │   └── operations/
│   │       ├── deployment.md    ← Deployment process
│   │       ├── backup.md        ← Backup strategy
│   │       ├── monitoring.md    ← Monitoring & alerting
│   │       └── security.md      ← Security hardening
│   └── reports-agents/
│       ├── changelog.md         ← Audit log semua tasks
│       ├── _TASK_TEMPLATE.md    ← Template laporan task
│       ├── _DAILY_SUMMARY_TEMPLATE.md  ← Template daily summary
│       └── YYYY-MM-DD/          ← Folder per tanggal
├── revamp/                      ← Analisis old system + rencana migrasi
│   ├── README.md
│   ├── old-system.md             ← Audit sistem lama
│   ├── gap-analysis.md           ← Gap old vs new
│   ├── merger-plan.md          ← Merger N:1
├── planning/                    ← Cetak biru + PROJECT BRIEF
│   ├── README.md
│   ├── _PROJECT_BRIEF_TEMPLATE.md  ← Template brief (optional)
│   ├── prd.md                   ← Product Requirements Document
│   ├── architecture.md          ← Tech stack + system design
│   ├── database.md              ← ERD + schema plan
│   ├── modules.md               ← Module/feature breakdown
│   ├── api-contract.md          ← API contract (fullstack)
│   ├── wireframe.md             ← UI/UX plan
│   └── timeline.md              ← Milestones + release plan
└── dev-docs/                    ← Living documentation
    ├── CHANGELOG.md
    ├── ai/                      ← Onboarding, tracking, laporan, commit log
    │   ├── REPO_README_TEMPLATE.md  ← Template README untuk folder kode (apps/backend/frontend)
    │   └── PRE_DEVELOPMENT_CHECKLIST_TEMPLATE.md  ← Checklist template & UI readiness
    ├── architecture/            ← API flow, backend, frontend, database
    ├── decisions/               ← ADR template
    ├── deployment/              ← Deploy + SSH + maintenance
    ├── integrations/            ← Third-party API docs
    ├── modules/                 ← Module docs (split-per-concern)
    ├── operations/              ← Server setup & maintenance docs (supervisor, cronjob, backup)
    │   ├── README.md
    │   └── _templates/          ← Template dokumentasi operations
    ├── postman/                 ← Postman collection & environment templates
    ├── reference/               ← Knowledge artifacts dari user
    │   └── template/            ← HTML template UI (Metronic, AdminLTE, dll)
    ├── security/                ← Auth & security guide (Part A-Q, comprehensive)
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
- **Visibility** — lihat semua yang dikerjakan AI via `reports/task/`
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
**Last Updated:** 2026-06-09 — v1.1 (production server documentation, operations templates, security enforcement)
