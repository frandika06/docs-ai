# Module Breakdown — {Nama Produk}

> **Status:** PLANNING — Dibuat sebelum development. Jangan diubah tanpa diskusi.
> **Purpose:** Breakdown modul/fitur, dependency, prioritas build.

---

## 1. Module Map

| # | Module | Deskripsi | Priority | Dependencies |
|---|--------|----------|----------|-------------|
| 1 | `{nama_modul}` | `{fungsi}` | `{P0}` | — |
| 2 | `{nama_modul}` | `{fungsi}` | `{P1}` | `{modul_1}` |

**Priority:** P0 = MVP wajib, P1 = penting, P2 = nice to have

---

## 2. Module Detail

### {Nama Modul 1}

| Item | Detail |
|------|--------|
| Route Prefix | `/{prefix}` |
| Middleware | `{auth, role:xxx}` |
| User Roles | `{role_yang_bisa_akses}` |

**Key Features:**
- `{fitur_1}`
- `{fitur_2}`

**Key Models:**
- `{NamaModel}` — `{deskripsi}`

**Key Pages (UI):**
- `{halaman_index}` — `{fungsi}`
- `{halaman_form}` — `{fungsi}`

**External Dependencies:**
- `{API apa, package apa}`

---

### {Nama Modul 2}

| Item | Detail |
|------|--------|
| Route Prefix | `/{prefix}` |
| Middleware | `{auth, role:xxx}` |

**Key Features:**
- `{fitur}`

---

## 3. Dependency Graph

```text
{deskripsi ketergantungan antar modul}

Modul A → Modul B (A depends on B)
Modul C → Modul A (C depends on A)
```

---

## 4. Build Order

| Phase | Modul | Urutan | Alasan |
|-------|-------|--------|--------|
| 1 | `{auth, core}` | Paling dasar | Semua modul depend ke ini |
| 2 | `{modul_a}` | Setelah core | |
| 3 | `{modul_b}` | Setelah modul_a | Depend ke modul_a |
