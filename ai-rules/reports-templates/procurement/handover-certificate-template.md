# Handover Certificate Template (Berita Acara Serah Terima / BAST)

> **Type:** TEMPLATE → output: `reports/procurement/{YYYY}-{package-slug}/package/handover-certificate.{docx|pdf}`
> Rules: [README.md](./README.md). Signed by both parties; once signed it is immutable.

---

~~~~markdown
# Handover Certificate (Berita Acara Serah Terima)
No.: {document number}

On {weekday}, {date in words} ({YYYY-MM-DD}), at {place}, the undersigned:

1. **{Name}**, {title}, {organisation}, acting for the provider — hereinafter **FIRST PARTY (PIHAK PERTAMA)**
2. **{Name}**, {title}, {organisation}, acting for the buyer — hereinafter **SECOND PARTY (PIHAK KEDUA)**

based on {contract / work order no. and date}, declare that the FIRST PARTY hands over and the SECOND PARTY receives the following work:

| No | Deliverable | Description | Qty | Condition |
|---|---|---|---|---|
| 1 | {Application module X} | {running at production URL, version vX.Y.Z} | 1 | {complete, tested} |
| 2 | {Source code} | {repository access / archive with checksum} | 1 | {complete} |
| 3 | {Documentation} | {user guide, technical handover document} | {n} | {complete} |
| 4 | {Training} | {date, participants} | 1 | {done} |

Acceptance basis: {UAT result / acceptance test document no.}
Warranty / maintenance period: {from – to}

This certificate is made in {N} originals with equal legal force.

| FIRST PARTY | SECOND PARTY |
|---|---|
| {signature} | {signature} |
| {Name} | {Name} |
| {Title} | {Title} |
~~~~

Checks: names and titles verified against official documents; contract number and date verified; deliverables match the terms of reference and quotation.
