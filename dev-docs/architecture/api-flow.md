# API / Request Flow Architecture

> **Status:** DATA FILE — AI WAJIB mengupdate saat ada perubahan desain sistem.
> **Purpose:** Dokumentasi flow request dari client ke response, mencakup semua layer.

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Dokumentasikan bagaimana request mengalir di sistem. Ini mencakup web request biasa, DataTables/AJAX, form submission, import pipeline, dan debugging flow.

**When to update:**
- Saat ada perubahan middleware pipeline
- Saat ada perubahan request handling pattern
- Saat ada API baru yang signifikan
- Saat ada perubahan import/export pipeline

---

## Web Request Flow (Standard)

**Dokumentasikan flow request standar dari browser ke response:**
- Middleware apa yang dilalui?
- Bagaimana routing bekerja?
- Di mana autentikasi dicek?
- Di mana otorisasi dicek?
- Bagaimana request masuk ke controller?
- Bagaimana controller memanggil service/model?
- Bagaimana response dirender?

```
[Browser] → [Nginx/Apache] → [index.php/entrypoint] → [Middleware Pipeline] → [Router] → [Auth/Gate] → [Controller] → [Service] → [Model/DB] → [View/JSON Response]
```

---

## DataTables / AJAX Flow

**Dokumentasikan flow request DataTables/server-side processing:**
- Endpoint spesifik
- Parameter yang dikirim
- Query building pattern
- Response format

---

## Mutation Flow (Create/Update/Delete)

**Dokumentasikan flow mutasi data:**
- Bagaimana form submission diproses?
- Di mana validasi terjadi?
- Apakah ada DB transaction?
- Bagaimana error handling?
- Bagaimana redirect/flash message?

---

## Import Flow (Special Pipeline)

**Dokumentasikan flow import data (jika ada):**
- Bagaimana file upload ditangani?
- Apakah pakai queue/job?
- Bagaimana chunking/large file handling?
- Bagaimana validasi per row?
- Bagaimana error reporting ke user?

---

## Debug Flow (Local Environment)

**Dokumentasikan tool/cara debugging:**
- Debugbar / Telescope / lainnya?
- Bagaimana log diakses?
- Bagaimana query log?
- Tools tambahan yang terpasang
