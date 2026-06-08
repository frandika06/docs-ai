# CODING_RULES

> **Status:** GUIDANCE + DATA FILE — AI mengisi aturan coding spesifik project, tapi TIDAK mengubah instruksi di bawah "---" divider.
> **Purpose:** Aturan coding yang HARUS diikuti oleh semua AI agent di repository ini.

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Setelah menganalisis codebase, ekstrak semua konvensi coding yang terlihat. Ini bukan "best practice" generik — ini adalah aturan yang SUDAH diterapkan di codebase ini. AI harus mengikuti pola yang ada, bukan membuat pola baru.

**When to update:**
- Pertama kali analisis codebase
- Saat ada perubahan konvensi (misal: migrasi ke pattern baru)
- Saat ada kesepakatan tim baru tentang coding style

**Format:** Naratif singkat per section. Berikan contoh kode jika membantu.

---

## 1) Module and Route Conventions

**Isi dengan aturan pembuatan modul dan routing:**
- Bagaimana modul diorganisir?
- Bagaimana route didefinisikan?
- Apakah ada namespace pattern?
- Apakah ada route prefix pattern?
- Apakah ada middleware assignment pattern?

---

## 2) Authorization Conventions

**Isi dengan aturan otorisasi:**
- Bagaimana permission/RBAC diimplementasikan?
- Di mana gate/policy didefinisikan?
- Bagaimana middleware auth dipasang?
- Apakah ada role hierarchy?

---

## 3) Data and Transaction Conventions

**Isi dengan aturan pengelolaan data:**
- Apakah ada DB transaction pattern?
- Bagaimana form request / validation?
- Apakah ada data transform pattern (API resource / DTO)?

---

## 4) UI Conventions

**Isi dengan aturan frontend:**
- Bagaimana komponen diorganisir?
- Bagaimana state management?
- Apakah ada component naming convention?
- Bagaimana CSS/styling diatur?

---

## 5) Import Conventions

**Isi dengan aturan import/export data:**
- Bagaimana import file diproses?
- Apakah ada chunking/queueing?
- Bagaimana validasi data import?

---

## 6) Documentation Conventions

**Isi dengan aturan dokumentasi:**
- Di mana dokumentasi kode disimpan?
- Apakah ada PHPDoc/JSDoc requirement?
- Apakah ada changelog convention?

---

## 7) Testing Conventions

**Isi dengan aturan testing:**
- Framework testing yang digunakan
- Di mana file test disimpan?
- Apakah ada naming convention untuk test?
- Apakah ada coverage expectation?
