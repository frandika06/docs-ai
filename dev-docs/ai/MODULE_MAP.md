# MODULE_MAP

> **Status:** DATA FILE — AI WAJIB mengupdate saat ada modul baru atau perubahan struktur modul.
> **Purpose:** Mapping visual antara modul bisnis dan komponen kode (routes, controllers, models, services, views).

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Peta hubungan antara modul bisnis (yang didokumentasikan di `dev-docs/modules/`) dan file kode aktual. Ini adalah "daftar isi teknis" yang memudahkan navigasi.

**When to update:**
- Saat modul baru dibuat
- Saat struktur file modul berubah
- Saat ada shared infrastructure baru

**Format:** Tabel. Satu baris per modul. Kolom disesuaikan dengan framework (untuk Laravel: Route/Controller/Model/Service/View, untuk Next.js: Route/Page/API/Component, dsb).

---

## Module to Code Map

| Module | Route File | Controllers | Models | Services | Views |
|--------|-----------|-------------|--------|----------|-------|
| `{nama_modul}` | `{path}` | `{path}` | `{path}` | `{path}` | `{path}` |

---

## Shared Infrastructure Map

| Area | Path | Notes |
|------|------|-------|
| `{Middleware}` | `{path}` | `{catatan}` |
| `{Auth/Guard}` | `{path}` | `{catatan}` |
| `{Helpers}` | `{path}` | `{catatan}` |
| `{Base Classes}` | `{path}` | `{catatan}` |
| `{Config}` | `{path}` | `{catatan}` |
