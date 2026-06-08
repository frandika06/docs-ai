# PROJECT_CONTEXT

> **Status:** GUIDANCE + DATA FILE — AI mengisi data project, tapi TIDAK mengubah instruksi di bawah "---" divider.
> **Purpose:** Overview sistem, stack teknologi, dan struktur project.

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Setelah menganalisis codebase, isi semua section di bawah dengan data aktual. Gunakan format tabel untuk data terstruktur.

**When to update:**
- Pertama kali analisis project
- Saat ada penambahan/penggantian teknologi
- Saat ada restrukturisasi folder besar
- Saat ada perubahan database topology

**Uncertainty rule:** Area yang belum tervalidasi lewat test/integration runtime harus ditulis sebagai: **Assumption based on repository analysis**.

---

## System Overview

**Isi dengan 1-3 paragraf yang menjelaskan:**
- Apa aplikasi ini
- Siapa penggunanya
- Tujuan bisnis/teknis utama
- Konteks organisasi (jika relevan)

---

## ⛔ Project Type Declaration

| Item | Value |
|------|-------|
| Project Type | `{Monolith / Fullstack}` |
| Git Location | `{apps/ — single repo} / {backend/ dan frontend/ — dual repo}` |

**AI WAJIB mengisi ini saat pertama analisis.** Semua perintah git bergantung pada deklarasi ini.

---

## Runtime Stack

| Layer | Technology |
|-------|-----------|
| Backend | `{framework_bahasa}` |
| Frontend | `{framework_ui}` |
| Database Primary | `{db_utama}` |
| Database Secondary | `{db_sekunder — hapus baris jika tidak ada}` |
| Cache | `{redis_memcached_dll}` |
| Queue | `{redis_beanstalk_sqs_dll}` |
| Search | `{elasticsearch_meilisearch_dll}` |
| Storage | `{s3_local_dll}` |
| Web Server | `{nginx_apache_octane_dll}` |

---

## Database Topology

| Connection | Domain / Schema | Notes |
|-----------|----------------|-------|
| `{nama_koneksi}` | `{domain_data}` | `{catatan}` |

---

## Source Structure (Important)

| Path | Function |
|------|----------|
| `{path/ke/direktori}` | `{fungsi direktori tersebut}` |

---

## Current Architecture Direction

**Isi dengan arah arsitektur saat ini:**
- Apakah monolith, modular monolith, microservices?
- Apakah sedang dalam transisi?
- Pola komunikasi antar komponen?

---

## Uncertainty Markers

**Isi dengan asumsi yang belum terverifikasi:**

- Assumption based on repository analysis: `{asumsi_1}`
- Assumption based on repository analysis: `{asumsi_2}`
