# Monthly Report Template (Markdown Draft)

> **Type:** TEMPLATE → output: `reports/monthly/YYYY-MM/YYYY-MM-monthly-report.md`
> Rules: [monthly-report-rules.md](./monthly-report-rules.md). The section order SHOULD follow the owner's official template when one exists; this is the default.

---

~~~~markdown
<!--
internal notes (removed in conversion):
sources: reports/task/{YYYY-MM}/, dev-docs/ai/commit-logs/, planning/requests-log.md
period assignment instructions from owner: {none | date + instruction + original dates}
-->

# {Report title, e.g. Monthly Progress Report — {System Name}}

**Period:** {1 Month YYYY – last day Month YYYY}
**Prepared by:** {name / role}
**Prepared for:** {recipient / institution}
**Contract / reference no.:** {number, verified}

## 1. Summary

{Three to six sentences: what was achieved, overall status, main issues, next month focus.}

| Indicator | Value |
|---|---|
| Tasks completed | {n} |
| Tasks in progress | {n} |
| Releases to production | {n} ({versions}) |
| Availability (if monitored) | {99.9 %, source} |

## 2. Activities

| No | Date | Activity | Category | Module | Status | Evidence |
|---|---|---|---|---|---|---|
| 1 | {YYYY-MM-DD} | {plain-language description} | {Feature} | {module} | {Done} | {Fig. 1} |

## 3. Details and evidence

### 3.1 {Activity title}

{Short explanation for the reader: what changed and the benefit.}

![{alt text}](assets/fig-01-{slug}.png)

*Figure 1. {What the screenshot shows}*

## 4. Issues and follow-up

| No | Issue | Impact | Action | Owner | Target date |
|---|---|---|---|---|---|

## 5. Plan for next period

1. {Planned item}

## 6. Approval

{Signature block per the owner's template.}
~~~~
