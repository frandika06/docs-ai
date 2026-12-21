# Progress Reports and Operational Manual (Payment-Stage Documents)

> **Type:** RULE (read-only)
> **Read when:** the owner asks for an inception, interim or final report (Laporan Awal / Pertengahan / Akhir), an operational manual (Panduan Operasional), or any document that triggers a payment stage (termin) of an engagement.

Many public-sector and corporate engagements are paid in stages, each released against a report. The same document set comes back in every engagement, and the reader often includes an auditor (in Indonesia: BPK, Inspektorat) who reads it looking for findings. This file covers the structure, the numbers, the wording and the build checks for that set.

**The buyer's official template or regulation always wins** over this file (`README.md` in this folder).

## 1. Documents and output

| Document | Indonesian term | Typical payment stage* | Purpose |
|---|---|---|---|
| Inception report | Laporan Awal | e.g. 15 % | current state, design, plan, schedule, decisions needed from the client |
| Interim report | Laporan Pertengahan | e.g. 45 % | progress per component, work done, next steps |
| Final report | Laporan Akhir | e.g. 30 % | results, tests, release ready for production |
| Operational manual | Panduan Operasional | e.g. 10 % | how each role uses the system, SOPs |

\* Stages and percentages come from the proposal or terms of reference of the engagement, never from this table.

```
reports/procurement/
├── CONVENTIONS.md                        <- per-client constants (Section 8), shared by all engagements
└── {YYYY}-{package-slug}/
    ├── working/
    │   ├── {nn}-{document}.md            <- Markdown sources
    │   ├── client-confirmation-notes.md  <- Section 5.3 (never shipped)
    │   └── build/                        <- generator scripts, screenshots, intermediate files
    └── package/                          <- {nn}-{document}.docx + .pdf, identical content
```

## 2. Structure

1. Each document is delivered as **DOCX and PDF with identical content**.
2. Order: cover → table of contents → list of tables → list of figures (roman page numbers) → chapters (arabic page numbers) → back cover.
3. **No approval page, foreword, attachments section or fill-in markers**, unless the buyer's template requires them. The documents must be ready to send without anyone completing them.
   - Pages that need officials' names, ID numbers or signatures block direct delivery. If the template requires them, the owner supplies the names (`../README.md` Section 3.3).
   - Data the provider does not hold (contract number, officials' names) is written in general terms ("per the contract") or taken from the application. It is never left as a blank or a marker.
4. Chapters I–IV are shared by the three reports: introduction, methodology, system overview, work plan. From Chapter V:
   - Inception: decisions needed from the client, then closing.
   - Interim: progress, then closing.
   - Final: results and tests, then closing.
5. **Same identity in every document:**
   - the engagement title exactly as in the proposal sent to the client;
   - the component list with the proposal's names, in the same order and count.
6. **Scope is this engagement only.** Work on other modules goes to the confirmation notes as input for a future engagement.

## 3. Numbers

1. Progress is **measured, not chosen**. Derive each component's percentage from the plan: acceptance criteria met, tasks done (`dev-docs/ai/TASKS.md`), task reports. Record the calculation in `working/`.
2. **Interim:** a per-component table with an average row. Remaining work is phrased neutrally ("scheduled for the next stage").
3. **Measure the provider's work.** A component's percentage covers what the provider must deliver:
   - development;
   - internal testing, including UAT per role by the team;
   - documentation and the manual;
   - a release ready to install.

   Steps that need the client do not lower it. These include acceptance testing with real data, production installation on the client's server or after the client's permission, training on the client's schedule, and the handover certificate (BAST).
4. **Final:** every component at 100 % with a 100 % average row and no "not yet" rows. Write this when the provider's work is complete per point 3: acceptance criteria met and the release passes `ai-rules/testing/qa-gate.md`.
   - Client steps are described as the **handover stage**, without dates and without claiming they already happened ("the application is ready to be installed on the production server").
   - Open client decisions are written as what they are, e.g. "can be adjusted by the client through the settings menu, without program changes".
5. **If the provider's own work is not finished** (interim below the cumulative payment stage, final with provider work outstanding), stop and tell the owner with the figures. Never adjust a number to fit the stage. The owner decides: finish the work first, postpone the report, or settle a contract change with the client.

## 4. Time

1. Schedules, milestones and progress use **implementation weeks**, not calendar dates: "week 6". The work plan is a Gantt-style table with week columns grouped by month. The engagement length follows the contract.
2. Duration in Chapter I: "{n} weeks, {month} to {month} {year}, per contract".
3. Real events keep their true dates where a date is needed (date of a source document, release version date). `../README.md` Section 3.2 still applies: weeks are a presentation choice, not a way to move work between periods. Keep the week → date mapping in `working/`.

## 5. Wording for audited documents

Applies to every document in this file, and through `../external-package.md` Section 4 to any document read by an auditor.

### 5.1 Principle

Audit-safe means **true, evidenced, neutral and in scope**. It never means hidden or invented. Test each sentence with two questions:
- "Can this become an audit question?" If yes, can we answer it with a document we hold?
- "Is it true?" If not, delete it, whatever it costs the stage.

### 5.2 Rules

Keep material facts. Remove noise.

| Do not write | Write instead |
|---|---|
| Documents or activities without evidence: technical documentation, source-code handover, minutes, kick-off or workshop, review meetings, UAT minutes, training, printed copies, a support period | Mention them only when the evidence exists. Otherwise use neutral process wording, e.g. "coordinated with the division", "users learn the application through the operational manual". |
| A document name that differs from the delivered file | The exact title of the delivered document, e.g. SOP titles that match Chapter III of the manual. |
| Commentary comparing the proposal with the result ("the proposal says X, actually Y", "document X was not found") | The delivered form. A real deviation from the agreed scope is not erased: it goes to the owner and the confirmation notes, and is settled with the client through the proper channel (agreed change, addendum). |
| "To be confirmed by the client" notes inside the report | Nothing. The item goes to the confirmation notes (5.3). |
| Speculative or judgmental remarks about the client's assets or past state ("the old app has not been used since…", "very little data", "not compliant with…") | What the work needs: "needs updating to the current version", "needs completing per {regulation}". A real security or compliance problem goes to the owner and the client through the confirmation notes or a security report, not into the payment report. |
| Blame or blockers on the client ("waiting for permission", "data not yet received") | The neutral process step: "coordinated with the server administrator", "scheduled with the client". |
| A defect log or the word "finding" for bugs fixed during development | The final test run as it is: "142 tests, 142 passed, 0 failed", plus the coverage actually tested. Fixed development defects are normal work. Untested items are never presented as passed. |
| Corrections of the client's own issued documents (e.g. a wrong regulation reference in their template) | Nothing in the report. The owner tells the client directly. |
| Calendar dates in schedules | Weeks (Section 4). |

Personal data from production is not used in the provider's environment at all (`ai-rules/security/part-k-data-protection-privacy.md` Section 3). This is a working rule, not a wording rule. Screenshots and test figures come from a database with fictitious data, and the report may say "verified on {database engine and version}, same as the server".

### 5.3 Client confirmation notes

Everything taken out of a report that the client or the owner still needs goes to `working/client-confirmation-notes.md`. The file is never shipped.

```markdown
# Client Confirmation Notes — {engagement}

| No | Item | Context | What we need from the client | Status |
|---|---|---|---|---|

## Internal technical facts not written in the report
- {fact, source, date}
```

Tell the owner when the file has open items before a document is delivered.

## 6. Content per document

| Document | Content |
|---|---|
| Inception | Analysis of the current state, design, plan, schedule (weeks). Closes with **Decisions needed from the client** (No · Item · Current default · Decision needed). |
| Interim | Progress table (Section 3), work completed per component, screenshots captioned "may differ from the final version", a constraints-and-solutions table (only items already solved, each with its solution), next steps. |
| Final | Release version, "ready to be installed on the production server", 100 % table, automated and functional test tables, print/output conformity test when the system prints official documents, recommendations written as usage steps for the client, conclusion "all components completed". |
| Operational manual | **Ch. I:** what the system is, the flow, a role/access table, requirements, login (and 2FA), status meanings. **Ch. II:** numbered steps per role, with button labels exactly as in the app and each screenshot placed after the step it shows. **Ch. III:** SOPs as tables (No · Activity · Actor · Output), FAQ and contacts. The provider is listed as "application developer", with a support period only when the contract states one. |

SOP values the client has not set (day limits, frequencies, approval levels) are proposed as reasonable recommendations. Record them in the task report and in the confirmation notes so the client can confirm them.

## 7. Data, screenshots and format

1. Screenshots come only from a dedicated database with fictitious data, never from a development database that holds a production copy.
2. No personal names or national ID numbers in text or screenshots. Officials are referred to by position.
3. The cover uses the application's colour palette and must not look like another client's report.
4. Tables:
   - auto-width columns (minimum = longest word, maximum = longest cell);
   - small tables do not split across pages;
   - header rows repeat on each page.
5. Screenshots get a thin border. Callout boxes are used only for operational notes in the manual.
6. Shared facts (standard server specification, provider identity) come from `CONVENTIONS.md`, so every report to the same client says the same thing.

## 8. `reports/procurement/CONVENTIONS.md`

Created on the first engagement for a client and updated afterwards. Facts come from official documents (`referensi-data/`), never guesses.

```markdown
# Report Conventions — {client}

| Key | Value | Source |
|---|---|---|
| Provider name and legal form | | |
| Client institution / division | | |
| Activity officer role (e.g. PPTK) | | |
| Cover palette (hex) | | |
| Standard server specification | | |
| Document language | | |

## Decisions
- YYYY-MM-DD — {decision by the owner, e.g. "no approval page or foreword"}
```

## 9. Build and checks before delivery

1. **Build:**
   - write the sources in Markdown;
   - generate the DOCX with a script and convert it to PDF (e.g. LibreOffice);
   - run a second pass so the table-of-contents page numbers match.

   Never hand-edit the output DOCX. Fix the source and rebuild.
2. **Scan the PDF text** (`pdftotext`). Read every hit in context:
   ```bash
   T=package/{nn}-{document}.txt
   grep -nE '\{[^}]*\}|TODO|TBD|\[name\]' "$T"                      # fill-in markers
   grep -nE '\b[0-9]{16}\b' "$T"                                     # national ID numbers
   grep -niE 'approval page|lembar pengesahan|attached|terlampir' "$T"
   grep -niE '{audit-risk phrases from Section 5.2, in the document language}' "$T"
   ```
   For the final report also check for percentages below 100 % (other than payment stages), "not yet", and "waiting for the client".
3. **Re-read the whole text as the auditor:**
   - Every claim has evidence we hold.
   - Every number matches the calculation in `working/`.
   - Every document mentioned exists in the delivery.
4. **Visually check** the cover, the table of contents and every page with a table.
5. Run the hygiene scrub and quality gate of `../external-package.md`.
6. Record decisions in the task report and open questions in the confirmation notes. The owner approves before delivery. Log the delivery in `reports/delivery-log.md`.
