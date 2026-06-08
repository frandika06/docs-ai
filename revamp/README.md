# Revamp Plan — Migrasi dari Old System ke New System

> **Status:** GUIDANCE — Folder ini HANYA dibuat jika project adalah revamp/migrasi dari sistem lama ke baru.
> **Purpose:** Dokumentasi analisis project lama dan rencana transisi ke arsitektur baru.

---

## Instructions for AI (Do NOT modify below this line)

### ⛔ Kapan Folder Ini Dibuat

Folder `revamp/` HANYA untuk skenario:
- Migrasi dari monolith → fullstack
- Rewrite dari framework lama → framework baru
- Re-architect dari legacy → modern stack
- Konsolidasi beberapa sistem → satu platform

**Jika project baru dari nol**, folder ini TIDAK perlu. Gunakan `planning/` saja.

### Posisi dalam Project Lifecycle

```
[Old System]  ──revamp/──▶  [planning/]  ──▶  [dev-docs/]  ──▶  [New System]
   (existing)    analisis     (cetak biru)       (living)       (kode baru)
```

### Struktur Folder

| # | File | Purpose | Wajib? |
|---|------|---------|--------|
| 1 | `old-system.md` | Audit sistem lama — fitur, DB, arsitektur, pain points | ✅ Wajib |
| 2 | `gap-analysis.md` | Gap: apa yang berubah, apa yang di-improve dari old ke new | ✅ Wajib |
| 3 | `migration-strategy.md` | Strategi: paralel, big-bang, phased, rollback plan | ✅ Wajib |
| 4 | `data-migration.md` | Rencana migrasi data: mapping schema, script, verifikasi | ✅ Wajib (jika ada DB) |

### Aturan

- AI WAJIB membaca `old-system.md` sebelum menyentuh kode baru — pahami apa yang sudah ada
- AI WAJIB membaca `migration-strategy.md` sebelum deploy — jangan sampai old system broken
- Folder `apps/` (old system monolith) bersifat **READ-ONLY** — AI hanya membaca, tidak mengubah
- Semua kode baru ditulis di `backend/` + `frontend/`
- Old system hanya disentuh saat eksekusi data migration (itupun dengan izin eksplisit)
