# HTTP Security Headers (Mandatory — Setup by AI)

> **IMMUTABLE -- AI TIDAK BOLEH mengubah file ini. Baca sebagai panduan. Untuk output, lihat mapping di ai-rules/README.md.**

> **Status:** GUIDANCE — Bagian dari security standard. Lihat [README.md](./README.md) untuk index lengkap.

###  AI WAJIB Setup di Setiap Project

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

Kembali ke [Index](./README.md)
