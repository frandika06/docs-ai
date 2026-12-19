# Scope {A/B/C} Report — {Scope Name}

> **Type:** TEMPLATE → output: `reports/maintenance/{YYYY}/scope-{a|b|c}-{slug}.md`
> One report per scope, written when the scope is completed (or at the end of a reporting period with status "In progress"). Follow the writing rules in `ai-rules/deployment/maintenance/README.md` Section 6.

## Metadata

| Item | Value |
|---|---|
| Scope code / name | {A} — {Production backup} |
| Execution date(s) | {YYYY-MM-DD} |
| Reporting period | {month}–{month} {YYYY} |
| Reference | `scope-of-work.md` §3, scope {A} |
| Status | Not started · In progress · Done · Carried over |
| Responsible | {technical team} |

## 1. Description

- **Background:** {why this scope is needed}
- **Scope items:** {bullets}
- **Target outcome:** {bullets}

## 2. Objectives and benefits

| Type | Description |
|---|---|
| Technical | {…} |
| Operational | {…} |
| Strategic | {…} |

## 3. Execution

1. **{Step}** — {what and why}
   ```bash
   {command — no secrets, no IPs}
   ```
2. **{Step}** — {…}

Verification method: {how each step was confirmed}

## 4. Technical snapshot (required)

| Item | Before | After |
|---|---|---|
| {e.g. PHP version} | {8.1.x} | {8.3.x} |
| {e.g. service status} | {…} | {…} |

```
{relevant command output, trimmed}
```

## 5. Diagram (required)

<!-- Diagram: {title} -->
<!-- ![{title}](assets/{NN}-{slug}.png) -->

## 6. Verification

| # | Check | Result | Notes |
|---|---|---|---|
| 1 | {…} | ✅ / ❌ | |
| 2 | {…} | ✅ / ❌ | |

## 7. Risks and mitigation

| Risk | Impact | Mitigation | Status |
|---|---|---|---|
| {…} | {…} | {…} | resolved / occurred |

## 8. Rollback plan

1. {step}
2. {step}

## 9. Evidence

- Task reports: `reports/task/{YYYY-MM}/{file}.md`
- Screenshots: `assets/{file}.png`
- Checksums / logs:
```
{output}
```
