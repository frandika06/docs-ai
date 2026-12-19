# Monthly Report Conversion README Template

> **Type:** TEMPLATE → output: `reports/monthly/README.md`
> Created once per project, the first time a monthly report is produced. Records how the markdown draft becomes the official `.docx` and `.pdf`, so every month (and every agent) produces the same result.

---

~~~~markdown
# Monthly Reports — Conversion Rules

## Template

| Item | Value |
|---|---|
| Owner template | `referensi-data/templates/{file}.docx` (read-only; work on a copy) |
| Page | {A4 portrait}, margins {2.5 cm all sides} |
| Body font | {font, size, line spacing} |
| Text width | {16 cm} → screenshot width {16 cm} |
| Cover / header / footer | {from template; fields to fill} |
| Signature block | {who signs, title — verified against official source} |

## Style mapping

| Markdown | Word style in template |
|---|---|
| `#` | {Title} |
| `##` | {Heading 1} |
| `###` | {Heading 2} |
| paragraph | {Body Text} |
| table | {table style name}, header row repeated |
| image | centred, width {16 cm} |
| caption `*Figure N. ...*` | {Caption}, below image |

## File naming

- Draft: `reports/monthly/YYYY-MM/YYYY-MM-monthly-report.md`
- Final: `reports/monthly/YYYY-MM/final/{e.g. monthly-report-{system}-YYYY-MM}.docx` and `.pdf`
- Correction after delivery: `...-v2.docx` / `...-v2.pdf` with change note

## Conversion steps

1. {Tool and command used to generate .docx from the draft with the template as reference / base document}
2. Update table of contents and fields; check page breaks and table widths.
3. Set document properties: author {owner}, company {organisation}, title {title}.
4. Export PDF from the .docx; check every page.
5. Run the pre-delivery checklist in `ai-rules/reports-templates/monthly-report-rules.md` Section 5.

## Project-specific notes

| Date | Decision | By |
|---|---|---|
| {YYYY-MM-DD} | {e.g. Recipient wants activities grouped by module} | owner |
~~~~
