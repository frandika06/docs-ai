# referensi-data/ — Owner's Source Documents

> **Type:** TEMPLATE → output: `referensi-data/README.md`
> Copy to the project root as the index of the owner's knowledge files. The owner drops files here; agents read them. Replaces the old `ai-rules/reference/` folder: source documents belong to the project, not to the rulebook.

## 1. What this folder is

`referensi-data/` holds the real-world material the system is built from: regulations, SOPs, forms, branding, raw data, report templates, meeting records, vendor documents.

| Rule | |
|---|---|
| Read-only for agents | Agents MUST NOT edit, rename, move or delete anything here. Need a corrected file? Ask the owner for a new version. |
| Never committed | It may contain personal data and secrets. It stays outside every code repo and is ignored by the root `.gitignore`. Do not copy files from here into a repo, except assets the owner approved for the product (e.g. logo, UI template files) — never raw data. |
| Extract, then use | Large sources (PDF, DOCX, XLSX, slides, transcripts) are first summarised into Markdown in an output folder, and the agent works from the summary. |
| Cite sources | Planning and module docs name the file they came from (`referensi-data/{folder}/{file}`, page/sheet/section). |

## 2. Suggested layout

```
referensi-data/
├── README.md            <- this index
├── regulations/         <- laws, decrees, official guidelines
├── sop/                 <- procedures, approval flows, business rules
├── forms/               <- paper/PDF forms, letters, official document templates (Word)
├── branding/            <- logo, colours, fonts, style guide, email header
├── ui-template/         <- purchased/provided UI template, one folder per template + its docs
├── data-sources/        <- spreadsheets, CSV, exports from current systems (may contain personal data)
├── report-templates/    <- report formats the system must reproduce
├── meetings/            <- recordings, transcripts, the owner's raw notes
├── vendor-docs/         <- third-party API docs, integration manuals, contracts
└── apps-reference/      <- screenshots or docs of reference applications
```

Projects MAY use other names; keep this README's index accurate.

## 3. Index

| Path | What it is | Received | From | Sensitive | Extracted to |
|---|---|---|---|---|---|
| `sop/{file}.pdf` | {approval procedure} | {YYYY-MM-DD} | {department} | no | `dev-docs/knowledge/{topic}.md` |
| `data-sources/{file}.xlsx` | {staff list export} | {YYYY-MM-DD} | {HR} | **yes — personal data** | `planning/database.md` (structure only) |
| `meetings/{file}` | {kick-off recording} | {YYYY-MM-DD} | owner | yes | `planning/meetings/{YYYY-MM-DD}-{topic}.md` |

## 4. How agents use it

1. **Find** the relevant files through the index; ask the owner if a file is missing.
2. **Extract** large or binary sources into Markdown before relying on them:
   - Domain knowledge (rules, regulations, glossaries) → `dev-docs/knowledge/{topic}.md`
   - Requirements and scope → `planning/` (PRD, modules, database)
   - Meeting content → `planning/meetings/` + `requests-log.md` + `decisions-log.md`
   - Integration details → `dev-docs/integrations/{service}.md`
   Each extract starts with: source path, date read, and what was left out.
3. **Data structure, not data.** From spreadsheets, extract columns, types, code lists and row counts. Do not copy personal data into docs, fixtures or seeders. Test data is synthetic or masked.
4. **Record traceability** in module docs: which source drove which rule, form or table.
5. **Fill the index** (Section 3) when you process a file.

## 5. Source hierarchy

When sources disagree, trust them in this order and report the conflict to the owner:

1. Official documents (signed regulations, decrees, approved SOPs, contracts)
2. Raw data (exports from systems in use, filled forms)
3. Informal material (meeting notes, chat messages, drafts)
4. Assumptions (yours) — always labelled as assumptions

Verify names, titles, positions, units and legal references against official documents before they appear in the UI, reports or generated documents. Never invent them.

## 6. Secrets found here

If a file contains credentials (passwords, API keys, tokens): do not copy or repeat the value. Tell the owner, and move the reference into `prod-docs/credentials/` (or `.env` for code) as instructed.
