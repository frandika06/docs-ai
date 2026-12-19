# migration/ — Migrating Existing Documentation

> **Type:** GUIDE (read-only)
> **Read when:** a project already has documentation in another shape (docs/ folders, wikis, exported pages, scattered .md, docs inside a code repo, an older version of this rulebook's layout) and the owner wants it restructured.

This is about **documents**, not code. Code rebuilds use `revamp-templates/`.

| | Docs migration | Revamp |
|---|---|---|
| Migrates | documents | code and data |
| Old material | existing docs (read-only) | `old_apps/` (read-only) |
| Output | `planning/`, `dev-docs/`, `prod-docs/`, `reports/` | new code + `revamp/` |
| Application code | untouched (except removing moved docs, with approval) | rewritten |

## 1. Files

| File | Type | Output |
|---|---|---|
| [_DOCS_MAPPING_TEMPLATE.md](./_DOCS_MAPPING_TEMPLATE.md) | GUIDE | — (mapping rules) |
| [_OLD_DOCS_AUDIT_TEMPLATE.md](./_OLD_DOCS_AUDIT_TEMPLATE.md) | TEMPLATE | `dev-docs/ai/DOCS_MIGRATION_REPORT.md` |

## 2. Procedure

### Step 1 — Inventory

List every documentation source in the project root and inside code folders:

```bash
find . -type f \( -name "*.md" -o -name "*.txt" -o -name "*.docx" -o -name "*.pdf" \) \
  -not -path "*/node_modules/*" -not -path "*/vendor/*" -not -path "*/.git/*" \
  -not -path "./backup/*" -not -path "./ai-rules/*" -not -path "./referensi-data/*"
```

Also ask the owner about docs outside the folder (wiki, shared drive, chat exports). Record each source in the report (Section 2).

### Step 2 — Backup

Before changing anything, copy every source, preserving paths:

```bash
mkdir -p backup/old-docs/{YYYY-MM-DD}
rsync -a --relative {path1} {path2} backup/old-docs/{YYYY-MM-DD}/
```

Old docs are read-only from now on. Record the backup path and file count.

### Step 3 — Map

Read each source and assign its content to target files using `_DOCS_MAPPING_TEMPLATE.md`. Map by content, not by file name. One source may feed several targets.

### Step 4 — Migrate

For each target: read its template in `ai-rules/`, fill it with the extracted content, rewrite in `LANGUAGE`, and verify facts against the code (code wins; note discrepancies). Create `START_HERE.md`, `PROJECT_CONFIG.md`, `STANDING_RULES.md` and `PROJECT_CONTEXT.md` first.

Special cases:
- **Docs inside a code repo** (e.g. `{apps}/docs/`): migrate them to the root folders. Removing them from the repo is a code change: propose it, and commit only with the owner's approval.
- **Credentials found in old docs**: never copy values. Move them to `prod-docs/credentials/` (docs) or `.env` (code) as the owner instructs; in outputs refer by name. Report the finding; recommend rotation if they were ever committed.
- **Personal data**: do not carry it into outputs unless required and permitted.
- **Owner rules found in old docs** ("always…", "never…"): propose them as `STANDING_RULES.md` entries.

### Step 5 — Report

Complete `dev-docs/ai/DOCS_MIGRATION_REPORT.md`: inventory, mapping, status per target, gaps, orphan content, numbered questions for the owner. Mark uncertain content in outputs with `NEEDS CLARIFICATION: {question}`.

## 3. Rules

- Old docs are read-only; nothing is deleted. Removing originals happens only after the owner reviews the result and says so.
- No new documentation inside code folders (only the repo `README.md` and `{apps}/deploy/`).
- Do not invent missing information. Leave a `NEEDS CLARIFICATION` marker and ask.
- Content that does not fit any target is listed as orphan content with a suggestion, not dropped.
