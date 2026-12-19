# Part D — Input Validation, Output Encoding, Uploads and Public Forms

> **Type:** RULE (read-only)
> **Read when:** building any form, endpoint, file upload, search, import or public page.

## 1. Input validation

1. Validate **every** input on the server (body, query, headers, route params, cookies, webhook payloads, imported files) — client-side validation is UX only.
2. Allow-list approach: type, length, range, format, enum. Reject unknown fields on write endpoints (no mass assignment: Laravel `$fillable`/FormRequest `validated()`, DTOs, Zod/pydantic schemas with strict mode).
3. Enforce `Content-Type` on request bodies (JSON APIs accept `application/json` only); limit body size.
4. Normalise before validating (Unicode NFC, trim) and validate after decoding.

| Threat | Required defence |
|---|---|
| SQL injection | ORM / parameterised queries only. Dynamic column/sort names via allow-list. |
| NoSQL / LDAP injection | Typed query builders; never concatenate user input into filters; escape LDAP special characters. |
| Command injection | No shell with user input. If a process is required, pass an argument array to a fixed binary. |
| Path traversal | Never build file paths from user input; use generated IDs. If unavoidable: `basename()` + `realpath()` check inside the allowed root. |
| SSRF | Outbound URLs from users only via allow-listed hosts; block private/link-local/metadata IP ranges after DNS resolution; no redirects to unvalidated hosts. |
| XXE | Disable external entities and DTDs in XML parsers. |
| Unsafe deserialization | Never deserialize untrusted data with native serializers (`unserialize`, `pickle`, Java serialization). Use JSON + schema. |
| ReDoS | No nested quantifiers on user input; set length limits before regex. |
| Race conditions | Row locks (`SELECT ... FOR UPDATE`), unique constraints or atomic updates for balances, stock, quotas, sequential numbers. |
| IDOR | Every record lookup is authorised for the current user (Part G). UUIDs reduce guessing but are **not** access control. |

## 2. Output encoding and errors

- Encode by context: HTML (template auto-escaping: Blade `{{ }}`, Vue/React default bindings), attributes, URLs, JS, CSV.
- Raw HTML output (`{!! !!}`, `v-html`, `dangerouslySetInnerHTML`) only for sanitised content (server-side allow-list sanitizer such as HTML Purifier / DOMPurify) and never for user-controlled strings.
- CSV/Excel exports: prefix cells starting with `=`, `+`, `-`, `@`, tab or CR with `'` (formula injection).
- Production: debug off, generic error pages, no stack traces, SQL, file paths or versions in responses. Errors are logged with a correlation ID shown to the user.
- API responses return only the fields the caller is allowed to see (explicit resources/serializers, never raw models).

## 3. File uploads

| Rule | Detail |
|---|---|
| Storage | `UPLOAD_STORAGE=private`: outside the web root / private bucket. Never directly in `public/`. |
| Size | ≤ `UPLOAD_MAX_MB` (default 10), enforced at proxy and app level |
| Type | Allow-list extensions **and** verify content by magic bytes (MIME sniffing on the server); reject mismatches. Never trust the client `Content-Type`. |
| Name | Random name (UUID); keep the original name only as metadata, sanitised |
| Images | Re-encode / strip metadata (EXIF location) where practical |
| Dangerous types | No executable/script types (`.php`, `.phtml`, `.js`, `.html`, `.svg` unless sanitised); storage path not executable |
| Serving | Through an authorised route (permission check per file) or a short-lived signed URL. Send `Content-Disposition` and `X-Content-Type-Options: nosniff`. |
| Preview | Show documents/images in an in-app modal viewer instead of opening raw storage URLs in new tabs |
| Scanning | Malware scan (e.g. ClamAV) for files shared with other users, when available |
| Audit | Upload, download of sensitive documents and delete are audited (Part H) |

## 4. Public pages, search and forms

- **Search via POST** on public sites when the query can contain personal data (names, ID numbers) — query strings leak into logs, history, referrers and analytics. Use POST + redirect to a result page without the query, or a short-lived opaque search ID. Internal admin search MAY use GET when results are permission-protected and queries are not sensitive.
- **Bot protection** (reCAPTCHA, Cloudflare Turnstile, hCaptcha or equivalent) on every public form: registration, contact, login after failures, password reset, public search, public submissions. Verify the token server-side. The provider's origins go into CSP (Part B).
- Throttle all public endpoints (`RATE_LIMIT_PUBLIC`, Part C).
- Blocked or rate-limited visitors see a friendly page (what happened, when to retry), not a raw `403`/`429`.
- Public pages show only real, approved content — no placeholder or invented data in production.
- Private/personal apps that must not be public: restrict to an allow-list of accounts and keep `noindex` + `robots.txt` disallow-all even in production.

## 5. Framework examples

| Stack | Validation | Encoding / sanitizing | Upload checks |
|---|---|---|---|
| Laravel | FormRequest + `$request->validated()` | Blade `{{ }}`; HTML Purifier for rich text | `mimes:` + `mimetypes:` rules, `Storage::disk('private')`, `temporaryUrl()` |
| Node | Zod / Joi / class-validator (`whitelist: true`) | Framework escaping; DOMPurify (server via jsdom) | `file-type` magic-byte check, `multer` limits |
| Go | `go-playground/validator` | `html/template` | `http.DetectContentType`, `MaxBytesReader` |
| Django / FastAPI | Forms/serializers / pydantic (`extra='forbid'`) | Template auto-escape; `bleach`/`nh3` | `python-magic`, size limits in server and app |

---
Back to [Security Baseline](./README.md)
