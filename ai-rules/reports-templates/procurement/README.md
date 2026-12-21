# procurement/ — Procurement Documents (Optional Module)

> **Type:** RULE (read-only)
> **Read when:** the owner asks for terms of reference, a budget plan, an owner's estimate, a quotation, progress reports (inception / interim / final), an operational manual, a handover certificate, a receipt or an invoice for a software/service engagement.

These templates are generic skeletons. Headings are in English with the common Indonesian term in parentheses; write the final document in the language the recipient requires. Real formats are often prescribed by the buyer or by regulation: **the buyer's official template or regulation always wins** over these skeletons.

## 1. Documents

| Document | Indonesian term | Prepared by | Template |
|---|---|---|---|
| Terms of Reference | Kerangka Acuan Kerja (KAK) | buyer (often drafted with the provider) | [terms-of-reference-template.md](./terms-of-reference-template.md) |
| Budget Plan | Rencana Anggaran Biaya (RAB) | buyer or provider | [budget-plan-template.md](./budget-plan-template.md) |
| Owner's Estimate | Harga Perkiraan Sendiri (HPS) | buyer | [owner-estimate-template.md](./owner-estimate-template.md) |
| Quotation | Surat Penawaran Harga | provider | [quotation-template.md](./quotation-template.md) |
| Inception / Interim / Final Report, Operational Manual | Laporan Awal / Pertengahan / Akhir, Panduan Operasional | provider | [progress-reports.md](./progress-reports.md) (rules, no fill-in template) |
| Handover Certificate | Berita Acara Serah Terima (BAST) | both parties | [handover-certificate-template.md](./handover-certificate-template.md) |
| Receipt / Invoice | Kuitansi / Invoice | provider | [receipt-invoice-template.md](./receipt-invoice-template.md) |

## 2. Output

```
reports/procurement/
├── CONVENTIONS.md     <- per-client constants for progress reports (progress-reports.md Section 8)
└── {YYYY}-{package-slug}/
    ├── working/       <- sources, calculations (spreadsheet), notes
    └── package/       <- final .docx / .pdf / .xlsx for signature or submission
```

## 3. Rules

1. **Consistency across documents.** Package name, scope items, quantities, unit prices, totals, dates and party details MUST be identical across KAK, RAB, HPS, quotation, BAST and invoice. Keep one calculation source (spreadsheet in `working/`) and derive all documents from it.
2. **Numbers.** Recompute every line (`qty × unit price`), subtotal, tax and grand total. Write the grand total in words as well when the format requires it, and check that words and figures match.
3. **Tax and fees** are parameters (`{tax name} {rate} %`), never assumed. Verify the current rate and whether prices are tax-inclusive with the owner or official sources.
4. **Parties.** Names, titles, positions, registration numbers, addresses and bank details come only from official documents provided by the owner (`referensi-data/`). Never invent or guess. Bank account details are personal/financial data: include only in documents that need them.
5. **Independence.** The owner's estimate (HPS) belongs to the buyer. If the provider is asked to draft it, mark it as a draft for the buyer's review and tell the owner.
6. **Dates and numbering.** Document numbers and dates follow the issuer's numbering scheme; true dates only (`../README.md` Section 3.2).
7. Zero placeholders, verified facts, external hygiene, immutability after submission: `../README.md` Section 3 and `../external-package.md`.
