# temp/

> **Status:** TEMP DIRECTORY — AI boleh menulis file sementara di sini. TIDAK BOLEH di-commit ke `main`.

---

## Instructions for AI (Do NOT modify below this line)

**Purpose:** Folder ini untuk file sementara yang dibuat AI selama development — draft, catatan, log debugging, hasil analisis interim. 

**Rules:**
- AI BOLEH membuat file di sini tanpa izin user
- Semua file di folder ini WAJIB dihapus saat merge ke `main` (sudah di-handle lewat `.gitignore`)
- Folder ini tetap di-commit ke `dev` agar AI berikutnya bisa melihat catatan sementara
- Jangan menyimpan secret/credential di sini
- Jangan membuat subfolder permanen di sini — ini folder "scratchpad"

**When to use:**
- Draft rencana sebelum diskusi dengan user
- Log debugging sementara
- Hasil analisis yang belum final
- Catatan perbandingan approach sebelum ADR
- Daftar file yang perlu dicek manual

**When to clean up:**
- Saat informasi sudah dipindahkan ke dokumen resmi (`dev-docs/ai`, `dev-docs/architecture`, `dev-docs/decisions`, `dev-docs/modules`)
- Saat task selesai dan catatan sudah tidak relevan
