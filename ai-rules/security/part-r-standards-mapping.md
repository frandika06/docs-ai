# Part R — Standards Mapping

> **Type:** GUIDE (read-only)
> **Read when:** answering compliance questions, preparing a security assessment or readiness report, or checking that a standard's area is covered.

Maps external standards to the Parts of this baseline. The mapping shows **where the baseline addresses** each item; it is not a certification. Formal ISO/IEC 27001 conformity also needs organisational processes (risk assessment, statement of applicability, internal audit) that sit outside the code.

When a newer edition of a standard is published, map by category name and note the edition used in the report.

## 1. OWASP Top 10 (2025 edition)

Source: [OWASP Top Ten project](https://owasp.org/projects/top-ten) (official project page); 2025 edition list: [top10.owasp.org/2025](https://top10.owasp.org/2025). Category names below match the official list. OWASP describes the Top 10 as *a standard awareness document*: use it to make sure no risk category is overlooked, and use ASVS (Section 3) for testable requirements. The 2025 ranking combines contributed data with a community survey; two categories (A03, A09) were promoted by the survey.

| 2025 category | 2021 equivalent | Covered by |
|---|---|---|
| A01 Broken Access Control (includes SSRF) | A01, A10 SSRF | G (deny by default, object/function level), D (IDOR, SSRF), H (sensitive operations), B (CORS) |
| A02 Security Misconfiguration | A05 | B (headers, CSP, cookies), M (containers), P (network), I (release checks) |
| A03 Software Supply Chain Failures | A06 Vulnerable and Outdated Components (broadened) | E §2 (dependency policy, lock files, audits, SBOM, build integrity, CI), B (`CDN_ALLOWED`, SRI), M (image scanning, pinned bases), J (CVE response) |
| A04 Cryptographic Failures | A02 | A (secrets, encryption at rest), C (password hashing), E (crypto rules), L (encrypted backups), P (TLS) |
| A05 Injection | A03 | D (validation, parameterised queries, encoding), E (no dynamic execution), O (GraphQL arguments) |
| A06 Insecure Design | A04 | H (sensitive operations, step-up), C (lockout, enumeration), E (abuse-prone flows, rate limits), K (privacy by design) |
| A07 Authentication Failures | A07 Identification and Authentication Failures | C, F |
| A08 Software or Data Integrity Failures | A08 | E (webhook signatures, unsafe deserialization via D), M (deploy integrity), L (checksums), H (append-only audit) |
| A09 Security Logging and Alerting Failures | A09 Security Logging and Monitoring Failures | H (audit trail), Q (logging, alerting) |
| A10 Mishandling of Exceptional Conditions | — (new) | E §6 (fail closed, global handler, transactions, timeouts, async failures), D (generic errors), Q (exception logging) |

## 2. OWASP API Security Top 10 — 2023

| Item | Covered by |
|---|---|
| API1 Broken Object Level Authorization | G §1.4, D (IDOR) |
| API2 Broken Authentication | C, F |
| API3 Broken Object Property Level Authorization | G §1.5, D §2 (explicit response fields, no mass assignment) |
| API4 Unrestricted Resource Consumption | E §3, C §1, O (cost limits), N (message limits), D (upload size) |
| API5 Broken Function Level Authorization | G §1.6 |
| API6 Unrestricted Access to Sensitive Business Flows | E §3, D §4 (bot protection), H |
| API7 Server Side Request Forgery | D §1 (SSRF) |
| API8 Security Misconfiguration | B, M, P, I |
| API9 Improper Inventory Management | E (dependency inventory), `dev-docs/postman/` and API docs kept current, P (no forgotten exposed hosts), `workflow/04-staging.md` |
| API10 Unsafe Consumption of APIs | E §1 (outbound integrations), F (IdP token validation) |

## 3. OWASP ASVS 5.0 — Level 2 (by chapter name)

| ASVS chapter | Covered by |
|---|---|
| Encoding and Sanitization | D |
| Validation and Business Logic | D, E §3, H |
| Web Frontend Security | B |
| API and Web Service | D, E §3, G, O |
| File Handling | D §3 |
| Authentication | C |
| Session Management | C §5, B §4 |
| Authorization | G, H |
| Self-contained Tokens | C §6, F |
| OAuth and OIDC | F |
| Cryptography | A §6, E §1, C §3 |
| Secure Communication | B (HSTS), P §5 |
| Configuration | A, B, M, P |
| Data Protection | K, A |
| Secure Coding and Architecture | E, M |
| Security Logging and Error Handling | H, Q, D §2 |
| WebRTC | Not covered by default — assess per project if used |

Projects already assessed against ASVS 4.0.3 MAY keep that version; its chapters (V1–V14) map to the same Parts by topic.

## 4. ISO/IEC 27001:2022 Annex A

Themes: **5 Organizational**, **6 People**, **7 Physical**, **8 Technological**. Only controls the baseline directly supports are listed.

| Control | Covered by |
|---|---|
| 5.15 Access control | G, C, P |
| 5.16 Identity management | F, G §2 (separate Super Admin identity) |
| 5.17 Authentication information | A, C §3 |
| 5.18 Access rights | G, H (role change audit) |
| 5.24 Information security incident management planning and preparation | J |
| 5.26 Response to information security incidents | J |
| 5.27 Learning from information security incidents | J §2 step 7 |
| 5.28 Collection of evidence | J §2 step 2, H |
| 5.34 Privacy and protection of PII | K |
| 6.8 Information security event reporting | J §2 step 1, Q |
| 7.x Physical controls | Out of scope for code; hosting provider / owner responsibility |
| 8.2 Privileged access rights | G §2–4, P §2 |
| 8.3 Information access restriction | G, K §2 |
| 8.4 Access to source code | A §5 (private repos, least-privilege tokens) |
| 8.5 Secure authentication | C, F |
| 8.8 Management of technical vulnerabilities | E §2, §4, J §4, M |
| 8.9 Configuration management | B, M, P, `PROJECT_CONFIG.md` |
| 8.10 Information deletion | H §3, K §5 |
| 8.11 Data masking | K §2–3 |
| 8.12 Data leakage prevention | A §3, D §4 (search via POST), K, H (export audit) |
| 8.13 Information backup | L |
| 8.15 Logging | H §2, Q §1 |
| 8.16 Monitoring activities | Q |
| 8.17 Clock synchronization | Q §1, F §3 |
| 8.20 Networks security | P |
| 8.22 Segregation of networks | P §6 |
| 8.24 Use of cryptography | A §6, E §1, L, P §5 |
| 8.25 Secure development life cycle | E, I, `workflow/` |
| 8.26 Application security requirements | This baseline + `PROJECT_CONFIG.md` parameters |
| 8.28 Secure coding | D, E |
| 8.29 Security testing in development and acceptance | E §4–5, I |
| 8.31 Separation of development, test and production environments | K §3, `workflow/04-staging.md` |
| 8.32 Change management | `workflow/01`–`03`, I |
| 8.33 Test information | K §3–4 |

## 5. ISO/IEC 27701 (privacy, SHOULD)

Part K covers the technical side: PII inventory (`PII_FIELDS`), minimisation, masking, retention and deletion, data-subject requests, processor documentation. Controller/processor agreements, records of processing and privacy impact assessments are owner/organisation tasks; agents MAY draft them on request from `reports-templates/README.md`.

## 6. OWASP Top 10 for LLM Applications 2025

Source: [genai.owasp.org/llm-top-10](https://genai.owasp.org/llm-top-10/). Applies when `AI_FEATURES` is on; controls per category are in [Part S §3](./part-s-ai-llm-security.md).

| Category | Parts |
|---|---|
| LLM01 Prompt Injection | S §1, §3, §4 |
| LLM02 Sensitive Information Disclosure | S §3, K §6, A |
| LLM03 Supply Chain | S §1, E §2 |
| LLM04 Data and Model Poisoning | S §3 |
| LLM05 Improper Output Handling | S §3, §5, D |
| LLM06 Excessive Agency | S §3, G |
| LLM07 System Prompt Leakage | S §3, A |
| LLM08 Vector and Embedding Weaknesses | S §3, G |
| LLM09 Misinformation | S §3, §5 |
| LLM10 Unbounded Consumption | S §3, E §3 |

## 7. Using this mapping in reports

For a security readiness or assessment report: list each standard item, the Part, the evidence (test, config, screenshot path) and the status (`PASS` / `FAIL` / `n/a`, per `testing/qa-gate.md`). Findings from a gray-box self-assessment (Part E §5) reference the category IDs above.

---
Back to [Security Baseline](./README.md)
