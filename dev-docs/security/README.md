# Security & Authorization Guide for AI Agents

> **Status:** GUIDANCE + DATA FILE — AI mengisi data security spesifik project, tapi TIDAK mengubah instruksi di bawah "---" divider.
> **Purpose:** Panduan security agar AI agent tidak tanpa sengaja merusak auth/authorization atau membuka celah keamanan.

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Semua informasi tentang sistem security project. Ini KRUSIAL — AI agent harus paham sistem permission sebelum mengubah kode apapun yang menyentuh auth.

**When to update:**
- Saat ada role/permission baru
- Saat auth flow berubah
- Saat ada security vulnerability yang ditemukan dan difix
- Saat ada perubahan struktur gate/policy

---

## Authentication Flow

**Jelaskan bagaimana user login:**
- Session-based atau token-based (JWT, Sanctum)?
- Bagaimana session disimpan?
- Apakah ada multi-guard (admin vs user)?
- Apakah ada SSO/OAuth?
- Bagaimana "remember me" bekerja?

```
[Login Form] → [Auth Controller] → [Guard Check] → [Session/Token Create] → [Redirect]
```

---

## Guards & Providers

| Guard | Provider | Model | Purpose |
|-------|----------|-------|---------|
| `{web}` | `{users}` | `{App\Models\User}` | `{tujuan}` |
| `{api}` | `{users}` | `{App\Models\User}` | `{tujuan}` |

---

## Role & Permission Matrix

| Role | Permissions | Access Scope |
|------|------------|-------------|
| `{Super Admin}` | `{*}` | `{semua}` |
| `{Admin}` | `{manage_users, view_reports, ...}` | `{module tertentu}` |
| `{User}` | `{view_own, edit_profile, ...}` | `{data sendiri}` |

**Permission system:**
- Apakah pakai package (Spatie, lainnya) atau custom?
- Di mana permission didefinisikan? (config, seeder, database)
- Bagaimana permission dicek? (`$user->can()`, Gate, Middleware?)

---

## Middleware Authorization

| Middleware | Purpose | Route Group |
|-----------|---------|------------|
| `{auth}` | `{pastikan user login}` | `{semua route}` |
| `{role:admin}` | `{pastikan user admin}` | `{/admin/*}` |
| `{can:permission}` | `{cek permission spesifik}` | `{route spesifik}` |

---

## Gates & Policies

| Policy/Gate | For Model | Location |
|------------|-----------|----------|
| `{UserPolicy}` | `{User}` | `{app/Policies}` |
| `{ModulPolicy}` | `{Modul}` | `{app/Policies}` |

---

## Sensitive Operations

**Area yang WAJIB dijaga saat ngoding:**

| Area | Risk | Guard |
|------|------|-------|
| `{form delete}` | `{HIGH — data loss}` | `{SweetAlert konfirmasi + POST method + CSRF}` |
| `{export data}` | `{MEDIUM — data leak}` | `{permission check + rate limit}` |
| `{upload file}` | `{MEDIUM — malicious file}` | `{file validation + size limit}` |
| `{mass assignment}` | `{HIGH — unauthorized update}` | `{$fillable guard / request validation}` |

---

## Secret Management

**Lokasi secret/credential — JANGAN PERNAH DI-COMMIT:**

| File | Contains | Notes |
|------|----------|-------|
| `.env` | DB password, API keys, APP_KEY | Already in .gitignore |
| `.env.example` | Template tanpa nilai real | OK to commit |
| `{storage/oauth-private.key}` | OAuth keys | Already in .gitignore |

---

## Security DOs and DON'Ts

### DO
- [ ] Selalu pakai CSRF protection untuk form POST/PUT/DELETE
- [ ] Selalu validasi input sebelum proses
- [ ] Selalu cek permission sebelum action
- [ ] Gunakan prepared statement/ORM (jangan raw query dengan user input)
- [ ] Sanitize output untuk XSS prevention
- [ ] Konfirmasi ke user sebelum menghapus data

### DON'T
- [ ] JANGAN hardcode credential di kode
- [ ] JANGAN expose error detail ke user di production
- [ ] JANGAN bypass middleware auth/permission
- [ ] JANGAN gunakan `request()->all()` tanpa validasi
- [ ] JANGAN expose ID internal di URL publik tanpa enkripsi
