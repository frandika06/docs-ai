# Receipt / Invoice Template (Kuitansi / Invoice)

> **Type:** TEMPLATE → output: `reports/procurement/{YYYY}-{package-slug}/package/{invoice|receipt}-{number}.{docx|pdf}`
> Rules: [README.md](./README.md). An invoice requests payment; a receipt acknowledges payment received. Issue a receipt only after payment is confirmed by the owner.

---

## Invoice

~~~~markdown
{Provider letterhead}

# INVOICE
No.: {invoice number}
Date: {YYYY-MM-DD}
Due date: {YYYY-MM-DD}

Bill to: {organisation, address, tax ID if required — verified}
Reference: {contract / work order no.}, {handover certificate no.}

| No | Description | Qty | Unit price | Amount |
|---|---|---|---|---|
| 1 | {Milestone / package} | {n} | {0} | {…} |
| | **Subtotal** | | | {…} |
| | **{Tax name} {rate} %** | | | {…} |
| | **Total due** | | | {…} |

**In words (Terbilang):** {total in words}

Payment to: {bank, account name — from the owner's official records, never guessed}

{Signatory name, title}
~~~~

## Receipt (Kuitansi)

~~~~markdown
# RECEIPT (KUITANSI)
No.: {receipt number}

Received from (Sudah terima dari): {payer organisation}
Amount (Uang sejumlah): {amount in words}
For payment of (Untuk pembayaran): {description, contract/invoice reference}

Amount: {figure}

{Place, date}
{Recipient signature, name}   {stamp duty if required by regulation}
~~~~

Checks: amounts equal the quotation/contract and handover certificate; words match figures; tax treatment verified; numbering follows the issuer's sequence.
