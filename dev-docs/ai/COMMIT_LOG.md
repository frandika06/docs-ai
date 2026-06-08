# COMMIT LOG — Indeks

> **Status:** INDICES — AI WAJIB mencatat setiap commit di log harian, bukan di file ini.
> **Purpose:** File ini hanya indeks. Commit detail ada di file per hari di folder `commit-logs/`.

---

## Instructions for AI (Do NOT modify below this line)

### ⛔ CRITICAL: Anti-Monster Rule + Daily Split

**DILARANG** menulis detail commit di file ini. File ini hanya **indeks**.

**Setiap hari ada file sendiri** di `commit-logs/YYYY-MM-DD.md`. AI mencatat commit di file harian yang sesuai.

| File | Isi |
|------|-----|
| `COMMIT_LOG.md` (this file) | Hanya indeks — daftar hari + link ke file harian |
| `commit-logs/YYYY-MM-DD.md` | Detail commit untuk hari itu (1 file per hari) |

### Rollback Reference

**Cara mencari commit untuk rollback:**
1. Lihat tabel indeks di bawah — cari rentang tanggal
2. Buka file harian yang sesuai
3. Copy hash dari entry commit
4. Verifikasi hash: `cd {apps|backend|frontend} && git log --oneline -20`
5. Rollback: `cd {apps|backend|frontend} && git reset --hard <HASH>`

---

## Daily Index

| Date | Commits | File |
|------|---------|------|
| `{YYYY-MM-DD}` | `{jumlah commit}` | [commit-logs/{YYYY-MM-DD}.md](./commit-logs/{YYYY-MM-DD}.md) |
