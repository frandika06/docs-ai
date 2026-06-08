# TECHNICAL_DEBT

> **Status:** DATA FILE — AI WAJIB mengupdate saat ada tech debt baru atau terselesaikan.
> **Purpose:** Catatan utang teknis yang diketahui. Untuk sadar risiko, bukan untuk langsung diperbaiki (kecuali diminta).

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Inventaris utang teknis. Jangan langsung memperbaiki tech debt tanpa permintaan user. Cukup catat agar agent berikutnya sadar.

**When to update:**
- Saat menemukan area yang perlu refactor
- Saat menemukan code smell atau anti-pattern
- Saat ada workaround yang disengaja karena keterbatasan waktu
- Saat tech debt sudah dilunasi

**Priority definitions:**
- **P0:** Critical — bisa menyebabkan outage atau data loss
- **P1:** High — menghambat development atau performa
- **P2:** Medium — code smell, test gap
- **P3:** Low — cosmetic, nice to have

---

## Priority Debt List

| Priority | Debt | Evidence | Suggested Direction |
|----------|------|----------|-------------------|
| `{P0}` | `{deskripsi utang}` | `{bukti — contoh: "No test coverage di modul pembayaran"}` | `{saran perbaikan}` |

---

## Risky Areas to Modify

**Area yang berisiko tinggi jika dimodifikasi:**

| Area | Risk | Reason |
|------|------|--------|
| `{path/modul}` | `{HIGH/MEDIUM}` | `{alasan — contoh: "Tidak ada test, logic kompleks, dampak ke semua modul"}` |

---

## Debt Acceptance Notes

**Utang teknis yang disengaja dan diterima:**

- Assumption based on repository analysis: `{asumsi — contoh: "tim menerima tradeoff kecepatan delivery dibanding test depth pada fase sekarang."}`
- `{catatan_penerimaan_lain}`
