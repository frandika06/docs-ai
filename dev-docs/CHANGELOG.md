# CHANGELOG

> **Status:** DATA FILE — AI WAJIB mencatat perubahan signifikan per milestone/sprint.
> **Purpose:** Log historis. Beda dengan CURRENT_STATE yang snapshot, ini catatan kronologis.

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Catatan kronologis perubahan signifikan. Satu entry per milestone/sprint/rilis besar.

### ⛔ CRITICAL: Anti-Monster Rule

JANGAN biarkan file ini tumbuh tanpa batas. Setelah satu tahun penuh, **arsipkan entry lama ke file terpisah**:

| File | Isi |
|------|-----|
| `CHANGELOG.md` | Hanya tahun berjalan (dan link ke arsip) |
| `CHANGELOG-{YYYY}.md` | Arsip per tahun |

Prosedur arsip:
1. Saat mulai tahun baru, rename `CHANGELOG.md` → `CHANGELOG-{tahun_sebelumnya}.md`
2. Buat `CHANGELOG.md` baru untuk tahun berjalan
3. Tambahkan link arsip di bagian bawah file baru

**When to update:**
- Setiap selesai milestone/sprint
- Setiap kali merge `feat/*` ke `dev` yang signifikan
- Setiap kali ada rilis/deploy ke production

**Versioning:** Ikuti SemVer jika project sudah pakai. Jika belum, gunakan `[YYYY-MM-DD]` sebagai identifier.

**Format per entry:**
- Added: fitur baru
- Changed: perubahan fitur yang sudah ada
- Fixed: bug fix
- Deprecated: fitur yang akan dihapus
- Removed: fitur yang dihapus
- Security: perbaikan keamanan

---

## [Unreleased] — Current Sprint/Milestone

### Added
- `{fitur_baru}`

### Changed
- `{perubahan}`

### Fixed
- `{bug_yang_difixed}`

---

## [{versi}] — {YYYY-MM-DD}

### Added
- `{fitur_baru}`

### Changed
- `{perubahan}`

### Fixed
- `{bug_yang_difixed}`

### Deprecated
- `{fitur_yang_akan_dihapus}`

### Removed
- `{fitur_yang_dihapus}`

### Security
- `{perbaikan_keamanan}`

---

## Template Entry (Copy for New Release)

```markdown
## [{versi}] — {YYYY-MM-DD}

### Added
- 

### Changed
- 

### Fixed
- 

### Removed
- 

### Security
- 
```

---

## Archived Changelogs

- `CHANGELOG-{2026}.md` ← Rename & arsip saat ganti tahun
