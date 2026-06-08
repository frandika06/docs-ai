# FINAL_SYSTEM_HANDOVER

> **Status:** DATA FILE — AI WAJIB mengupdate setelah push ke dev. Ini ringkasan kondisi akhir untuk engineer/AI berikutnya.
> **Note:** File ini **BOLEH di-include di `main`** sebagai referensi handover untuk deployment/production.

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Ini adalah dokumen "handover" — ringkasan kondisi akhir aplikasi untuk engineer atau AI agent yang akan melanjutkan pekerjaan. Harus cukup informatif agar orang baru bisa langsung ngerti "apa yang terjadi dan apa yang perlu dilakukan".

**When to update:** Setiap selesai push ke `dev`, khususnya saat:
- Selesai satu milestone/fitur besar
- Akan handover ke engineer lain
- Akan deploy ke production

---

## System Identity

| Item | Value |
|------|-------|
| Repository | `{nama_repository}` |
| Branch | `dev` |
| Last Updated | `{YYYY-MM-DD HH:mm}` |
| Handover Agent | `{model_AI_yang_terakhir_bekerja}` |
| Last Commit | `{hash}` |

---

## Current Architecture Summary

**Jelaskan arsitektur sistem saat ini dalam 1-3 paragraf:**
- Pola arsitektur
- Komponen utama
- Dependency kritis (database, cache, queue, external API)

---

## Active Modules Status

| Module | State | Notes |
|--------|-------|-------|
| `{nama_modul}` | `{state}` | `{catatan — apa yang baru selesai, apa yang kurang}` |

---

## Recent Changes (Since Last Handover)

| Date | Type | Description | Impact |
|------|------|-------------|--------|
| `{YYYY-MM-DD}` | `{feat/fix/refactor}` | `{deskripsi}` | `{dampak}` |

---

## Known Issues at Handover

| Area | Issue | Mitigation |
|------|-------|-----------|
| `{modul/komponen}` | `{deskripsi}` | `{workaround / rencana}` |

---

## What Needs to Happen Next

**Prioritas pekerjaan berikutnya:**

| Priority | Task | Blockers |
|----------|------|----------|
| `{P0}` | `{deskripsi}` | `{blocker}` |

---

## Deployment Notes

**Hal-hal yang perlu diperhatikan saat deploy:**
- `{migrasi DB: ada/tidak}`
- `{config baru: ada/tidak}`
- `{restart service: diperlukan/tidak}`
- `{perintah khusus: ...}`

---

## Verification Commands

```bash
# Commands untuk verifikasi sistem berjalan normal
{ verifikasi_command_1 }
{ verifikasi_command_2 }
```
