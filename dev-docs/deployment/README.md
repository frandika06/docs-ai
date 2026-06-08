# Deployment Guide for AI Agents

> **Status:** GUIDANCE + DATA FILE — AI mengisi data deployment spesifik project, tapi TIDAK mengubah instruksi di bawah "---" divider.
> **Purpose:** Panduan deployment agar AI agent paham environment, build steps, dan prosedur release.
> **Related:**
> - SSH access rules → [ssh-access.md](./ssh-access.md) (hanya jika project punya server)
> - Maintenance KAK & laporan templates → [maintenance/](./maintenance/) (hanya jika MAINTENANCE_ACTIVE: true)

---

## Instructions for AI (Do NOT modify below this line)

**What to fill:** Semua informasi tentang bagaimana aplikasi ini di-deploy. AI harus tahu ini sebelum menyarankan atau melakukan deployment.

**When to update:**
- Saat environment baru ditambahkan
- Saat build/deploy command berubah
- Saat infrastruktur bermigrasi
- Saat CI/CD pipeline berubah

---

## Environment Matrix

| Environment | Server | Branch | URL | Purpose |
|------------|--------|--------|-----|---------|
| `{local}` | `{localhost}` | `{dev/feat/*}` | `{http://localhost:8000}` | Development |
| `{staging}` | `{server_staging}` | `{dev}` | `{https://staging.example.com}` | Testing |
| `{production}` | `{server_prod}` | `{main}` | `{https://example.com}` | Live |

---

## Infrastructure

| Component | Technology | Notes |
|-----------|-----------|-------|
| Web Server | `{Nginx / Apache / Caddy}` | `{catatan}` |
| PHP Runtime | `{PHP-FPM / Octane}` | `{versi}` |
| Database | `{MySQL / PostgreSQL / SQLite}` | `{versi + host}` |
| Cache | `{Redis / Memcached}` | `{host + port}` |
| Queue Worker | `{Horizon / Supervisor / Systemd}` | `{catatan}` |
| Storage | `{Local / S3 / DO Spaces}` | `{catatan}` |
| CDN | `{Cloudflare / lainnya}` | `{catatan}` |
| SSL | `{Let's Encrypt / Cloudflare / manual}` | `{catatan}` |

---

## Build Steps

> **Gunakan command sesuai stack project.** Contoh di bawah untuk Laravel — ganti dengan command yang sesuai untuk stack project ini.

### Local Dev
```bash
{ composer install | npm install | go mod download }
{ npm run dev | go run . }
{ php artisan migrate | npm run migrate | ... }
{ php artisan db:seed | ... }
```

### Production Build
```bash
{ composer install --no-dev --optimize-autoloader | npm ci | ... }
{ npm run build | go build | ... }
{ php artisan migrate --force | ... }
{ php artisan config:cache | ... }
{ php artisan queue:restart | ... }
```

---

## CI/CD Pipeline

| Stage | What Happens | Tool |
|-------|-------------|------|
| `{lint}` | `{phpstan / eslint / pint}` | `{GitHub Actions / GitLab CI}` |
| `{test}` | `{PHPUnit / Pest run}` | `{GitHub Actions / GitLab CI}` |
| `{build}` | `{npm run build}` | `{GitHub Actions / GitLab CI}` |
| `{deploy}` | `{deploy script}` | `{Deployer / Forge / Ploi / manual}` |

**CI file location:** `{.github/workflows/deploy.yml}` atau `{.gitlab-ci.yml}`

---

## Pre-Deploy Checklist

Sebelum deploy ke production, AI WAJIB verifikasi:
- [ ] All tests pass di branch `dev`
- [ ] Lint pass
- [ ] Build sukses
- [ ] Tidak ada migration breaking change
- [ ] `.env` production sudah berisi semua key baru (dicek manual oleh human)
- [ ] Rollback plan siap jika deployment gagal

---

## Post-Deploy Verification

Setelah deploy:
```bash
# Smoke test commands
{ curl https://example.com/health }
{ php artisan about }
{ php artisan queue:monitor }
```

---

## Rollback Procedure

Jika deployment gagal:

```bash
# 1. Rollback kode ke commit sebelumnya
git checkout main
git revert <MERGE_COMMIT_HASH>
git push

# 2. Rollback migration (jika ada)
php artisan migrate:rollback --step={N}

# 3. Clear cache
php artisan config:clear
php artisan cache:clear
```
