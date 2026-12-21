# External Document Package

> **Type:** RULE (read-only)
> **Read when:** producing any document for people outside the team: vendors, auditors, management, the public, end users, authorities.

## 1. Structure

```
reports/{YYYY-MM-DD}-{purpose}/
├── working/          <- sources, drafts, notes, data extracts, conversion scripts (never shipped)
└── package/          <- only final files, named for the recipient, ready to zip
    ├── 01-{document}.pdf
    ├── 02-{document}.docx
    └── ...
```

- `{YYYY-MM-DD}` = date the package is prepared; `{purpose}` = kebab-case (`vendor-handover`, `security-audit-evidence`, `board-presentation`).
- File names inside `package/` are descriptive and neutral (`01-system-overview.pdf`), with an order prefix when the reader should follow a sequence.
- Zip as `{YYYY-MM-DD}-{purpose}.zip` next to `package/` only when the owner asks to deliver; record the delivery in `reports/delivery-log.md`.

## 2. Adapt content to the audience

| Audience | Wants | Include | Leave out |
|---|---|---|---|
| Vendor / partner developer | how to integrate or take over | architecture, API contracts, environments (public URLs only), data formats, contacts by role | internal backlog, cost discussions, other clients |
| Auditor / assessor | evidence of controls | control mapping (`security/part-r-standards-mapping.md`), policies, evidence screenshots, logs excerpts (masked), dates | exploitable detail beyond what is asked, secrets |
| Management / decision makers | status, risk, cost, decision needed | one-page summary, timeline, risks, options with a recommendation | code, commands, jargon |
| Public | what the service does, how to use it | plain language, accessibility, contact channel | internals, names of staff unless approved |
| End users | how to do their tasks | step-by-step guides per role, screenshots, FAQ | technical background |

Start every external document with a short summary in the reader's terms. Explain unavoidable technical terms once.

## 3. Hygiene — MUST NOT appear in external documents

- Local paths (`/home/...`, `C:\...`, project root paths), device or computer names, usernames of the local machine
- SSH aliases, internal hostnames, private IPs, local URLs (`*.test`, `localhost`), staging URLs unless the recipient is meant to use them
- Internal tool names (editor, agent, sync platform, local dev tools) and **any mention of AI** or of how the document was produced
- Secrets, tokens, credential file names, internal ticket links
- Personal data beyond what the purpose requires
- Document metadata: author/company/comments/tracked changes in `.docx`, producer/title in `.pdf` — set to the owner's values, remove comments and revision history

Scrub check before packaging:

```bash
grep -rniE '/Users/|/home/|/Volumes/|C:\\|localhost|\.test\b|127\.0\.0\.1|192\.168\.|10\.[0-9]+\.|ssh |\bAI\b|agent|generated' reports/{YYYY-MM-DD}-{purpose}/package/   # review every hit
```

Run it on the markdown sources and on text extracted from the final files (e.g. `pdftotext`, unzip `.docx` and grep `word/document.xml`). Also inspect `.docx` / `.pdf` properties and embedded images (screenshots of terminals, browser tabs, bookmarks).

## 4. Documents read by auditors

When the recipient or a later reader is an auditor (in Indonesia: BPK, Inspektorat, internal audit), apply the wording rules of [procurement/progress-reports.md](./procurement/progress-reports.md) Section 5. In short:
- every sentence must be true, evidenced, neutral and in scope;
- mention no document or activity whose evidence we do not hold;
- no speculation about the client's assets, and no blame;
- items the client must still confirm go to internal confirmation notes, not into the document;
- material facts are never erased. They go to the owner and to the client through the proper channel.

## 5. Quality gate

- [ ] Zero placeholders; names, titles, numbers verified (`README.md` Section 3.3)
- [ ] Audience table applied; summary first
- [ ] Hygiene scrub passed; metadata clean
- [ ] Audited recipient: Section 4 applied; every claim and named document has evidence we hold
- [ ] Every file opens correctly; PDFs checked page by page
- [ ] Owner approved before delivery
- [ ] Delivery logged; files now immutable (`README.md` Section 3.1)
