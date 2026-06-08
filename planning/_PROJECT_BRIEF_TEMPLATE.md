# PROJECT BRIEF — {Nama Produk}

> **Status:** OPTIONAL — Bisa diisi manual oleh user, atau dikosongkan dan biarkan AI yang bertanya (mode interaktif).
> **Dua cara pakai:**
> - **Mode A (Manual):** Copy & isi file ini → prompt AI: "baca PROJECT_BRIEF.md dan isi planning docs"
> - **Mode B (Interaktif):** Biarkan file ini kosong/tidak ada → prompt AI bebas. AI akan mendeteksi tidak ada brief lalu bertanya interaktif, menulis file ini, lalu memproses planning.

---

## 1. Apa Produk Ini?

**{1-3 kalimat — apa aplikasinya, untuk siapa, masalah apa yang diselesaikan}**

Contoh: "Aplikasi manajemen kepegawaian untuk Dinas Pendidikan Kabupaten X yang mencatat data PNS, mutasi, kenaikan pangkat, dan pensiun."

---

## 2. Tipe Project

| Item | Pilih |
|------|-------|
| Project Type | `{Monolith / Fullstack}` |
| Backend | `{Laravel / Go / Node.js / Lainnya}` |
| Frontend | `{Blade / React / Vue / Nuxt / Lainnya}` — kosongkan jika monolith backend-only |
| Database | `{MySQL / PostgreSQL / SQLite}` |

---

## 3. Fitur Utama (MVP)

**{List 5-15 fitur utama. Format bullet: "User bisa [action] agar [benefit]" }**

- Admin bisa `{mengelola data pegawai — CRUD}` agar `{data selalu up-to-date}`
- `{fitur_2}`
- `{fitur_3}`

---

## 4. User Roles

| Role | Deskripsi Singkat |
|------|-----------------|
| `{Super Admin}` | `{akses penuh ke semua fitur}` |
| `{role_2}` | `{deskripsi}` |

---

## 5. Aturan Bisnis Penting

**{2-5 aturan bisnis utama yang harus di-enforce sistem}**

- `{aturan_1 — contoh: "Kenaikan pangkat hanya bisa diproses jika masa kerja >2 tahun"}`
- `{aturan_2}`

---

## 6. Referensi / Sumber Data

**{Apakah ada file Excel, PDF, SOP, atau sistem lama yang jadi acuan? Sebutkan path-nya.}**

- `{path/ke/file — nanti ditaruh di dev-docs/reference/}`

---

## 7. Target / Deadline

| Item | Value |
|------|-------|
| Target rilis | `{YYYY-MM-DD — opsional}` |
| Jumlah user | `{estimasi}` |
