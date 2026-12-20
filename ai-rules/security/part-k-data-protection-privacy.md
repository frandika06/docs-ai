# Part K — Data Protection and Privacy

> **Type:** RULE (read-only)
> **Read when:** adding personal-data fields, building lists/exports/search over people, copying data between environments, writing seeders or tests.

Applies the principles of ISO/IEC 27701 and common data protection laws (lawfulness, purpose limitation, minimisation, accuracy, storage limitation, integrity and confidentiality). The applicable law is named in `STANDING_RULES.md`.

## 1. Classification

| Class | Examples | Default handling |
|---|---|---|
| Highly sensitive | National ID numbers, passport, tax ID, health, biometrics, religion, financial account numbers, children's data | Masked everywhere; not displayed, searchable or exported unless a specific permission allows it; SHOULD be encrypted at rest |
| Personal | Name with contact data, phone, personal email, address, date of birth, photo, precise location | Listed in `PII_FIELDS`; masked in lists/exports by default |
| Internal | Business records without personal data | Normal access control |

List the project's fields in `PII_FIELDS` (`PROJECT_CONFIG.md`) and keep them in sync with the database documentation.

## 2. Masking in UI and exports

1. Fields in `PII_FIELDS` are **masked by default** in lists, detail views, exports, logs, audit diffs and notifications.
2. Unmasking is a permission (e.g. `employee.pii.view`, `employee.pii.export`). The UI MAY offer a "show" toggle per field for permitted users; each reveal of highly sensitive data is audited (Part H).
3. **National ID numbers** (and similar government identifiers) MUST NOT be displayed, used as a search key, or exported unless the user has an explicit permission for that purpose. Never use them as URL parameters or primary keys.
4. Mask on the **server** — the API never sends the unmasked value to a client that may not see it.

| Type | Masked example |
|---|---|
| Email | `j***@example.com` |
| Phone | `+62 8** **** 7890` (last 4 visible) |
| National ID | `************3456` (last 4) or fully hidden |
| Bank / card | `**** **** **** 1111` |
| Address | City/region only |
| Date of birth | Year only or age band |

## 3. Data across environments

- A **local database containing real data is production data**: same confidentiality rules, encrypted disk, never committed, never shared, deleted when no longer needed.
- Production → staging/local copies MUST be **masked** (names, contacts, IDs, free-text fields, files) unless the owner approves raw data for a named purpose and period (`AGENTS.md` 2.4, `workflow/04-staging.md`). Record the approval.
- Masking is deterministic where joins/uniqueness matter, and irreversible.
- Dumps and exports live in `backup/` or `.artifacts/` locally (git-ignored), never in code folders, chat or issue trackers.

## 4. Test and seed data

- Seeders, fixtures and tests use **synthetic** data (faker with a fixed seed, `example.com` emails, invalid-by-design ID numbers).
- Production seeders contain only real reference data (lookup tables, regions, configuration), never real people.
- Screenshots and reports for stakeholders use demo data or masked data.

## 5. Data-subject rights and retention

- Support, per the applicable law: access/export of a person's data (machine-readable), correction, deletion or anonymisation (where no legal retention applies), and consent withdrawal when consent is the legal basis.
- Define retention per data category in `dev-docs/architecture/`; implement scheduled purge/anonymisation jobs (audited). Soft-deleted personal data is purged after its retention period.
- Collect only fields with a stated purpose; do not add "nice to have" personal fields.
- Privacy notice and consent text come from the owner; do not invent legal text.

## 6. Transfer and processors

- Personal data sent to third parties (email/SMS providers, analytics, AI/LLM APIs, cloud storage) requires owner approval and is documented in `dev-docs/integrations/` (what data, purpose, provider location).
- Never send personal data or secrets to external AI tools, pastebins or online converters for convenience.

## 7. Applicable law (`PRIVACY_LAW`)

The project's data protection law is set in `PROJECT_CONFIG.md` (`PRIVACY_LAW`, several allowed). The table is a working summary for engineers, not legal advice: legal text, privacy notices and the final interpretation come from the owner or their counsel.

| Obligation | Indonesia — UU PDP (Law No. 27 of 2022) | EU — GDPR | What the system provides |
|---|---|---|---|
| Legal basis and purpose | Required for each processing purpose | Art. 6 | Purpose recorded per data category; consent stored with timestamp and version when consent is the basis |
| Data-subject rights | Access, correction, deletion, objection, portability, withdraw consent | Art. 15–22 | Export (machine-readable), correction, deletion/anonymisation, consent withdrawal (Section 5) |
| Breach notification | Written notice to data subjects and the authority **within 3 × 24 hours** | Supervisory authority **within 72 hours**; data subjects when high risk | Incident runbook (Part J) with the deadline from `PRIVACY_LAW`; audit trail and logs that show what was accessed |
| Impact assessment | Required for high-risk processing | DPIA, Art. 35 | Note in `dev-docs/architecture/` for high-risk features (large-scale, sensitive data, profiling, AI) |
| Data protection officer | Required in specified cases | Art. 37 | Contact recorded in `PROJECT_CONFIG.md` when appointed |
| Cross-border transfer | Allowed under conditions (adequacy, safeguards or consent) | Chapter V | Processor list with provider location (Section 6) |
| Sensitive / specific data | Health, biometric, genetic, criminal records, children's data, personal financial data, etc. | Art. 9–10 | Listed in `PII_FIELDS` with stricter access, masking and retention |

Other jurisdictions: add a row in `STANDING_RULES.md` naming the law and its breach deadline.

---
Back to [Security Baseline](./README.md)
