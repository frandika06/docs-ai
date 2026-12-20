# Monthly Report Rules

> **Type:** RULE (read-only)
> **Read when:** the owner asks for a monthly (or periodic) progress report, or a final `.docx` / `.pdf` report.

## 1. Pipeline

```
reports/task/YYYY-MM/*.md  +  commit logs  +  screenshots
        │
        ▼
reports/monthly/YYYY-MM/YYYY-MM-monthly-report.md     <- markdown draft (editable until delivered)
reports/monthly/YYYY-MM/assets/fig-NN-{slug}.png      <- screenshots
        │   conversion using the owner's template (referensi-data/templates/)
        ▼
reports/monthly/YYYY-MM/final/{file-name}.docx
reports/monthly/YYYY-MM/final/{file-name}.pdf
```

1. The **markdown draft is the source**. Fix content in the draft, then regenerate; do not hand-edit the `.docx` unless the owner asks.
2. The **owner's template** (`referensi-data/templates/{monthly-report-template}.docx` or `.dotx`) defines page size, margins, fonts, styles, cover, header/footer and signature block. Copy it; never modify the original in `referensi-data/`.
3. Each project has `reports/monthly/README.md` (from [monthly-conversion-readme-template.md](./monthly-conversion-readme-template.md)) recording the template file, style mapping, file naming and conversion steps. Create it the first time; follow it every month after.
4. The `.pdf` is exported from the generated `.docx` so both are identical in content.
5. If no owner template exists, ask once; if the owner says "use your best judgement", use a clean A4 layout and record that decision in `reports/monthly/README.md`.

## 2. Content sources and dates

- Tasks come from `reports/task/YYYY-MM/`, daily reports (`reports/daily/YYYY-MM/`, when kept), commit logs (`dev-docs/ai/commit-logs/`) and `planning/requests-log.md` for that month.
- Every task appears in the month it was actually done. See `README.md` Section 3.2 (no moving work between periods without an explicit owner instruction; original dates recorded).
- Every number (task count, percentage, uptime, user count) is recomputed from the source, not estimated.

## 3. Task table

One row per task, ordered by date:

| No | Date | Activity | Category | Module | Status | Evidence |
|---|---|---|---|---|---|---|
| 1 | 2026-03-04 | Added contract renewal reminder | Feature | HR | Done | Fig. 3 |

- Activity text is plain language for the reader (no class names, no commit hashes in external versions).
- Category uses reader-friendly labels (Feature, Fix, Improvement, Security, Maintenance, Documentation).
- Status: `Done`, `In progress`, `On hold (waiting for {party})`.

## 4. Screenshots

| Rule | Value |
|---|---|
| Format | PNG, saved as `assets/fig-NN-{slug}.png` |
| Width in document | Uniform; fit the text width of the template (e.g. 15–16 cm on A4 with 2.5 cm margins). Never wider than the text area |
| Capture size | Desktop 1366–1440 px wide unless showing a mobile view; crop to the relevant area |
| Caption | Below the image: `Figure {N}. {What it shows}`; numbered consecutively; referenced in the text or task table |
| Content | Staging or production with demo/masked data. No local URLs, device names, bookmarks bars, developer tools, environment badges, notification popups |
| Personal data | Masked or blurred unless the recipient is authorised and the purpose requires it |
| Quality | Readable at print size; no screenshots of screenshots |

## 5. Before delivery

- [ ] Zero placeholders, facts verified (`README.md` Section 3.3)
- [ ] All figures present, numbered, captioned, referenced
- [ ] Totals and counts recomputed
- [ ] Document properties (author, company, title) set to the owner's values, no tool or AI names
- [ ] `.docx` opened and checked (layout, page breaks, table of contents updated); `.pdf` exported and checked page by page
- [ ] Owner reviewed the draft (or `STANDING_RULES.md` allows direct delivery)
- [ ] After delivery: entry in `reports/delivery-log.md`; the files become immutable
