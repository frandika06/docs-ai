# START_HERE

> **Status:** GUIDANCE + DATA FILE — AI mengisi data project, tapi TIDAK mengubah instruksi di bawah "---" divider.
> **Purpose:** Titik masuk pertama untuk AI agent. Dibaca pertama kali saat onboarding.

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Ini adalah halaman onboarding untuk AI agent baru. Setelah menganalisis repository, AI WAJIB mengisi section di bawah dengan:
1. **Best reading order** — urutan baca file dokumentasi agar agent baru paham project secepat mungkin
2. **Repository quick facts** — fakta penting dalam format tabel
3. **High-priority current work** — apa yang sedang dikerjakan sekarang
4. **Safety notes** — hal-hal yang harus dihindari

### ⛔ Onboarding Mode: Project Baru vs Adopsi

**Lihat apakah `planning/` dan `revamp/` ada di root project. Cek juga apakah ada `planning/PROJECT_BRIEF.md`.**

| Kondisi | Mode | Yang Dilakukan AI |
|---------|------|------------------|
| `planning/PROJECT_BRIEF.md` ada, file planning lain kosong | **New via Brief** | Baca PROJECT_BRIEF.md → isi semua `planning/*.md` + `dev-docs/ai/*.md` → mulai coding |
| `planning/` terisi + `revamp/` ada | **New / Revamp** | Baca planning docs dulu, baru mulai coding |
| Hanya `dev-docs/` ada | **Adopsi** (project existing) | AI WAJIB lakukan **onboarding analysis** dulu |

### Mode New via PROJECT_BRIEF (Wajib untuk AI!)

Jika `planning/PROJECT_BRIEF.md` ditemukan dan file planning lain (`prd.md`, `architecture.md`, dll) masih template kosong, AI WAJIB:

1. **Baca `planning/PROJECT_BRIEF.md`** — ini brief dari user tentang project yang akan dibangun
2. **Isi semua `planning/*.md`** berdasarkan brief:
   - `prd.md` — user stories, feature list, constraints
   - `architecture.md` — tech stack, system design, project type declaration
   - `database.md` — schema plan dari fitur yang disebut
   - `modules.md` — module breakdown dari fitur brief
   - `timeline.md` — milestone dari target brief
   - `api-contract.md` — hanya jika fullstack
   - `wireframe.md` — jika ada UI
3. **Isi `dev-docs/ai/`** berdasarkan brief + planning yang baru diisi:
   - `PROJECT_CONTEXT.md` — deklarasi project type, stack, source structure
   - `PROJECT_MENTAL_MODEL.md` — pola arsitektur, request flow, risk hotspots
   - `CODING_RULES.md` — konvensi berdasarkan framework yang dipilih
   - `MODULE_MAP.md` — mapping modul ke struktur direktori
   - `AGENTS.md` — kontrak spesifik repo
4. **Konfirmasi ke user** — tampilkan ringkasan planning yang sudah diisi, minta approval sebelum coding
5. **Mulai coding** setelah user approve

### Mode Adopsi: Onboarding Analysis (Wajib!)

Jika project ini adalah project existing yang baru di-adopsi ke vibe coding (tidak ada `planning/`, tidak ada `revamp/`), AI WAJIB melakukan onboarding analysis SEBELUM menulis kode apapun:

1. **Baca seluruh codebase** — pahami struktur direktori, entry point, routing, middleware
2. **Isi `PROJECT_CONTEXT.md`** — deklarasi project type (monolith/fullstack), stack, database topology, source structure
3. **Isi `PROJECT_MENTAL_MODEL.md`** — pola arsitektur, request execution, UI pattern, risk hotspots
4. **Isi `MODULE_MAP.md`** — mapping setiap modul ke file kode aktual
5. **Isi semua file `architecture/`** — api-flow, backend-structure, frontend-structure, database
6. **Isi `CODING_RULES.md`** — ekstrak konvensi coding dari kode yang SUDAH ada
7. **Isi `CURRENT_STATE.md`** — snapshot kondisi existing: module maturity, QA state
8. **Isi `TECHNICAL_DEBT.md`** — code smell yang ditemukan, risky areas
9. **Buat folder `modules/{modul}/`** — dokumentasikan setiap modul dengan struktur split-per-concern
10. **Isi `AGENTS.md`** — aturan coding spesifik project, branch policy

Setelah onboarding selesai, AI baru boleh mulai coding task.

**When to update:**
- Pertama kali setup project (new atau adopsi)
- Saat ada modul besar baru
- Saat ada perubahan arsitektur fundamental
- Saat pivot produk

---

## Quick Facts

| Item | Value |
|------|-------|
| Repository | `{nama_repository}` |
| Project Type | `{Monolith / Fullstack}` |
| Git Location | `{apps/ | backend/ + frontend/}` |
| Stack | `{backend_framework} + {frontend_framework}` |
| DB | `{database_type}` |
| Branch dev | `{nama_branch_dev}` |
| Branch main | `main` |
| Testing | `{test_framework}` |

---

## Recommended Reading Order

Untuk memahami codebase ini, baca dengan urutan:

1. `PROJECT_CONTEXT.md` — Overview sistem dan stack
2. `PROJECT_MENTAL_MODEL.md` — Cara berpikir tentang codebase ini
3. `MODULE_MAP.md` — Mapping modul ke kode
4. `../architecture/api-flow.md` — Flow request
5. `../architecture/backend-structure.md` — Struktur backend
6. `../architecture/database.md` — Arsitektur database
7. `../architecture/frontend-structure.md` — Struktur frontend
8. `CURRENT_STATE.md` — Kondisi terkini development
9. `TASKS.md` — Task aktif dan prioritas
10. `KNOWN_ISSUES.md` — Issue yang diketahui
11. `TECHNICAL_DEBT.md` — Utang teknis
12. `../decisions/` — ADR untuk keputusan arsitektur
13. `../modules/` — Dokumentasi per modul

---

## High-Priority Current Work

**Deskripsikan di sini — AI saat onboarding akan mengisi:**

- `{prioritas_1}` — `{deskripsi singkat}`
- `{prioritas_2}` — `{deskripsi singkat}`
- `{prioritas_3}` — `{deskripsi singkat}`

---

## Safety Notes for Agents

**Isi oleh AI setelah analisis risiko codebase:**

- `{catatan_keamanan_1}`
- `{catatan_keamanan_2}`
- `{catatan_keamanan_3}`
