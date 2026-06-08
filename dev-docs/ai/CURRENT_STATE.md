# CURRENT_STATE

> **Status:** DATA FILE — AI WAJIB mengupdate setiap akhir task. Ini adalah snapshot kondisi development terkini.
> **Purpose:** Single source of truth untuk tahu "apa yang sedang terjadi sekarang" di project.

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Update setiap selesai task/batch. Ini adalah "dashboard" kondisi project saat ini.

**When to update:** SETIAP akhir task — wajib.

**Format:** Per section sesuai template. Jangan hapus placeholder — isi atau kosongkan jika tidak relevan (tapi jangan hapus strukturnya).

---

## Snapshot

| Item | Value |
|------|-------|
| Repository | `{nama_repository}` |
| Branch aktif | `{dev atau feat/nama}` |
| Last Commit | `{hash}` |
| Last Updated | `{tanggal — format: YYYY-MM-DD}` |
| Updated By | `{nama_model_AI}` |

---

## Recent Development Highlights (from Git History)

| Commit | Date | Summary |
|--------|------|---------|
| `{hash}` | `{tanggal}` | `{ringkasan perubahan}` |

---

## Module Maturity (Practical State)

| Module | State | Notes |
|--------|-------|-------|
| `{nama_modul}` | `{Planned / In Progress / Beta / Production / Deprecated}` | `{catatan}` |

**State definitions:**
- **Planned:** Belum ada kode, baru rencana
- **In Progress:** Kode ada, masih aktif dikembangkan
- **Beta:** Kode ada, fitur lengkap, belum production-ready
- **Production:** Stabil, digunakan di production
- **Deprecated:** Akan dihapus/diganti

---

## Active Backlog (Non-Done Tasks)

| Priority | ID | Status | Task | Notes |
|----------|----|--------|------|-------|
| `{P0/P1/P2/P3}` | `{TASK-001}` | `{Todo / In Progress / Blocked}` | `{deskripsi}` | `{catatan}` |

---

## Test / QA State

| Area | Coverage | Status |
|------|----------|--------|
| `{unit_test}` | `{estimasi %}` | `{Passing / Failing / Not Run}` |
| `{integration_test}` | `{estimasi %}` | `{Passing / Failing / Not Run}` |
| `{lint}` | — | `{Passing / Failing / Not Run}` |
| `{build}` | — | `{Passing / Failing}` |

---

## Important Nuance

**Isi dengan hal-hal yang tidak obvious tapi penting diketahui:**
- Assumption based on repository analysis: `{asumsi}`
- `{catatan_penting_lainnya}`
