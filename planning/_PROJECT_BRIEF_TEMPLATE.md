# PROJECT BRIEF — {Nama Produk}

> **Status:** OPTIONAL — Bisa diisi manual oleh user, atau dikosongkan dan biarkan AI yang bertanya (mode interaktif).
> **Dua cara pakai:**
> - **Mode A (Manual):** Copy & isi file ini → prompt AI: "baca PROJECT_BRIEF.md dan isi planning docs"
> - **Mode B (Interaktif):** Biarkan file ini kosong/tidak ada → prompt AI bebas. AI akan mendeteksi tidak ada brief lalu bertanya interaktif, menulis file ini, lalu memproses planning.
> **Sections bertanda `*` (bintang) wajib diisi. Sisanya opsional — hapus jika tidak relevan.**

---

## 1. Vision ⭐

### Elevator Pitch

**{1-3 kalimat — apa produk ini, untuk siapa, dan nilai utamanya}**

Contoh: "EAG adalah platform Virtual Engineering Team yang memungkinkan satu developer bekerja dengan banyak AI Agent spesialis menggunakan berbagai provider dan model AI secara terpusat."

### Problem Statement ⭐

**{Masalah spesifik apa yang diselesaikan? Sebutkan pain points user saat ini.}**

- `{pain_point_1}`
- `{pain_point_2}`
- `{pain_point_3}`

---

## 2. Project Type & Tech Stack ⭐

| Item | Pilih |
|------|-------|
| Project Type | `{Monolith / Fullstack}` |
| Backend Framework | `{Laravel / Go-Fiber / Node.js-Express / NestJS / lainnya}` |
| Frontend Framework | `{Blade / React / Vue / Nuxt / Next.js / lainnya}` — kosongkan jika monolith backend-only |
| Database | `{MySQL / PostgreSQL / SQLite / MongoDB}` |
| Cache | `{Redis / Memcached / tidak ada}` |
| Queue | `{Redis Streams / RabbitMQ / SQS / tidak ada}` |
| Storage | `{Local / S3 / MinIO / tidak ada}` |
| Monitoring | `{Prometheus+Grafana / Sentry / tidak ada}` |
| Deployment | `{Docker Compose / Kubernetes / VPS manual / lainnya}` |

---

## 3. Core Features (MVP) ⭐

**{List semua fitur yang HARUS ada di rilis pertama. Format: "Fitur X agar user bisa [action]"}**

- `{fitur_1}`
- `{fitur_2}`
- `{fitur_3}`
- `{fitur_4}`
- `{fitur_5}`
- `{fitur_6}`
- `{fitur_7}`
- `{fitur_8}`

---

## 4. Non-Goals / Out of Scope ⭐

**{Apa yang TIDAK akan dibangun di Phase 1? Ini sama pentingnya dengan MVP — mencegah scope creep.}**

- `{item_yang_tidak_dibangun_1}`
- `{item_yang_tidak_dibangun_2}`
- `{item_yang_tidak_dibangun_3}`

---

## 5. User Roles & Permissions ⭐

| Role | Deskripsi | Level Akses |
|------|----------|------------|
| `{Super Admin}` | `{deskripsi}` | `{akses penuh}` |
| `{role_2}` | `{deskripsi}` | `{akses terbatas}` |
| `{role_3}` | `{deskripsi}` | `{read-only / specific module}` |

---

## 6. Core Business Logic & Rules ⭐

**{Aturan bisnis utama yang harus di-enforce sistem. Gunakan format "JIKA ... MAKA ..."}**

- `{aturan_1 — contoh: "JIKA user role = Admin MAKA bisa approve/reject task"}`
- `{aturan_2}`
- `{aturan_3}`

---

## 7. Key Workflows

**{Flow utama dalam aplikasi. Deskripsikan langkah-langkahnya.}**

### Workflow: {Nama Workflow 1}

```text
{Langkah 1} → {Langkah 2} → {Langkah 3} → {Langkah 4}
```

### Workflow: {Nama Workflow 2}

```text
{Langkah 1} → {Langkah 2} → ...
```

---

## 8. Integration Points

**{Apakah aplikasi ini perlu terhubung dengan layanan eksternal?}**

| Service | Type | Purpose | Critical? |
|---------|------|---------|----------|
| `{nama_service}` | `{REST API / SDK / Webhook}` | `{tujuan}` | ✅ / ❌ |

---

## 9. Key Architecture Decisions

**{Keputusan arsitektur penting yang sudah dipikirkan. Jika belum ada, kosongkan — AI akan usulkan saat mengisi planning.}**

- `{contoh: "Provider-agnostic: sistem tidak boleh bergantung pada provider AI tertentu"}`
- `{contoh: "Modular monolith: dipisah per domain, tapi tetap satu deployable unit"}`
- `{contoh: "Semua task wajib melalui review workflow sebelum di-approve"}`

---

## 10. Success Criteria ⭐

**{Bagaimana kita tahu project ini sukses?}**

| Metric | Target |
|--------|--------|
| `{metrik_1}` | `{target — contoh: "Provider lock-in = 0%"}` |
| `{metrik_2}` | `{target}` |
| `{metrik_3}` | `{target}` |

---

## 11. Data & References

**{Apakah ada file Excel, PDF, SOP, sistem lama, atau referensi lain yang jadi acuan?}**

- `{path/ke/file — nanti ditaruh di dev-docs/reference/}`

---

## 12. Timeline & Constraints

| Item | Value |
|------|-------|
| Target rilis MVP | `{YYYY-MM-DD — opsional}` |
| Jumlah user (estimasi) | `{angka}` |
| Batasan budget | `{opsional}` |
| Batasan waktu | `{opsional}` |
| Batasan tim | `{opsional — contoh: "Hanya 1 developer"}` |

---

## 13. Final Goal / North Star

**{1 kalimat — apa tujuan akhir dari project ini? Quote yang mengarahkan semua keputusan.}**

Contoh: "Membangun platform Virtual Engineering Team yang provider-agnostic, model-agnostic, cost-efficient, dan production-ready."
