# Owner's Estimate Template (Harga Perkiraan Sendiri / HPS)

> **Type:** TEMPLATE → output: `reports/procurement/{YYYY}-{package-slug}/package/owners-estimate.{xlsx|docx|pdf}`
> Rules: [README.md](./README.md). The owner's estimate belongs to the **buyer**. If the provider drafts it, label it "Draft for buyer review" and tell the owner.

---

~~~~markdown
# Owner's Estimate (Harga Perkiraan Sendiri)
## {Package name} — Fiscal year {YYYY}

**Prepared by:** {buyer unit}
**Basis of estimate (Dasar Penyusunan):** {e.g. market survey of N providers, previous contract prices, published standard rates — list sources with dates}

| No | Item | Qty | Unit | Unit price | Amount | Price source |
|---|---|---|---|---|---|---|
| 1 | {Item} | {n} | {unit} | {0} | {qty × price} | {source ref} |
| | **Subtotal** | | | | {sum} | |
| | **{Tax name} {rate} %** | | | | {…} | |
| | **Total** | | | | {…} | |

**In words (Terbilang):** {total in words}

{Place, date}
{Approved by: name, title — verified}
~~~~

Checks: each unit price has a dated source; totals recomputed; total consistent with the budget plan ceiling.
