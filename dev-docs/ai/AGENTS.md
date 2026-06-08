# AGENTS (AI Working Contract for This Repo)

> **Status:** GUIDANCE FILE — Do NOT replace. AI harus mengikuti kontrak ini tapi TIDAK boleh mengubah isinya.
> **Purpose:** Ringkasan aturan kerja spesifik untuk repository ini. Melengkapi `AGENTS.md` root.

---

## Branch and Git Policy

**Isi oleh AI saat pertama kali menganalisis repo:**
- Sebutkan branch aktif untuk development (`dev` atau lainnya)
- Konfirmasi kebijakan branch yang berlaku
- Tambahkan aturan git spesifik project (misal: signed commits, branch naming convention selain `feat/*`)

```markdown
## Branch and Git Policy

1. Kerja di `{branch_development}` (atau `feat/*`), bukan `main`.
2. Jangan force push ke `main`/`{branch_development}`.
3. Lakukan batch kecil: perubahan jelas, commit jelas.
4. Lakukan preflight sebelum perubahan:
   - `git status`
   - `git branch --show-current`
   - `git pull --rebase` (jika working tree bersih)

5. [Tambahan spesifik project — contoh: "Signed commits wajib", "Branch naming: feat/JIRA-123-deskripsi"]
```

---

## Change Scope Rules

**Isi oleh AI saat pertama kali menganalisis repo:**
- Definisikan batasan perubahan spesifik project
- Identifikasi file/direktori yang tidak boleh disentuh tanpa izin

```markdown
## Change Scope Rules

- Hindari refactor besar tanpa kebutuhan langsung.
- Jangan sentuh konfigurasi sensitif/secret.
- Fokus pada root cause, bukan symptom patch.
- Jangan rollback perubahan user yang tidak terkait task.

- [Tambahan spesifik project — contoh: "Jangan ubah file di /migrations tanpa diskusi", "Jangan sentuh /infrastructure/terraform/"]
```

---

## Coding and Architecture Expectations

**Isi oleh AI setelah analisis arsitektur project:**
- Pola coding yang harus diikuti (contoh: Controller-centric, Service Layer, Repository pattern)
- Konvensi spesifik (naming, namespace, folder structure)
- Aturan framework spesifik

```markdown
## Coding and Architecture Expectations

- [Contoh: "Gunakan Controller-Centric flow: Request -> Controller -> Service -> Model"]
- [Contoh: "Semua route wajib pakai RBAC middleware"]
- [Contoh: "Naming convention: PascalCase untuk controller, camelCase untuk method"]
- [Contoh: "Gunakan Laravel Route Groups untuk module isolation"]
```

---

## Commit Message Format + COMMIT_LOG

**Isi oleh AI — setiap commit WAJIB format tertentu + dicatat di COMMIT_LOG:**

```markdown
## Commit Message Format + COMMIT_LOG

Setiap git commit WAJIB menggunakan format structured message:

```
type: judul singkat (1 baris)

Body (2-5 baris):
- Apa yang dikerjakan
- Kenapa dilakukan
- Dampak perubahan

Co-authored-by: {nama_model_AI}
```

**Type:** `feat` / `fix` / `refactor` / `chore` / `docs` / `style` / `test`

**Examples:**
- `feat: add survey list page with DataTables server-side`
- `fix: handle null response on dashboard widget`
- `refactor: extract validation logic to FormRequest`

**COMMIT_LOG:** Setiap commit + push, WAJIB mencatat di `dev-docs/ai/commit-logs/YYYY-MM-DD.md` (1 file per hari) + update indeks di `dev-docs/ai/COMMIT_LOG.md`:
- Format per file: hash (short + full), type, title, description, files changed, co-author
- Indeks di `COMMIT_LOG.md` hanya berisi daftar hari + link
- Ini jadi referensi rollback — user bisa lihat log dan minta revert ke hash spesifik
- Update SETIAP kali commit+push, jangan ditunda
```

---

## Task Reporting Rules

**Isi oleh AI — setiap task selesai WAJIB buat laporan:**

```markdown
## Task Reporting Rules

Setiap task yang selesai dan sudah di-push ke dev (atau merge ke main), AI WAJIB membuat laporan task:
- Path: `reports/Task/backend/YYYY-MM-DD-{nama-task}.txt` (backend) atau `reports/Task/frontend/YYYY-MM-DD-{nama-task}.txt` (frontend)
- Isi: deskripsi, tujuan, file yang diubah, snapshot before vs after, hasil UAT
- Wajib UAT mandiri sebelum push — test sukses & edge case
- Lihat [TASK_REPORT_RULES.md](./TASK_REPORT_RULES.md) untuk aturan lengkap
- Lihat [TASK_REPORT_TEMPLATE.md](./TASK_REPORT_TEMPLATE.md) untuk template laporan
```

---

## Communication Style for Future Agents

```markdown
## Communication Style for Future Agents

- Ringkas, langsung ke hasil.
- Bedakan fakta vs asumsi.
- Untuk ketidakpastian tulis: **Assumption based on repository analysis**.
- Gunakan format tabel untuk data terstruktur.
- Selalu sebutkan file path lengkap saat merujuk kode.
```
