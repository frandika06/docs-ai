# Quotation Template (Surat Penawaran Harga)

> **Type:** TEMPLATE → output: `reports/procurement/{YYYY}-{package-slug}/package/quotation.{docx|pdf}`
> Rules: [README.md](./README.md). Issued by the provider on its letterhead.

---

~~~~markdown
{Provider letterhead}

No.: {document number}
Date: {YYYY-MM-DD}
Subject: Quotation (Penawaran Harga) — {package name}

To: {recipient title, organisation, address — verified}

{Opening: reference to the request / terms of reference, with its number and date.}

| No | Item | Description | Qty | Unit | Unit price | Amount |
|---|---|---|---|---|---|---|
| 1 | {Item} | {scope summary} | {n} | {unit} | {0} | {qty × price} |
| | **Subtotal** | | | | | {sum} |
| | **{Tax name} {rate} %** | | | | | {…} |
| | **Total** | | | | | {…} |

**In words (Terbilang):** {total in words}

Terms (Ketentuan):
1. Validity (Masa berlaku penawaran): {N} days from the date of this letter.
2. Delivery time (Jangka waktu pelaksanaan): {N} calendar days.
3. Payment terms (Cara pembayaran): {e.g. by milestone / after handover}.
4. Warranty (Masa garansi/pemeliharaan): {N} months.
5. Prices {include / exclude} {tax name}.

{Closing}

{Provider name}
{Signatory name, title}
~~~~
