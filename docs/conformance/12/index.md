---
heading: "## 12. ISO/IEC 1989:2014 Annex A.1 — implementor-defined language element register at `--std 2014` (§2014:A.1)"
columns: ["A.1 item", "Element", "Shares", "Our determination at --std 2014", "Pinned by"]
---
At `--std 2014` WiseOwl COBOL compiles the language of ISO/IEC 1989:2014, whose Annex A.1 lists the language elements that depend on
implementor definition. This section is the register of WiseOwl COBOL's determination of each of them. Section 7 is the 2023
Annex A.1 register and section 10 the 2002 Annex B.1 register; an edition's annex numbers its own items.

⚙ **THE ROW KEY IS THE 2014 INVENTORY RULE-ID.** Each row's first cell is the rule-id of the traceability-inventory row
for the item, whose anchor `docs/CONFORMANCE.md#<rule-id>` is computed from it (`tests/version-matrix/inventory-schema.json`,
`kinds.DOC.anchor-template`). One row per item.

⚙ **A SHARED DETERMINATION NAMES ITS SECTION 7 ROW.** Most items are the same implementor-defined element as an item of the 2023
Annex A.1, answered the same way at `--std 2014`. Such a row names in its `Shares` cell the section 7 row (or rows) whose
determination it shares, and says how the 2014 item differs where it does. A part of a shared determination that speaks of a
language element ISO/IEC 1989:2014 does not have does not arise at `--std 2014`. A row with `—` in `Shares` carries a determination
of its own, derived from the 2014 text and the compiler's behaviour at `--std 2014`.

⚙ **ITEM NUMBERS.** In a determination, "A.1 item *n* (§7)" is an item of the 2023 Annex A.1, answered in section 7; "A.1 item *n*" alone is an
item of the 2014 Annex A.1, answered in this section.

⚙ `python scripts/doc_audits.py --check` (`scripts/docchecks/register.py`) holds every row to the 2014 catalog and to section
7: the key is an item of the annex, the Element cell cites it and opens with its subject, and a `Shares` cell names only rows section 7 carries.
