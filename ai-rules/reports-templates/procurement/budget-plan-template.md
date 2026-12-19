# Budget Plan Template (Rencana Anggaran Biaya / RAB)

> **Type:** TEMPLATE → output: `reports/procurement/{YYYY}-{package-slug}/package/budget-plan.{xlsx|docx|pdf}`
> Rules: [README.md](./README.md). Keep the calculation in one spreadsheet in `working/`; this layout is for the final document.

---

~~~~markdown
# Budget Plan (Rencana Anggaran Biaya)
## {Package name} — Fiscal year {YYYY}

| No | Component (Komponen) | Description | Qty | Unit (Satuan) | Unit price (Harga Satuan) | Amount (Jumlah) |
|---|---|---|---|---|---|---|
| A | **Personnel (Tenaga Ahli)** | | | | | |
| A.1 | {Role} | {…} | {n} | {person-month} | {0} | {qty × price} |
| B | **Infrastructure (Infrastruktur)** | | | | | |
| B.1 | {Server / hosting} | {spec} | {n} | {month} | {0} | {…} |
| C | **Other costs (Biaya Lain-lain)** | | | | | |
| C.1 | {Training} | {…} | {n} | {package} | {0} | {…} |
| | **Subtotal** | | | | | {sum} |
| | **{Tax name} {rate} %** | | | | | {subtotal × rate} |
| | **Grand total (Total)** | | | | | {…} |
| | **Rounded (Dibulatkan)** | | | | | {…} |

**In words (Terbilang):** {grand total in words}

{Place, date}
{Prepared by: name, title — verified}
~~~~

Checks: every amount recomputed; subtotal = sum of lines; tax rate verified; words match figures; totals equal those in KAK / HPS / quotation.
