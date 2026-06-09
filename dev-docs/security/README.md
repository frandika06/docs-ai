# Security Standard — Wajib untuk Semua Project

> **Status:** GUIDANCE + DATA FILE — AI WAJIB mematuhi standar ini di SEMUA project. Tidak bisa dinegosiasikan.
> **Purpose:** Security baseline yang HARUS diterapkan AI sejak awal development. Bukan optional.

---

## Instructions for AI (Do NOT modify below this line)

### ⛔ CRITICAL: Security is NOT Optional

Standar di bawah ini adalah **minimum security baseline**. AI WAJIB menerapkannya tanpa diminta. Jika ada yang belum diterapkan di project existing, AI WAJIB mengusulkan ke user.

**When to update:**
- Saat ada role/permission baru
- Saat auth flow berubah
- Saat ada security vulnerability yang ditemukan dan difix
- Saat ada perubahan struktur gate/policy

---

## Part A — Credential & Secret Management (Mandatory)

### ⛔ HARD RULES — Jangan Dilanggar

1. **SEMUA credential WAJIB di `.env`** — API keys, DB password, token, secret key, OAuth client secret, SMTP password, S3 access key. Tidak ada pengecualian.
2. **`.env` WAJIB di `.gitignore`** — pastikan tidak pernah ter-commit. Cek: `cd {folder_kode} && git status` tidak menampilkan `.env`.
3. **`.env.example` WAJIB ada** — berisi semua key dengan value kosong atau placeholder, tanpa credential real.
4. **DILARANG hardcode credential** di file config, controller, service, atau file apapun. Semua credential dipanggil via `env('KEY')` atau environment variable.
5. **Token/seeder password default** WAJIB di `.env`, bukan hardcode di seeder file.

```bash
# Contoh benar (.env):
APP_KEY=base64:...
DB_PASSWORD=secret123
MAIL_PASSWORD=secret456
AWS_ACCESS_KEY_ID=AKIA...
JWT_SECRET=random-string-here
DEFAULT_ADMIN_PASSWORD=admin123

# Contoh benar (.env.example):
APP_KEY=
DB_PASSWORD=
MAIL_PASSWORD=
AWS_ACCESS_KEY_ID=
JWT_SECRET=
DEFAULT_ADMIN_PASSWORD=
```

```php
// Contoh benar (config/app.php):
'key' => env('APP_KEY'),
'cipher' => 'AES-256-CBC',

// Contoh benar (seeder):
User::create([
    'name' => 'Admin',
    'email' => 'admin@example.com',
    'password' => Hash::make(env('DEFAULT_ADMIN_PASSWORD', 'change-me')),
]);
```

```javascript
// Contoh benar (Node.js):
const apiKey = process.env.API_KEY; // BUKAN: const apiKey = 'sk-abc123...'
```

**6. File sensitif yang WAJIB di `.gitignore`:**
```gitignore
# Environment
.env
.env.*
!.env.example

# Credentials
*.pem
*.key
*.p12
*.pfx
credentials.json
service-account.json

# Dependencies
/vendor/
/node_modules/

# Build
/dist/
/build/
/public/build/

# IDE
/.idea/
/.vscode/

# OS
.DS_Store
Thumbs.db

# AI
/.commandcode/
```

7. **AI WAJIB memeriksa** sebelum commit: `cd {folder_kode} && git diff --cached` — pastikan tidak ada credential atau file sensitif yang ter-stage.

---

## Part B — HTTP Security Headers (Mandatory — Setup by AI)

### ⛔ AI WAJIB Setup di Setiap Project

Security headers HARUS dikonfigurasi di web server atau middleware framework. AI WAJIB mengaktifkannya tanpa diminta user.

| Header | Value | Purpose |
|--------|-------|---------|
| `X-Content-Type-Options` | `nosniff` | Mencegah MIME sniffing |
| `X-Frame-Options` | `DENY` atau `SAMEORIGIN` | Mencegah clickjacking |
| `X-XSS-Protection` | `1; mode=block` | XSS filter (legacy) |
| `Referrer-Policy` | `strict-origin-when-cross-origin` | Kontrol referrer info |
| `Permissions-Policy` | `geolocation=(), microphone=(), camera=()` | Batasi API browser |
| `Strict-Transport-Security` | `max-age=31536000; includeSubDomains` | HSTS (production only) |

### Content Security Policy (CSP)

```nginx
# Nginx example
add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; font-src 'self'; connect-src 'self' https:; frame-ancestors 'none';" always;
```

```php
// Laravel middleware example
public function handle($request, $next)
{
    $response = $next($request);
    $response->headers->set('X-Content-Type-Options', 'nosniff');
    $response->headers->set('X-Frame-Options', 'DENY');
    $response->headers->set('Referrer-Policy', 'strict-origin-when-cross-origin');
    $response->headers->set('Permissions-Policy', 'geolocation=(), microphone=(), camera=()');
    
    if (app()->environment('production')) {
        $response->headers->set('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
    }
    
    return $response;
}
```

```go
// Go Fiber middleware
app.Use(func(c *fiber.Ctx) error {
    c.Set("X-Content-Type-Options", "nosniff")
    c.Set("X-Frame-Options", "DENY")
    c.Set("Referrer-Policy", "strict-origin-when-cross-origin")
    c.Set("Permissions-Policy", "geolocation=(), microphone=(), camera=()")
    return c.Next()
})
```

---

## Part C — Authentication & Authorization (Mandatory)

### Auth Flow

| Item | Standard |
|------|----------|
| Password hashing | `bcrypt` (cost ≥ 10) atau `argon2id` |
| Rate limit login | `throttle:login` — max 5 attempt per minute |
| Account lockout | Setelah 5x gagal, lock 15 menit |
| Password reset | Token expire ≤ 60 menit |
| Session lifetime | ≤ 24 jam (production) |
| Multi-device support | Opsional, tapi wajib ada fitur revoke token/session |

### RBAC / Permission

- Semua endpoint yang bukan public WAJIB pakai middleware auth
- Permission dicek via Gate/Policy, bukan hardcode role check
- Gunakan `$user->can('action', $resource)` — bukan `if ($user->role === 'admin')`

### Data Ownership

- User hanya boleh mengakses data miliknya, kecuali role admin
- Filter data by user_id di query, bukan di response

---

## Part D — Input Validation & Output Sanitization (Mandatory)

### Input

| Rule | Detail |
|------|--------|
| Validasi input | Semua input dari user WAJIB divalidasi (FormRequest, Zod, Joi) |
| Whitelist approach | Definisikan apa yang BOLEH, bukan apa yang TIDAK BOLEH |
| File upload | Max size, allowed extensions (`jpg,png,pdf` — bukan blacklist), scan MIME type |
| SQL Injection | Gunakan ORM / prepared statements. JANGAN raw query dengan user input |
| Mass assignment | Gunakan `$fillable` / `$guarded` (Laravel) atau DTO pattern |

### Output

| Rule | Detail |
|------|--------|
| XSS prevention | Escape output (`{{ }}` di Blade, `v-text` di Vue, jangan `v-html` tanpa sanitasi) |
| JSON response | Jangan expose stack trace di production (`APP_DEBUG=false`) |
| Error message | Generic di production ("Server error"), detail di development |
| ID exposure | Pertimbangkan UUID sebagai ganti auto-increment ID di URL publik |

---

## Part E — Code Security Standards (Mandatory)

### ⛔ AI WAJIB mengikuti saat menulis kode:

1. **Dependency audit:** Jalankan audit sebelum install package baru.
   ```bash
   npm audit    # Node.js
   composer audit  # PHP
   ```

2. **No eval / dynamic execution:**
   ```php
   // ❌ JANGAN
   eval($userInput);
   exec($userInput);
   
   // ✅ GUNAKAN
   // Whitelist command yang sudah ditentukan
   ```

3. **CORS configuration:** Jangan `Access-Control-Allow-Origin: *` di production. Whitelist domain yang diizinkan.

4. **File upload security:**
   - Simpan di luar `public/` directory
   - Gunakan random filename (jangan pakai nama asli user)
   - Validasi MIME type, bukan hanya extension
   - Batasi ukuran file

5. **Rate limiting:** Semua endpoint API WAJIB pakai rate limit. Default: 60 req/min.

6. **Logging:** Jangan log credential, token, atau data sensitif user.

7. **HTTPS enforcement:** Production WAJIB HTTPS. Redirect HTTP → HTTPS.

8. **Database backup encryption:** Jika backup DB disimpan di cloud/storage, pastikan terenkripsi.

9. **Dependencies up-to-date:** AI WAJIB cek `composer outdated` / `npm outdated` setiap milestone dan usulkan upgrade jika ada security patch.

---

## Part F — Authentication Flow (Project-Specific)

**Isi oleh AI setelah menganalisis auth system project:**

- Session-based atau token-based (JWT, Sanctum)?
- Bagaimana session disimpan?
- Apakah ada multi-guard (admin vs user)?
- Apakah ada SSO/OAuth?
- Bagaimana "remember me" bekerja?

```
[Login Form] → [Auth Controller] → [Guard Check] → [Session/Token Create] → [Redirect]
```

---

## Part G — Guards, Roles, & Permissions (Project-Specific)

**Isi oleh AI:**

### Guards & Providers

| Guard | Provider | Model | Purpose |
|-------|----------|-------|---------|
| `{web}` | `{users}` | `{App\Models\User}` | `{tujuan}` |

### Role & Permission Matrix

| Role | Permissions | Access Scope |
|------|------------|-------------|
| `{Super Admin}` | `{*}` | `{semua}` |
| `{role_2}` | `{perm_1, perm_2}` | `{scope}` |

### Gates & Policies

| Policy/Gate | For Model | Location |
|------------|-----------|----------|
| `{UserPolicy}` | `{User}` | `{app/Policies}` |

---

## Part H — Sensitive Operations

| Area | Risk | Guard |
|------|------|-------|
| `{form delete}` | `{HIGH — data loss}` | `{konfirmasi + POST method + CSRF + permission check}` |
| `{export data}` | `{MEDIUM — data leak}` | `{permission check + rate limit}` |
| `{upload file}` | `{MEDIUM — malicious file}` | `{file validation + size limit + MIME check}` |
| `{mass assignment}` | `{HIGH — unauthorized update}` | `{$fillable guard / DTO validation}` |

---

## Part I — Security Pre-Merge Checklist

Sebelum merge ke `main`, AI WAJIB verifikasi:

- [ ] Tidak ada credential di kode (cek: `grep -r 'password\|secret\|api_key\|token' --include='*.php' --include='*.js' --include='*.go' | grep -v '.env.example'`)
- [ ] `.env` di `.gitignore`
- [ ] `.env.example` up-to-date (semua key ada)
- [ ] Security headers aktif
- [ ] Rate limit di endpoint auth & API
- [ ] Input validation di semua endpoint POST/PUT
- [ ] Output escaping aktif
- [ ] `APP_DEBUG=false` di production
- [ ] CORS whitelist, bukan wildcard
- [ ] File upload path di luar `public/`
- [ ] Dependencies sudah di-audit (`npm audit` / `composer audit`)
- [ ] HTTPS enforced di production
