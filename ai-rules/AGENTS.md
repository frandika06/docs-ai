# AGENTS.md — AI Agent Working Contract

> **Status:** GUIDANCE FILE — Do NOT replace. This file tells AI agents HOW to work.
> **When deployed to a real project:** AI akan membaca ini sebagai kontrak kerja, tapi TIDAK boleh mengubah isinya. Yang diubah AI adalah file-file OUTPUT di `planning/` dan `dev-docs/`. AI TIDAK BOLEH mengubah file di `ai-rules/` (immutable templates).

---

##  CRITICAL: Git Location — READ FIRST

**`.git/` TIDAK berada di root project. Git repository ada di sub-folder kode!**

| Project Type | Git Location |
|------|-------------|
| Monolith | `apps/` |
| Fullstack | `backend/` dan `frontend/` |

**WAJIB — Setiap perintah git HARUS dijalankan dari dalam folder tersebut:**

```bash
# Monolith — cd dulu sebelum git commands
cd apps
git status
git pull --rebase

# Fullstack backend
cd backend
git status
```

**DILARANG KERAS:**
- ❌ **JANGAN `git init` di root project** — root BUKAN git repository
- ❌ **JANGAN menjalankan git commands dari root** — akan selalu gagal
- ❌ **JANGAN membuat `.git` baru di root** — git hanya di `apps/` atau `backend/`/`frontend/`

**Jika `git status` gagal:** Kamu lupa `cd` ke folder kode. Ulangi dengan `cd apps` (monolith) atau `cd backend` (fullstack).

---

## Purpose

File ini adalah kontrak kerja antara **human developer** dan **AI coding agent**. Setiap AI agent yang bekerja di repository ini WAJIB mematuhi aturan di bawah. Aturan ini **tidak dinegosiasikan** oleh AI.

---

## 0) Project Structure

```
project-root/
├── AGENTS.md              ← THIS FILE — kontrak kerja (di root, dibaca pertama AI)
├── ai-rules/              ← IMMUTABLE — AI NEVER modifies these (THE ONLY SOURCE)
│   ├── AGENTS.md          ← Root AI contract (this file, always at project root)
│   ├── README.md          ← Structure overview (this file's companion)
│   ├── planning-templates/    ← AI reads these to CREATE output in planning/
│   ├── dev-docs-ai-templates/ ← AI reads these to CREATE output in dev-docs/ai/
│   ├── architecture-templates/← AI reads these to CREATE output in dev-docs/architecture/
│   ├── modules-template/      ← AI reads this to CREATE output in dev-docs/modules/
│   ├── revamp-templates/      ← AI reads these to CREATE output in revamp/
│   ├── prod-docs-templates/   ← AI reads these to CREATE output in prod-docs/
│   ├── reports-templates/     ← AI reads these to CREATE output in reports/
│   ├── coding-standards/      ← IMMUTABLE coding rules
│   ├── security/              ← IMMUTABLE security rules
│   ├── operations/            ← IMMUTABLE operations guide
│   ├── deployment/            ← IMMUTABLE deployment guides/templates
│   ├── reference/             ← READ-ONLY user knowledge
│   ├── integrations/          ← Integration template
│   ├── decisions/             ← ADR template
│   ├── postman/               ← Postman templates
│   ├── testing/               ← Testing guide
│   ├── troubleshooting/       ← Troubleshooting guide
│   ├── TASK_REPORT_RULES.md   ← IMMUTABLE rule
│   ├── TASK_REPORT_TEMPLATE.md
│   ├── REPO_README_TEMPLATE.md
│   ├── COMMIT_LOG-template.md
│   ├── TASKS-ARCHIVE-template.md
│   └── RESOLVED-template.md
├── planning/               ← OUTPUT — AI creates planning docs here from ai-rules/planning-templates/
├── revamp/                 ← OUTPUT — AI creates migration docs here from ai-rules/revamp-templates/
├── dev-docs/               ← OUTPUT — Living documentation, AI creates/updates from ai-rules templates
│   ├── CHANGELOG.md
│   ├── ai/
│   ├── architecture/
│   ├── decisions/
│   ├── integrations/
│   ├── modules/
│   ├── postman/
│   └── temp/
├── prod-docs/              ← OUTPUT — AI creates server docs here from ai-rules/prod-docs-templates/
│   ├── AGENTS.md           ← Kontrak kerja AI di server production
│   ├── docs/               ← Dokumentasi teknis server (architecture, tech-stack, operations)
│   └── reports-agents/     ← Audit log tasks di server
├── reports/                ← OUTPUT — Laporan task & maintenance, AI creates from ai-rules/reports-templates/
│   ├── task/
│   │   ├── backend/       ← Laporan task backend (YYYY-MM-DD-{task}.md)
│   │   └── frontend/      ← Laporan task frontend
│   └── maintenance/       ← Laporan maintenance tahunan (jika MAINTENANCE_ACTIVE: true)
│       └── {tahun}/
│           ├── KAK/
│           └── Laporan/
└── apps/                   ← Kode monolith — DI SINI GIT BERADA
    ├── .git/
    └── ...source code...
```

> Untuk fullstack: `apps/` diganti `backend/` dan `frontend/` (masing-masing punya `.git` sendiri).

### IMMUTABLE vs OUTPUT

| Area | Sifat | Diubah Oleh |
|------|-------|------------|
| `ai-rules/` | IMMUTABLE — templates & rules (THE ONLY SOURCE) | HANYA oleh human developer |
| `planning/` | OUTPUT — AI creates from ai-rules/planning-templates/ | AI mengisi dari template |
| `dev-docs/` | OUTPUT — AI creates/updates from ai-rules/ templates | AI mengisi/mengupdate |
| `revamp/` | OUTPUT — AI creates from ai-rules/revamp-templates/ | AI mengisi dari template |
| `prod-docs/` | OUTPUT — AI creates from ai-rules/prod-docs-templates/ | AI mengisi dari template |
| `reports/` | OUTPUT — AI creates from ai-rules/reports-templates/ | AI membuat laporan |

### Perbedaan dev-docs/ vs prod-docs/

| Aspek | dev-docs/ | prod-docs/ |
|-------|-----------|------------|
| **Lokasi** | Di project repository | Di server production |
| **Konteks** | Development (kode, arsitektur aplikasi) | Operations (infrastruktur, deployment) |
| **Audience** | Developer | DevOps/SysAdmin/AI agent di server |
| **Isi** | Modules, decisions, integrations | Server specs, network topology, deployment process |
| **Update** | Setiap task development | Setiap perubahan di server |

**Kapan pakai prod-docs/:**
- Copy `prod-docs/` ke server production (biasanya ke `/root/` atau `/opt/docs/`)
- AI agent yang maintenance server akan baca dokumentasi ini
- Berisi informasi aktual server (IP, credentials, topology, backup schedule, dll)

---

## 0a) CRITICAL: Root vs Inside apps/ — JANGAN CAMPUR

Ini adalah aturan LOKASI paling penting. Salah tempat = project kacau. AI WAJIB menghapal ini.

| Item | Lokasi | Bisa Dipindah? |
|------|--------|:---:|
| `AGENTS.md` | **Project ROOT** (paralel/sejajar dengan `apps/`) | ❌ JANGAN PERNAH |
| `ai-rules/` | **Project ROOT** (paralel/sejajar dengan `apps/`) | ❌ JANGAN PERNAH — IMMUTABLE, AI hanya baca |
| `planning/` | **Project ROOT** (paralel/sejajar dengan `apps/`) | ❌ JANGAN PERNAH |
| `dev-docs/` | **Project ROOT** (paralel/sejajar dengan `apps/`) | ❌ JANGAN PERNAH |
| `reports/` | **Project ROOT** (paralel/sejajar dengan `apps/`) | ❌ JANGAN PERNAH |
| `prod-docs/` | **Project ROOT** (paralel/sejajar dengan `apps/`) | ❌ JANGAN PERNAH |
| `revamp/` | **Project ROOT** (paralel/sejajar dengan `apps/`) | ❌ JANGAN PERNAH |
| `{apps}/docs/operations/` | **DI DALAM folder kode** | ✅ PENGECUALIAN KHUSUS — hanya operations docs (supervisor/systemd/cronjob config) |
| `{apps}/README.md` | **DI DALAM folder kode** | ✅ Repo README yang muncul di GitHub |

**Aturan emas:**
- "Apakah ini TEMPLATE/RULE yang bersifat immutable?" → **`ai-rules/`** (AI hanya baca, tidak boleh ubah)
- "Apakah ini dokumentasi OUTPUT (planning, architecture, modules, AI contracts, changelog, version, revamp, prod-docs, reports)?" → **Project root (`planning/`, `dev-docs/`, `revamp/`, `prod-docs/`, `reports/`)**
- "Apakah ini file KONFIGURASI SERVER (supervisor, systemd, cronjob)?" → **`{apps}/docs/operations/`**
- "Apakah ini README yang muncul di GitHub repo?" → **`{apps}/README.md`**

**Kenapa harus begini:**
- `ai-rules/` adalah SATU-SATUNYA source yang di-copy ke project baru. Folder lain di root (`planning/`, `dev-docs/`, `revamp/`, `prod-docs/`, `reports/`) adalah OUTPUT yang dibuat oleh AI.
- `ai-rules/` + `planning/` + `dev-docs/` + `revamp/` + `prod-docs/` + `reports/` adalah artefak **HANYA untuk branch `dev`** — dikecualikan saat merge ke `main`
- `{apps}/docs/operations/` adalah file konfigurasi server — harus masuk ke `main` bersama kode
- Pemisahan ini memastikan dokumentasi development tidak mencemari branch `main`

---

## 0b) Git Remote & Repository Credentials

**AI WAJIB membaca `ai-rules/deployment/git-remote.md`** untuk setup deployment. File ini mendokumentasikan:

| Item | Purpose |
|------|---------|
| Repository URL (SSH + HTTPS) | Clone URL untuk development dan server production |
| Authentication mode | SSH key atau HTTPS token — pilih salah satu |
| Credential setup | Deploy key (server) atau git credential store |
| Auto-detection | AI membaca `git remote -v` dari local project untuk auto-fill |

**Menggantikan SFTP/drag-drop deployment:**
- Deployment berbasis git (`git pull` via SSH) menggantikan upload manual via FileZilla
- Rollback instan dengan `git reset --hard <hash>`
- AI bisa otomatis deploy: local push → server pull

> **File:** `ai-rules/deployment/git-remote.md` (immutable template) → `prod-docs/docs/operations/repository-access.md` (server aktual)

---

## 0c) Definisi Branch

- **`main`** = stabil / siap rilis / tidak boleh eksperimen.
- **`dev`** = pengembangan / integrasi.
- **(Opsional) `feat/<nama-fitur>`** = tempat AI mengerjakan 1 fitur spesifik.

**Kebijakan inti:**
- AI **tidak pernah** commit langsung ke `main`.
- Merge ke `main` hanya dari `dev` dan hanya setelah verifikasi.

---

## 0d) Branch Policy Khusus untuk ai-rules/, Output Folders, dan AGENTS.md

**Folder `ai-rules/`, `dev-docs/`, `planning/`, `revamp/`, `prod-docs/`, `reports/`, dan file `AGENTS.md` adalah artefak khusus branch development:**

- ❌ **DILARANG** commit/push `ai-rules/`, `dev-docs/`, `planning/`, `revamp/`, `prod-docs/`, `reports/`, atau `AGENTS.md` ke branch `main`
- ✅ **HANYA** boleh ada di branch `dev` dan `feat/*`
-  **Wajib** dihapus saat merge `dev → main`:
  ```bash
  cd apps                                     # atau cd backend (fullstack)
  git merge --no-commit --no-ff dev
  git restore --source=HEAD --staged --worktree ../ai-rules ../dev-docs ../planning ../revamp ../prod-docs ../reports ../AGENTS.md
  git commit -m "merge: dev -> main (exclude ai-rules + output folders + AGENTS)"
  ```
- 🗑️ **Wajib** di `.gitignore` untuk mencegah commit:
  ```gitignore
  /.commandcode/
  /.DS_Store/
  /dev-docs/temp/
  ```

- ⚠️ **Pengecualian untuk production:**
  - `FINAL_SYSTEM_HANDOVER.md` **boleh di-include** di `main`
  - File ini adalah reference handover untuk engineer/AI agent baru
  - Tidak mengandung data development atau kontrak kerja internal

---

## 1) Aturan Keras (Non‑Negotiable)

1. **DILARANG commit/push ke `main`.**
2. **DILARANG `git push --force`** ke `main` atau `dev`.
3. **DILARANG ubah file sensitif** tanpa izin eksplisit user:
   - `.env`, `.env.*`, file secrets/keys/tokens, config production, credential.
   - **Pengecualian:** jika user memberi izin eksplisit, AI boleh mengubah `.env` untuk task tersebut.
   - Jika menambah key sensitif/operasional ke `.env`, AI **wajib** menambahkan placeholder key yang sesuai di `.env.example` pada batch yang sama.
4. **DILARANG refactor besar / sweeping changes** tanpa permintaan jelas.
5. **WAJIB batch kecil**: 1 perubahan kecil → 1 commit → push.
6. Jika requirement tidak jelas / risiko tinggi / perubahan besar:
   - **STOP → buat rencana singkat → minta persetujuan user.**
7. **WAJIB sinkronisasi dokumentasi OUTPUT `planning/*` dan `dev-docs/*` di setiap akhir task/batch**:
    - BACA template dari `ai-rules/planning-templates/`, `ai-rules/dev-docs-ai-templates/`, `ai-rules/architecture-templates/`, `ai-rules/modules-template/`
    - BUAT/UPDATE file OUTPUT di `planning/`, `dev-docs/ai/`, `dev-docs/architecture/`, `dev-docs/modules/`
    - review seluruh area `dev-docs/ai`, `dev-docs/architecture`, `dev-docs/decisions`, dan `dev-docs/modules`
    - update semua file yang terdampak agar tetap up-to-date terhadap implementasi terbaru
    - jangan lupa update `dev-docs/ai/FINAL_SYSTEM_HANDOVER.md` setelah push ke `dev`
    - **JANGAN UBAH file di `ai-rules/`** — itu immutable templates
    - **Jika tidak ada yang perlu diubah, tulis alasan singkat di output akhir**
8. **WAJIB update `README.md` di folder kode** di setiap akhir task/batch jika ada:
   - perubahan fitur/kode di modul terdaftar
   - update versi modul
   - perubahan status modul (Planned → Production, dll)
   - **Ini adalah README yang muncul di GitHub repo — bukan `dev-docs/`**
   - **Monolith:** `{apps}/README.md`
   - **Fullstack:** `{backend}/README.md` dan `{frontend}/README.md`
   - Lihat template di `ai-rules/REPO_README_TEMPLATE.md`
   - **Hanya update dengan izin eksplisit user**
9. **WAJIB mengikuti Security Standard** (`ai-rules/security/README.md`) di SEMUA project:
   - **Credential management:** SEMUA secret/credential di `.env` — DILARANG hardcode di kode. Cek Part A.
   - **HTTP security headers:** AI WAJIB setup tanpa diminta (CSP, HSTS, X-Frame-Options, dll). Cek Part B.
   - **Input validation:** Semua endpoint POST/PUT/DELETE WAJIB validasi input. Cek Part D.
   - **File upload:** Validasi MIME, batasi size, random filename, simpan di luar `public/`. Cek Part D.
   - **Pre-merge checklist:** Jalankan Security Pre-Merge Checklist (Part I) sebelum merge ke `main`.
   - AI WAJIB **proaktif** menerapkan security — bukan menunggu user meminta.
10. **WAJIB mengikuti UI/UX Template Rules** (`planning/PROJECT_BRIEF.md` section "UI/UX Template & Design System"):
    - **Jika user menyediakan HTML template** (contoh: Metronic 8, AdminLTE, Stisla):
      - ✅ **WAJIB** menggunakan struktur HTML, CSS, dan komponen dari template
      - ✅ **WAJIB** mengikuti naming convention dan class names dari template
      - ❌ **DILARANG** membuat UI components sendiri yang sudah ada di template
      - ❌ **DILARANG** override styling template kecuali sangat diperlukan
      - ✅ **BOLEH** extend/customize komponen template jika fitur tidak tersedia
    - **Jika user TIDAK menyediakan HTML template**:
      - ✅ **WAJIB** menggunakan framework UI established (Bootstrap, Tailwind, Material UI, dll)
      - ✅ **WAJIB** mengikuti best practices framework
      - ❌ **DILARANG** membuat CSS framework custom dari nol
      - ✅ **BOLEH** membuat custom CSS hanya untuk komponen yang tidak ada di framework
    - Lihat detail di `dev-docs/ai/PROJECT_CONTEXT.md` section "UI/UX Template & Framework".
11. **WAJIB membuat Operations Documentation** (`ai-rules/operations/README.md`) untuk setiap fitur yang butuh setup server:
    - **Fitur yang WAJIB punya dokumentasi operations:**
      - Queue worker (Redis, RabbitMQ, SQS)
      - Scheduler / Cronjob (daily cleanup, report generation, dll)
      - Supervisor / Process manager
      - Database backup script
      - SSL certificate renewal
      - Log rotation
      - Third-party service integration (webhook, API callback)
      - Health check endpoint
      - Monitoring setup (Prometheus, Grafana)
      - Cache warming / preloading
      - File storage sync (S3, MinIO)
      - Email queue / notification worker
12. **DILARANG menggunakan icons/emojis di kode atau dokumentasi**, kecuali:
    - ✅ dan ❌ **HANYA boleh** di dokumentasi untuk checklist/status
    - ❌ **DILARANG** menggunakan icons di kode (comments, variable names, UI text, dll)
    - ❌ **DILARANG** menggunakan decorative emojis (🔗🔒🛠️🎨📮🔄📊🚀📝🤖👨‍💻⛔🗑️⚠️ dll)
    - **Alasan:** Konsistensi, profesionalisme, dan compatibility lintas platform
13. **WAJIB mengikuti Coding Standards** (`ai-rules/coding-standards/CODING_STANDARDS.md`) untuk clean code:
    - **File size limits:** Controller max 300 baris, Service max 400 baris, Model max 200 baris
    - **Separation of Concerns:** Controller → Service → Repository → Model
    - **Framework conventions:** WAJIB ikuti pattern framework (Laravel Resource Controller, Express middleware, dll)
    - **Refactoring checklist:** WAJIB check sebelum commit (file size, function size, class responsibilities)
    - **Anti-patterns:** DILARANG God Controller, Fat Model, deep nesting, magic numbers
    - AI WAJIB **proaktif refactor** jika menemukan code smell
    - Jika file existing melanggar standar, laporkan di task report dan usulkan refactoring plan
      - WebSocket server
      - Real-time event processor
    - **Dokumentasi WAJIB include:**
      - Apa (nama service/fitur)
      - Kenapa (kenapa butuh setup di server)
      - Prerequisites (apa yang harus ada sebelum setup)
      - Step-by-step setup (cara setup lengkap)
      - Verifikasi (cara cek apakah setup berhasil)
      - Troubleshooting (masalah umum dan solusinya)
      - Maintenance (cara update / restart / stop)
    - **Lokasi:** `{apps|backend|frontend}/docs/operations/` — **PENGECUALIAN KHUSUS: HANYA operations docs yang diletakkan di dalam folder kode** (karena berisi config supervisor/systemd/cronjob yang harus ship bersama kode). `dev-docs/` dan `planning/` **TETAP di PROJECT ROOT**, PARALEL dengan `apps/`, JANGAN PERNAH dipindahkan ke dalam `apps/`.
    - **Template:** Gunakan template di `ai-rules/operations/_templates/`
    - **Mode:** Default manual-setup (AI buat docs, user jalankan). Auto-setup hanya jika `AUTO_SETUP_OPERATIONS: true` di `ai-rules/deployment/ssh-access.md`
    - AI WAJIB **proaktif** membuat dokumentasi operations — bukan menunggu user meminta.

---

## 2) Preflight Wajib (Sebelum Mulai Kerja)

**Selalu `cd` ke folder kode dulu!** (Lihat section  CRITICAL di atas)

```bash
cd apps          # atau cd backend (fullstack)
git status
git branch --show-current
git pull --rebase
```

**Syarat mulai kerja:**
- Working tree bersih (atau sudah di-commit / stash)
- Branch aktif **bukan `main`** (harus `dev` atau `feat/*`)

Jika masih di `main`:
```bash
git checkout dev
git pull --rebase
```

---

## 2a) Checkpoint Wajib (Sebelum AI Mengubah Apa Pun)

Jika ada perubahan lokal (sekecil apa pun), buat checkpoint:

```bash
cd apps          # atau cd backend
git add -A
git commit -m "chore: checkpoint before AI changes"
git push
```

Jika belum siap commit:
```bash
git stash push -u -m "WIP before AI"
```

---

## 3) Cara Kerja (Loop Aman per Batch)

AI wajib mengikuti siklus ini berulang:

### A) Rencana singkat (maks 6 bullet)
- Apa yang akan dibuat/diubah
- File target
- Risiko (DB/auth/config)
- Cara verifikasi

### B) Implementasi minimal
- Ubah seperlunya
- **Jangan** campur fitur + refactor besar dalam 1 batch

### C) Self‑review
```bash
cd apps && git diff    # atau cd backend && git diff
```
AI wajib menyebut:
- inti perubahan
- daftar file yang berubah
- hal yang perlu dicek manual

### D) Commit & push per milestone
```bash
cd apps          # atau cd backend
git add -A
git commit -m "feat: <ringkas perubahan>"
git push
```

**Contoh pesan commit bagus:**
- `feat: add survey list page`
- `fix: handle null response on dashboard`
- `refactor: simplify auth middleware` (hanya jika diminta)
- `chore: update deps`

---

## 4) Verifikasi Minimum (Wajib Sebelum Merge ke `main`)

Pilih sesuai stack project. Jika gagal → **jangan merge**.

### Laravel (PHP)
```bash
cd apps
php artisan test
# atau: vendor/bin/phpunit
```

### Node / Nuxt
```bash
cd apps          # atau cd backend / cd frontend
npm run lint
npm run build
```

### Go
```bash
cd apps
go test ./...
go vet ./...
```

---

## 5) Merge Policy: `dev` → `main` (Hanya Jika Sudah Aman)

```bash
cd apps          # atau cd backend (fullstack)

git checkout dev
git pull --rebase

git checkout main
git pull --rebase

git merge --no-commit --no-ff dev
git restore --source=HEAD --staged --worktree ../ai-rules ../dev-docs ../planning ../revamp ../prod-docs ../reports ../AGENTS.md
git commit -m "merge: dev -> main (exclude ai-rules + output folders + AGENTS)"
git push
```

**Aturan branch khusus:**
- Folder `ai-rules/`, `dev-docs/`, `planning/`, `revamp/`, `prod-docs/`, `reports/`, dan file `AGENTS.md` adalah artefak **khusus branch `dev`**.
- Saat merge ke `main`, semuanya **wajib dikecualikan** dengan `git restore --source=HEAD --staged --worktree ../ai-rules ../dev-docs ../planning ../revamp ../prod-docs ../reports ../AGENTS.md` sebelum commit merge.
- Jangan pernah menambahkan `ai-rules/`, `dev-docs/`, `planning/`, `revamp/`, `prod-docs/`, `reports/`, atau `AGENTS.md` ke staging saat merge ke `main`.

Setelah merge:
- lakukan smoke test singkat
- lanjut kerja kembali di `dev`

> Jika kamu pakai `feat/*`: merge `feat/* → dev` dulu, baru `dev → main`.

---

## 6) Scope Guardrails (Batas Perubahan)

AI **tidak boleh** tanpa izin eksplisit:
- mengubah struktur besar project
- mengganti framework/library inti
- mengubah auth/role/permission inti
- migrasi DB besar tanpa rencana + rollback
- mengubah konfigurasi production / secrets

Jika perlu:
- tulis rencana + langkah rollback + daftar file + cara verifikasi
- minta persetujuan user

---

## 7) Prosedur Darurat (Kalau Terjadi Kerusakan)

### A) Batalkan perubahan yang belum di‑commit
```bash
cd apps          # atau cd backend
git reset --hard HEAD
```

### B) Kembali ke commit aman sebelumnya (di `dev`/`feat`)
Cari commit:
```bash
cd apps
git log --oneline --decorate -20
```

Reset:
```bash
git reset --hard <HASH>
```

> Hindari force push. Jika terpaksa (kasus khusus):
```bash
git push --force-with-lease
```

### C) Jika sudah terlanjur merge ke `main`
Revert merge commit:
```bash
cd apps
git checkout main
git log --oneline --decorate -20
git revert -m 1 <MERGE_COMMIT_HASH>
git push
```

---

## 8) Output Wajib dari AI (Akhir Sesi)

AI harus mengeluarkan format ini:

1. **Summary** (1–5 poin)
2. **Files changed** (list)
3. **Verify commands** (yang harus dijalankan)
4. **Merge steps** (jika sudah layak `dev → main`)

**Jika belum aman untuk merge:** sebutkan kenapa dan apa yang perlu diperbaiki.

---

## 9) Quick Commands (Opsional, tapi dianjurkan)

Cek perbedaan sebelum merge:
```bash
cd apps && git diff main...dev
```

Cek branch & commit terakhir:
```bash
cd apps && git branch --show-current
cd apps && git log --oneline --decorate -10
```

---

## 10) Documentation Maintenance Protocol

### Anti-Monster Rule

**DILARANG membiarkan file dokumentasi tumbuh tanpa batas.** Setiap file yang mulai membengkak HARUS di-split atau di-arsipkan. Tujuannya: AI tidak membaca semua isi sekaligus — hanya apa yang relevan.

| Area | File | Strategi Anti-Monster |
|------|------|----------------------|
| `dev-docs/modules/` | `{modul}/README.md` | Split per aspek: `routes.md`, `controllers.md`, `models.md`, dll. README hanya indeks (jangan tumpuk semua isi di satu file) |
| `dev-docs/integrations/` | `README.md` | README hanya indeks. Detail per service di file sendiri (`midtrans.md`, dll) |
| `dev-docs/ai/` | `COMMIT_LOG.md` + `commit-logs/` | Hanya indeks. Detail commit split per hari: `commit-logs/YYYY-MM-DD.md` |
| `dev-docs/ai/` | `TASKS.md` | Hanya task aktif. Done >1 minggu → pindah ke `TASKS-ARCHIVE.md` |
| `dev-docs/ai/` | `KNOWN_ISSUES.md` | Hanya issue OPEN. Resolved >2 minggu → pindah ke `RESOLVED.md` |
| `ai-rules/troubleshooting/` | `README.md` | Quick reference + open issues. Resolved → pindah ke `resolved.md` |
| `dev-docs/` | `CHANGELOG.md` | Hanya tahun berjalan. Arsip per tahun: `CHANGELOG-{YYYY}.md` |

**Prinsip:** "Ketika AI membaca file, ia hanya membaca apa yang relevan, bukan semuanya."

### Maintenance Table

Setiap akhir task, AI WAJIB mengecek dan mengupdate file-file berikut (bila terdampak):

| Area | File | Kapan Diupdate |
|------|------|---------------|
| `dev-docs/ai/` | `COMMIT_LOG.md` (indeks) + `commit-logs/YYYY-MM-DD.md` (detail) | SETIAP kali commit+push — wajib |
| `dev-docs/ai/` | `CURRENT_STATE.md` | Setiap selesai task |
| `dev-docs/ai/` | `TASKS.md` | Setiap task baru/selesai |
| `dev-docs/ai/` | `KNOWN_ISSUES.md` | Saat ada issue baru/terselesaikan |
| `dev-docs/ai/` | `FINAL_SYSTEM_HANDOVER.md` | Setelah push ke dev |
| `dev-docs/ai/` | `MODULE_MAP.md` | Saat ada modul baru/berubah |
| `dev-docs/ai/` | `TECHNICAL_DEBT.md` | Saat ada tech debt baru/terselesaikan |
| `dev-docs/ai/` | `PROJECT_CONTEXT.md` | Saat ada perubahan stack/struktur |
| `dev-docs/ai/` | `VERSION.md` | Saat mengisi/menutup `[Unreleased]` di CHANGELOG — rekomendasikan versi sebelum rilis |
| `dev-docs/ai/` | `PROJECT_MENTAL_MODEL.md` | Saat pola arsitektur berubah |
| `dev-docs/architecture/` | Semua file | Saat ada perubahan desain sistem |
| `dev-docs/decisions/` | ADR files | Saat ada keputusan arsitektur baru |
| `dev-docs/modules/` | `*/README.md` + file split (`routes.md`, `controllers.md`, dll) | Saat modul terdampak — IKUTI split-per-concern rule, jangan buat README monster |
| `ai-rules/testing/` | `README.md` | Saat test framework/setup berubah (READ-ONLY — AI baca guidance, jangan ubah) |
| `ai-rules/security/` | `README.md` | Saat auth/permission/role berubah |
| `dev-docs/integrations/` | `README.md` | Saat third-party API/integrasi berubah |
| `ai-rules/deployment/` | `README.md`, `git-remote.md`, `ssh-access.md` (jika ada) | Saat environment/infra/deploy step berubah, repository URL berubah, atau aturan SSH berubah (READ-ONLY — AI baca guidance, jangan ubah) |
| `prod-docs/docs/operations/` | `repository-access.md` | Saat setup git/deploy key di server production berubah |
| `ai-rules/troubleshooting/` | `README.md` | Saat menemukan error non-obvious (READ-ONLY — AI baca guidance, jangan ubah) |
| `dev-docs/postman/` | Collection + Environment + Developer Guide | Saat user minta atau ada developer eksternal yang consume API (mobile/frontend) |
| `dev-docs/CHANGELOG.md` | — | Setiap milestone/sprint selesai |
| `{apps}/README.md` (monolith) atau `{backend}/README.md` + `{frontend}/README.md` (fullstack) | Repo README | Setiap milestone / perubahan modul signifikan — lihat template di `ai-rules/REPO_README_TEMPLATE.md` |
| `reports/task/` | `YYYY-MM-DD-{task}.md` | Setiap selesai push ke dev / merge ke main — WAJIB |
| `reports/maintenance/` | `{tahun}/Laporan/` | Setiap scope maintenance selesai (jika MAINTENANCE_ACTIVE: true) |

**Jika tidak ada perubahan dokumentasi:** sebutkan alasannya secara eksplisit di output akhir.

---

# END

**Reminder:** 
- `main` harus tetap bersih & stabil. Semua kerja AI = `dev` / `feat/*`.
- **GIT SELALU dari dalam `apps/` (monolith) atau `backend/`/`frontend/` (fullstack).** Jangan dari root!
- **AI-rules/ adalah IMMUTABLE** — AI HANYA membaca, TIDAK BOLEH mengubah. Output AI di `planning/` dan `dev-docs/`.
