# reference/ — User Knowledge Artifacts

> **Status:** DATA DIRECTORY — Folder ini berisi file dari user/stakeholder sebagai acuan development. JANGAN diubah AI.
> **Purpose:** Primary source knowledge — database Excel user, SOP perusahaan, dokumen instrumen, form manual, dan artifact lain dari dunia nyata yang akan ditransformasi menjadi sistem.

---

## Instructions for AI (Do NOT modify below this line)

### ⛔ CRITICAL: Read-Only Primary Sources

**DILARANG KERAS mengubah file di folder ini.** File di sini adalah artifact asli dari user — primary source of truth untuk development. AI hanya boleh **membaca**, bukan mengubah.

Jika ada data/struktur yang perlu di-update, minta user untuk memberikan file baru atau minta izin eksplisit.

### Bedanya dengan folder lain

| Aspek | `temp/` | `reference/` |
|-------|---------|-------------|
| Sumber | AI (hasil analisis sendiri) | User / stakeholder |
| Sifat | Sementara, dibuang setelah task | Permanen, acuan development |
| Contoh isi | Draft rencana, log debug | DB Excel user, SOP, form manual |
| Yang menulis | AI | Human (drop file) |
| AI boleh ubah? | Boleh | **Tidak boleh** |
| Nasib di `main` | Di-exclude | Tetap di `dev` |

---

## What Goes Here

| Kategori | Contoh File | Untuk Apa |
|----------|-----------|----------|
| **Data Source** | `data-pegawai.xlsx`, `daftar-wajib-pajak.csv` | Acuan struktur database & migrasi data |
| **SOP / Aturan Bisnis** | `sop-pengadaan-2025.pdf`, `alur-persetujuan.docx` | Acuan workflow & business logic |
| **Form Manual** | `form-pendaftaran.pdf`, `surat-keputusan.docx` | Acuan desain form input & output |
| **Dokumen Instrumen** | `instrumen-audit-2026.xlsx`, `kuesioner-evaluasi.pdf` | Acuan fitur audit/evaluasi |
| **Laporan Existing** | `laporan-bulanan-template.xlsx` | Acuan format output/export |
| **Regulasi** | `perda-no-5-2024.pdf`, `permen-keu-2025.pdf` | Acuan compliance & aturan bisnis |
| **Aset / Branding** | `logo.png`, `style-guide.pdf` | Acuan UI/UX |

---

## Cara Organisasi

Buat subfolder per kategori agar rapi:

```
reference/
├── README.md                    ← File ini
├── data-sources/                ← Excel, CSV, database dump dari user
├── sop-dan-aturan/              ← SOP, workflow, aturan bisnis
├── form-dan-dokumen/            ← Form manual, surat, template dokumen
├── instrumen/                   ← Kuesioner, instrumen audit/evaluasi
├── regulasi/                    ← Perda, permen, aturan hukum
├── branding/                    ← Logo, style guide, font
└── laporan-template/            ← Template laporan dari user
```

---

## Aturan AI Saat Membaca File Ini

1. **BACA** semua file di folder ini sebelum mulai mengerjakan modul terkait
2. **JANGAN UBAH** file apapun — ini artifact asli user
3. **GUNAKAN** sebagai acuan: struktur database dari Excel, workflow dari SOP, layout form dari form manual
4. **KONFIRMASI** ke user jika ada ambiguitas atau data yang tampak tidak konsisten
5. **DOKUMENTASIKAN** mapping dari reference → implementasi di `dev-docs/modules/{modul}/README.md` — sebutkan file reference mana yang jadi acuan

---

## Mapping Reference → Implementasi

**AI wajib mencatat jejak:** dari file reference mana → jadi fitur/modul apa. Ini penting untuk traceability.

Contoh:
- `data-sources/data-pegawai.xlsx` → `modules/kepegawaian/database.md` (struktur tabel)
- `sop-dan-aturan/sop-pengadaan.pdf` → `modules/pengadaan/services.md` (business logic)
- `form-dan-dokumen/form-pendaftaran.pdf` → `modules/pendaftaran/views.md` (desain form)
