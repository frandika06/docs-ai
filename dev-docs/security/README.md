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
6. **Secret scanning WAJIB aktif** — gunakan tool seperti `trufflehog`, `git-secrets`, atau `gitleaks` untuk mencegah credential leak di git history.
7. **`.env` file permissions** — set ke `600` (read/write owner only) di production server.
8. **Environment separation** — gunakan `.env.development`, `.env.staging`, `.env.production` yang berbeda. Jangan pakai credential production di development.
9. **Secret rotation policy** — semua credential sensitif (API keys, JWT secret) WAJIB di-rotate setiap 90 hari untuk production.
10. **Encryption at rest** — data sensitif di database (PII, financial data, health data) WAJIB di-encrypt menggunakan AES-256 atau setara.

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
| `Referrer-Policy` | `strict-origin-when-cross-origin` | Kontrol referrer info |
| `Permissions-Policy` | `geolocation=(), microphone=(), camera=()` | Batasi API browser |
| `Strict-Transport-Security` | `max-age=31536000; includeSubDomains` | HSTS (production only) |
| `Cross-Origin-Opener-Policy` | `same-origin` | Mencegah cross-origin window attacks |
| `Cross-Origin-Embedder-Policy` | `require-corp` | Mencegah cross-origin resource loading |
| `Cross-Origin-Resource-Policy` | `same-origin` | Mencegah cross-origin resource theft |

**Note:** `X-XSS-Protection` sudah deprecated di browser modern (Chrome menghapusnya 2019). Jangan gunakan.

### Content Security Policy (CSP)

**Production (Strict):**
```nginx
# Nginx example — Production
add_header Content-Security-Policy "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self' data: https:; font-src 'self'; connect-src 'self' https:; frame-ancestors 'none'; base-uri 'self'; form-action 'self';" always;
```

**Development/Testing (Report-Only):**
```nginx
# Testing CSP sebelum enforce
add_header Content-Security-Policy-Report-Only "default-src 'self'; report-uri /csp-violation-report;" always;
```

**Jika butuh inline scripts (misal: analytics):**
```nginx
# Gunakan nonce atau hash, JANGAN unsafe-inline
add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'nonce-{random}';" always;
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
| Password complexity | Min 8 char, 1 uppercase, 1 number, 1 special char |
| Rate limit login | `throttle:login` — max 5 attempt per minute |
| Account lockout | Setelah 5x gagal, lock 15 menit |
| Password reset | Token expire ≤ 60 menit, single-use only |
| Session lifetime | ≤ 24 jam (production), ≤ 1 jam (admin) |
| Multi-device support | Opsional, tapi wajib ada fitur revoke token/session |
| MFA/2FA | **WAJIB untuk admin/superadmin**, optional untuk user biasa |

### Session & Token Management

- **Session invalidation** — invalidate semua session saat password change, logout, atau security event
- **Token refresh** — gunakan short-lived access token (15 menit) + long-lived refresh token (7 hari)
- **JWT revocation** — gunakan blacklist/whitelist untuk revokasi JWT sebelum expired
- **API key management** — support multiple API keys per user, revocation, dan usage tracking

### OAuth & Social Login Security

- **State parameter** — WAJIB gunakan state parameter untuk mencegah CSRF
- **Email verification** — verifikasi email sebelum grant access
- **Account linking** — hati-hati saat link social account ke existing account, verifikasi ownership
- **Scope limitation** — request hanya scope yang diperlukan (principle of least privilege)
- **Token storage** — simpan OAuth tokens encrypted di database

### RBAC / Permission

- Semua endpoint yang bukan public WAJIB pakai middleware auth
- Permission dicek via Gate/Policy, bukan hardcode role check
- Gunakan `$user->can('action', $resource)` — bukan `if ($user->role === 'admin')`
- **Permission caching** — cache permission untuk performance, tapi invalidate saat role change

### Data Ownership

- User hanya boleh mengakses data miliknya, kecuali role admin
- Filter data by user_id di query, bukan di response
- **Insecure Direct Object Reference (IDOR)** — validasi ownership sebelum return data, jangan trust ID dari URL saja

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
| **Path Traversal** | Sanitize `../` dan `..\\` di semua file path input. Gunakan `realpath()` atau `basename()` |
| **SSRF (Server-Side Request Forgery)** | Validasi dan whitelist URL/IP yang boleh diakses backend. Jangan fetch URL dari user input tanpa validasi |
| **Deserialization Attacks** | JANGAN deserialize untrusted data (PHP `unserialize()`, Java `ObjectInputStream`, Node `JSON.parse` dengan custom reviver). Gunakan JSON yang aman |
| **XXE (XML External Entity)** | Disable external entities di XML parser. Gunakan `LIBXML_NOENT` = false |
| **Command Injection** | JANGAN gunakan `exec()`, `system()`, `shell_exec()` dengan user input. Jika perlu, gunakan array argument, bukan string |
| **Race Conditions** | Gunakan database locks (FOR UPDATE) atau atomic operations untuk payment/inventory. Jangan check-then-act tanpa lock |

### Output

| Rule | Detail |
|------|--------|
| XSS prevention | Escape output (`{{ }}` di Blade, `v-text` di Vue, jangan `v-html` tanpa sanitasi) |
| JSON response | Jangan expose stack trace di production (`APP_DEBUG=false`) |
| Error message | Generic di production ("Server error"), detail di development |
| ID exposure | Pertimbangkan UUID sebagai ganti auto-increment ID di URL publik |
| **Data masking** | Mask sensitive data di logs dan UI (email: `j***@example.com`, phone: `08***1234`) |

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

6. **Logging:** 
   - Jangan log credential, token, atau data sensitif user
   - **Specific sensitive data yang TIDAK BOLEH di-log:**
     - Passwords, API keys, tokens
     - Credit card numbers, SSN, NIK
     - Full email addresses (mask: `j***@example.com`)
     - Phone numbers (mask: `08***1234`)
   - Log security events: login success/failure, permission denied, data access

7. **HTTPS enforcement:** Production WAJIB HTTPS. Redirect HTTP → HTTPS.

8. **Database backup encryption:** Jika backup DB disimpan di cloud/storage, pastikan terenkripsi.

9. **Dependencies up-to-date:** AI WAJIB cek `composer outdated` / `npm outdated` setiap milestone dan usulkan upgrade jika ada security patch.

10. **SAST (Static Application Security Testing):**
    ```bash
    # PHP
    ./vendor/bin/phpstan analyse --level=max src/
    ./vendor/bin/psalm --show-info=true
    
    # Node.js
    npx eslint-plugin-security
    npx njsscan .
    
    # Go
    gosec ./...
    staticcheck ./...
    ```

11. **DAST (Dynamic Application Security Testing):**
    - Gunakan OWASP ZAP atau Burp Suite untuk penetration testing
    - Run DAST minimal 1x per bulan untuk production
    - Integrate ke CI/CD pipeline

12. **Secure random number generation:**
    ```php
    // ❌ JANGAN (predictable)
    $token = rand();
    $id = mt_rand();
    
    // ✅ GUNAKAN (cryptographically secure)
    $token = bin2hex(random_bytes(32));
    $id = random_int(1, PHP_INT_MAX);
    ```
    ```javascript
    // ❌ JANGAN
    const token = Math.random().toString(36);
    
    // ✅ GUNAKAN
    const token = crypto.randomBytes(32).toString('hex');
    ```

13. **Timing attacks prevention:**
    ```php
    // ❌ JANGAN (timing leak)
    if ($userInput === $secretToken) { // short-circuit evaluation
        // ...
    }
    
    // ✅ GUNAKAN (constant-time comparison)
    if (hash_equals($secretToken, $userInput)) {
        // ...
    }
    ```

14. **Integer overflow/underflow:**
    - Validasi range untuk semua integer input
    - Gunakan `PHP_INT_MAX` checks
    - Hati-hati dengan operasi matematika di payment/inventory

15. **Third-party dependency verification:**
    - Verifikasi checksum/signature package sebelum install
    - Gunakan lock files (`composer.lock`, `package-lock.json`)
    - Review changelog sebelum upgrade major version
    - Hindari package dengan < 1000 downloads atau tidak maintained > 2 tahun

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

## Part H — Sensitive Operations (Mandatory)

### ⛔ Audit Trail & Logging

**WAJIB log semua sensitive operations dengan detail:**

| Operation | Log Details | Retention |
|-----------|-------------|-----------|
| Login/logout | User ID, IP, timestamp, success/failure, user agent | 1 year |
| Password change | User ID, timestamp, IP | 1 year |
| Data export | User ID, data type, record count, timestamp, IP | 2 years |
| Data deletion | User ID, data type, record ID, timestamp, reason | Permanent |
| Permission changes | Admin ID, target user, old/new permissions, timestamp | Permanent |
| Admin actions | Admin ID, action type, affected resources, timestamp | Permanent |
| Failed auth attempts | IP, username/email, timestamp, failure reason | 90 days |

**Log format:**
```
[2026-06-09 14:30:45] SECURITY.INFO: User login successful {"user_id":123,"ip":"192.168.1.1","user_agent":"Mozilla/5.0..."}
[2026-06-09 14:31:20] SECURITY.WARNING: Failed login attempt {"email":"admin@example.com","ip":"10.0.0.5","reason":"invalid_password"}
[2026-06-09 14:32:10] SECURITY.CRITICAL: Data export initiated {"user_id":123,"data_type":"users","record_count":5000}
```

### Two-Step Verification for Critical Operations

**WAJIB implement untuk:**
- Bulk data deletion (> 10 records)
- Export sensitive data (PII, financial)
- Permission/role changes
- System configuration changes
- Production deployment
- Database schema changes

**Implementation:**
```php
// Step 1: Request verification
POST /api/admin/users/bulk-delete
{
    "user_ids": [1, 2, 3, ...],
    "verification_token": "temp-token-123"
}

// Response:
{
    "requires_verification": true,
    "verification_url": "/api/admin/verify",
    "expires_in": 300 // 5 minutes
}

// Step 2: Verify (email/SMS/2FA)
POST /api/admin/verify
{
    "verification_token": "temp-token-123",
    "code": "123456" // from email/SMS/authenticator
}

// Response:
{
    "verified": true,
    "action_token": "verified-token-456" // valid for 10 minutes
}

// Step 3: Execute with action_token
POST /api/admin/users/bulk-delete
{
    "user_ids": [1, 2, 3, ...],
    "action_token": "verified-token-456"
}
```

### Data Masking in UI & Logs

**Masking rules:**
```javascript
// Email: show first char + domain
"john.doe@example.com" → "j*******@example.com"

// Phone: show last 4 digits
"+6281234567890" → "+6281***7890"

// Credit card: show last 4
"4111111111111111" → "****-****-****-1111"

// NIK/KTP: show last 4
"1234567890123456" → "************3456"

// Address: show city only
"Jl. Sudirman No. 123, Jakarta Pusat" → "Jakarta Pusat"
```

**Implementation:**
```php
// Backend masking helper
class DataMasker {
    public static function email(string $email): string {
        $parts = explode('@', $email);
        return substr($parts[0], 0, 1) . '*******@' . $parts[1];
    }
    
    public static function phone(string $phone): string {
        return substr($phone, 0, 5) . '***' . substr($phone, -4);
    }
    
    public static function nik(string $nik): string {
        return str_repeat('*', 12) . substr($nik, -4);
    }
}
```

### Sensitive Operations Table

| Area | Risk | Guard |
|------|------|-------|
| `{form delete}` | `{HIGH — data loss}` | `{konfirmasi + POST method + CSRF + permission check + audit log}` |
| `{export data}` | `{MEDIUM — data leak}` | `{permission check + rate limit + two-step verification + audit log}` |
| `{upload file}` | `{MEDIUM — malicious file}` | `{file validation + size limit + MIME check + virus scan}` |
| `{mass assignment}` | `{HIGH — unauthorized update}` | `{$fillable guard / DTO validation}` |
| `{bulk operations}` | `{CRITICAL — mass data change}` | `{two-step verification + audit log + rollback capability}` |
| `{admin actions}` | `{CRITICAL — privilege abuse}` | `{super admin only + audit log + notification to other admins}` |

---

## Part I — Security Pre-Merge Checklist (Mandatory)

### ⛔ WAJIB sebelum merge ke main:

**Credential & Environment:**
- [ ] Secret scanning: `trufflehog filesystem --since-commit HEAD~10` atau `gitleaks detect --source .`
- [ ] Tidak ada hardcoded credentials di code
- [ ] `.env` files di `.gitignore`
- [ ] `.env.example` up-to-date dengan semua required variables
- [ ] Environment variables tidak mengandung production secrets

**HTTP Security:**
- [ ] Security headers aktif (CSP, HSTS, X-Frame-Options, dll)
- [ ] CORS configuration whitelist-based (bukan wildcard `*`)
- [ ] Rate limiting enabled untuk semua API endpoints
- [ ] HTTPS enforced (HTTP → HTTPS redirect)

**Input Validation:**
- [ ] Semua user input divalidasi dan disanitasi
- [ ] SQL injection prevention (prepared statements/parameterized queries)
- [ ] File upload validation (type, size, content)
- [ ] Path traversal prevention
- [ ] XSS prevention (output encoding)

**Authentication & Authorization:**
- [ ] Password hashing (bcrypt/argon2, cost ≥ 10)
- [ ] Session management secure (HttpOnly, Secure, SameSite)
- [ ] CSRF protection untuk state-changing operations
- [ ] Authorization checks di semua protected routes

**Code Quality:**
- [ ] SAST tools dijalankan (PHPStan level 6+, ESLint security plugin, gosec)
- [ ] Tidak ada `eval()`, `exec()`, atau dangerous functions dengan user input
- [ ] Error messages tidak expose sensitive information
- [ ] Debug mode disabled di production (`APP_DEBUG=false`)

**Dependencies:**
- [ ] `composer audit` / `npm audit` bersih dari critical vulnerabilities
- [ ] Lock files updated (`composer.lock`, `package-lock.json`)
- [ ] Tidak ada package dengan known CVEs

**Backup & Recovery:**
- [ ] Backup verification: test restore dari backup terbaru
- [ ] Backup encrypted (AES-256)
- [ ] Backup stored offsite/secure location

**Testing:**
- [ ] Security tests pass (unit tests untuk validation, auth, authorization)
- [ ] Penetration test untuk critical features (jika applicable)
- [ ] DAST scan (OWASP ZAP) untuk web applications

**Database:**
- [ ] Migrations reviewed dan reversible
- [ ] Sensitive data columns encrypted
- [ ] Database user privileges minimal (principle of least privilege)

---

## Part J — Incident Response (Mandatory)

### ⛔ Incident Response Plan

**WAJIB dokumentasikan dan test:**

1. **Detection & Identification:**
   - Security monitoring alerts (failed logins, unusual patterns)
   - User reports (phishing, account compromise)
   - Automated scanning (IDS/IPS, WAF logs)

2. **Containment:**
   - Isolate affected systems (disable accounts, block IPs)
   - Preserve evidence (logs, memory dumps, screenshots)
   - Notify security team within 15 menit

3. **Eradication:**
   - Remove malware/backdoors
   - Patch vulnerabilities
   - Reset compromised credentials

4. **Recovery:**
   - Restore from clean backups
   - Verify system integrity
   - Monitor for recurrence (72 jam post-incident)

5. **Post-Incident:**
   - Root cause analysis (within 48 jam)
   - Update security controls
   - Document lessons learned
   - Notify affected users (jika PII compromised, < 72 jam sesuai GDPR)

**Incident Severity Levels:**
```
CRITICAL: Data breach, ransomware, production compromise → Response time: 15 menit
HIGH: Unauthorized access, privilege escalation → Response time: 1 jam
MEDIUM: Suspicious activity, policy violation → Response time: 4 jam
LOW: Minor security event, informational → Response time: 24 jam
```

---

## Part K — Data Protection & Privacy (Mandatory)

### ⛔ GDPR & PII Compliance

**Personally Identifiable Information (PII) yang WAJIB dilindungi:**
- Nama lengkap + alamat/phone/email
- NIK/KTP, passport number
- Financial data (credit card, bank account)
- Health records
- Biometric data
- Location data (GPS coordinates)

**Requirements:**
1. **Data Minimization:** Collect hanya data yang necessary
2. **Purpose Limitation:** Use data hanya untuk tujuan yang stated
3. **Storage Limitation:** Delete data setelah retention period
4. **Integrity & Confidentiality:** Encrypt PII at rest dan in transit
5. **Right to Access:** User bisa request export data mereka
6. **Right to Erasure:** User bisa request deletion (kecuali legal requirement)
7. **Data Portability:** Export dalam format machine-readable (JSON/CSV)

**Implementation:**
```php
// Data retention policy
class RetentionPolicy {
    public const USER_DATA = '5 years after last activity';
    public const TRANSACTION_DATA = '7 years (financial regulation)';
    public const LOGS = '1 year';
    public const BACKUPS = '30 days rolling';
}

// GDPR export endpoint
GET /api/user/data-export
// Returns: JSON dengan semua user data (profile, transactions, logs)

// GDPR deletion endpoint
DELETE /api/user/account
// Actions:
// 1. Anonymize PII (name → "Deleted User", email → "deleted-{id}@example.com")
// 2. Delete user-generated content (kecuali required by law)
// 3. Log deletion event
// 4. Return confirmation dengan deletion date
```

**Data Breach Notification:**
- Notify supervisory authority: < 72 jam setelah discovery
- Notify affected users: < 72 jam jika high risk
- Document: nature of breach, data categories, likely consequences, mitigation measures

---

## Part L — Backup & Disaster Recovery Security (Mandatory)

### ⛔ Backup Security

**Requirements:**
1. **Encryption:** Semua backup WAJIB encrypted (AES-256)
   ```bash
   # Example: encrypt database dump
   mysqldump -u root -p"$DB_PASSWORD" dbname | \
   openssl enc -aes-256-cbc -salt -pbkdf2 -pass pass:"$BACKUP_KEY" \
   > backup-$(date +%Y%m%d).sql.enc
   ```

2. **Access Control:**
   - Backup storage: restricted access (IAM roles, not public)
   - Backup keys: stored in secrets manager (AWS Secrets Manager, HashiCorp Vault)
   - Backup logs: immutable, append-only

3. **Verification:**
   - Test restore: monthly (minimal)
   - Integrity check: checksum verification (SHA-256)
   - Backup completeness: verify all databases/files included

4. **Storage:**
   - 3-2-1 rule: 3 copies, 2 different media, 1 offsite
   - Retention: 30 days daily, 12 months monthly, 7 years yearly (adjust per regulation)
   - Geographic separation: backup di different region/datacenter

5. **Disaster Recovery:**
   - RPO (Recovery Point Objective): max data loss acceptable (e.g., 1 jam)
   - RTO (Recovery Time Objective): max downtime acceptable (e.g., 4 jam)
   - DR plan: documented, tested quarterly
   - Failover: automated jika possible

---

## Part M — Container & Deployment Security (Mandatory if using Docker/K8s)

### ⛔ Container Security

**Docker:**
```dockerfile
# ✅ DO: Use specific version, non-root user
FROM node:18-alpine
RUN addgroup -g 1001 appgroup && adduser -u 1001 -G appgroup -s /bin/sh -D appuser
USER appuser
WORKDIR /app
COPY --chown=appuser:appgroup package*.json ./
RUN npm ci --only=production
COPY --chown=appuser:appgroup . .
EXPOSE 3000
CMD ["node", "server.js"]

# ❌ DON'T: Latest tag, root user, secrets in image
FROM node:latest
COPY .env .env  # NEVER DO THIS
USER root
```

**Requirements:**
1. **Image Security:**
   - Use official images, specific versions (no `latest`)
   - Scan images: `trivy image myapp:latest`
   - Multi-stage builds (reduce attack surface)
   - Non-root user di container

2. **Runtime Security:**
   - Read-only filesystem dimana possible
   - Resource limits (CPU, memory)
   - Network policies (restrict container communication)
   - Secrets via environment variables atau secrets manager (bukan file di image)

3. **Orchestration (Kubernetes):**
   - Pod Security Policies (restrict privileges)
   - Network Policies (zero-trust networking)
   - RBAC (Role-Based Access Control)
   - Secrets encryption at rest (etcd encryption)
   - Audit logging enabled

---

## Part N — WebSocket Security (Mandatory if using WebSocket)

### ⛔ WebSocket Security

**Requirements:**
1. **Authentication:**
   - Authenticate WebSocket connections (token in query param atau first message)
   - Validate origin header (prevent CSRF)
   - Use `wss://` (TLS) di production

2. **Authorization:**
   - Check permissions per message (not just connection)
   - Implement rate limiting per connection
   - Validate message format (JSON schema)

3. **Message Security:**
   - Sanitize all incoming messages (prevent XSS)
   - Limit message size (prevent DoS)
   - Implement ping/pong untuk connection health

**Implementation:**
```javascript
// Server-side WebSocket security
const wss = new WebSocketServer({ 
  port: 8080,
  verifyClient: (info, callback) => {
    // 1. Check origin
    const allowedOrigins = ['https://app.example.com'];
    if (!allowedOrigins.includes(info.origin)) {
      return callback(false, 403, 'Forbidden');
    }
    
    // 2. Authenticate via token
    const url = new URL(info.req.url, 'http://localhost');
    const token = url.searchParams.get('token');
    const user = verifyToken(token);
    
    if (!user) {
      return callback(false, 401, 'Unauthorized');
    }
    
    // 3. Attach user to request
    info.req.user = user;
    callback(true);
  }
});

wss.on('connection', (ws, req) => {
  const user = req.user;
  
  // 4. Rate limiting per connection
  let messageCount = 0;
  const rateLimit = setInterval(() => { messageCount = 0; }, 1000);
  
  ws.on('message', (data) => {
    // 5. Check rate limit
    if (++messageCount > 100) {
      ws.close(1008, 'Rate limit exceeded');
      return;
    }
    
    // 6. Validate message size
    if (data.length > 1024 * 1024) { // 1MB max
      ws.close(1009, 'Message too large');
      return;
    }
    
    // 7. Parse and validate message
    let message;
    try {
      message = JSON.parse(data);
      // Validate against schema
    } catch (e) {
      ws.send(JSON.stringify({ error: 'Invalid message format' }));
      return;
    }
    
    // 8. Check authorization per message
    if (!canPerformAction(user, message.action)) {
      ws.send(JSON.stringify({ error: 'Unauthorized' }));
      return;
    }
    
    // 9. Process message (sanitize output)
    const response = processMessage(message);
    ws.send(JSON.stringify(response));
  });
  
  ws.on('close', () => {
    clearInterval(rateLimit);
  });
});
```

---

## Part O — GraphQL Security (Mandatory if using GraphQL)

### ⛔ GraphQL-Specific Security

**Vulnerabilities:**
1. **Introspection Query:** Exposes schema (disable di production)
2. **Deep Nesting:** DoS via deeply nested queries
3. **Batch Attacks:** Multiple queries dalam 1 request
4. **Field-Level Authorization:** Bypass via nested fields

**Mitigations:**
```javascript
// 1. Disable introspection di production
const server = new ApolloServer({
  schema,
  introspection: process.env.NODE_ENV !== 'production',
});

// 2. Query complexity limit
const depthLimit = require('graphql-depth-limit');
const complexityLimit = require('graphql-query-complexity');

const server = new ApolloServer({
  schema,
  validationRules: [
    depthLimit(5), // Max nesting depth
    complexityLimit({
      maxComplexity: 1000,
      variables: {},
    }),
  ],
});

// 3. Rate limiting
const rateLimit = require('express-rate-limit');
app.use('/graphql', rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // limit each IP to 100 requests per windowMs
}));

// 4. Field-level authorization
const resolvers = {
  Query: {
    user: async (parent, args, context) => {
      // Check if user can access this field
      if (!context.user.hasPermission('user:read', args.id)) {
        throw new Error('Unauthorized');
      }
      return await getUser(args.id);
    },
  },
};

// 5. Persisted queries (prevent arbitrary queries)
// Client sends query ID, server executes pre-approved query
```

---

## Part P — Network Security (Mandatory)

### ⛔ Network Security Controls

**Requirements:**
1. **Firewall Rules:**
   - Default deny (block all, allow explicit)
   - Whitelist IP ranges untuk admin access
   - Restrict database ports (3306, 5432) ke app servers only

2. **Web Application Firewall (WAF):**
   - OWASP Core Rule Set (CRS)
   - SQL injection protection
   - XSS protection
   - Rate limiting
   - Geographic blocking (jika applicable)

3. **DDoS Protection:**
   - CDN dengan DDoS mitigation (Cloudflare, AWS CloudFront)
   - Rate limiting di load balancer
   - Auto-scaling untuk absorb traffic spikes

4. **Network Segmentation:**
   - Public subnet: load balancer, web servers
   - Private subnet: app servers, databases
   - Management subnet: admin tools, monitoring
   - DMZ: bastion hosts, VPN endpoints

5. **VPN & Bastion:**
   - SSH access hanya via bastion host
   - VPN untuk remote access ke internal resources
   - MFA untuk VPN authentication

**Example: AWS Security Groups**
```
# Web server (public)
Inbound:
  - 80/tcp from 0.0.0.0/0 (HTTP)
  - 443/tcp from 0.0.0.0/0 (HTTPS)
Outbound:
  - All to app server SG

# App server (private)
Inbound:
  - 3000/tcp from web server SG
Outbound:
  - 3306/tcp to database SG

# Database (private)
Inbound:
  - 3306/tcp from app server SG
Outbound:
  - None
```

---

## Part Q — Security Monitoring & Alerting (Mandatory)

### ⛔ Security Monitoring

**WAJIB monitor dan alert:**

1. **Authentication Events:**
   - Failed login attempts (> 5 per menit dari same IP)
   - Successful login dari new location/device
   - Password changes
   - Account lockouts

2. **Authorization Events:**
   - Permission denied attempts
   - Privilege escalation attempts
   - Admin actions (user creation, deletion, role changes)

3. **Data Access:**
   - Bulk data exports (> 1000 records)
   - Access ke sensitive data (PII, financial)
   - Database query anomalies (slow queries, full table scans)

4. **System Events:**
   - Configuration changes
   - Deployment events
   - Service restarts
   - Disk/memory usage (> 80%)

5. **Network Events:**
   - Unusual traffic patterns
   - Port scanning attempts
   - DDoS indicators
   - Firewall rule violations

**Alerting:**
```yaml
# Example: Prometheus alerting rules
groups:
  - name: security_alerts
    rules:
      - alert: HighFailedLogins
        expr: rate(login_failures_total[5m]) > 10
        for: 2m
        labels:
          severity: critical
        annotations:
          summary: "High failed login rate detected"
          
      - alert: UnauthorizedAccess
        expr: rate(permission_denied_total[5m]) > 5
        for: 1m
        labels:
          severity: warning
        annotations:
          summary: "Multiple unauthorized access attempts"
          
      - alert: DataExfiltration
        expr: rate(data_export_bytes_total[5m]) > 100000000
        for: 5m
        labels:
          severity: critical
        annotations:
          summary: "Potential data exfiltration detected"
```

**Logging:**
- Centralized logging (ELK Stack, Splunk, Datadog)
- Immutable logs (append-only, tamper-evident)
- Log retention: 1 year (minimal), 7 years (financial/healthcare)
- Log format: structured (JSON) dengan timestamp, user_id, IP, action, result

**SIEM Integration:**
- Forward security logs ke SIEM (Security Information and Event Management)
- Correlate events across systems
- Automated incident response (SOAR - Security Orchestration, Automation, and Response)
