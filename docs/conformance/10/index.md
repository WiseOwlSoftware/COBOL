---
heading: "## 10. ISO/IEC 1989:2002 Annex B.1 — implementor-defined language element register at `--std 2002` (§2002:B.1)"
columns: ["B.1 item", "Element", "Shares", "Our determination at --std 2002", "Pinned by"]
---
At `--std 2002` WiseOwl COBOL compiles the language of ISO/IEC 1989:2002, and Annex B.1 of that edition lists the
language elements that "depend on implementor definition to complete the specification of the elements" (§2002:B.1).
This section is the register of WiseOwl COBOL's determination of each of them. Section 7 is the 2023 Annex A.1
register; an edition's annex numbers its own items, so the 2002 items stand here, each checked against the 2002 catalog.

⚙ **THE ROW KEY IS THE 2002 INVENTORY RULE-ID.** Each row's first cell is `2002-DOC-B.1-<n>`, the rule-id of the
traceability-inventory row for B.1 item *n*, whose anchor `docs/CONFORMANCE.md#2002-DOC-B.1-<n>` is computed from that
rule-id (`tests/version-matrix/inventory-schema.json`, `kinds.DOC.anchor-template`), so a determination filed here is
the one its inventory row names. One row per item: the key is the row's anchor, so a second row of an item would anchor
nothing.

⚙ **A SHARED DETERMINATION NAMES ITS SECTION 7 ROW.** Most 2002 items are the same implementor-defined element as an
item of the 2023 Annex A.1, and WiseOwl COBOL answers them the same way at `--std 2002`. Such a row names in its
`Shares` cell the section 7 row (or rows) whose determination it shares, and its determination says so; the 2002
item's words are those of the A.1 item apart from its cross-reference unless the row says how they differ, and a
sentence after the first says what the 2002 edition adds or narrows. A part of a shared determination that speaks of a
language element ISO/IEC 1989:2002 does not have does not arise at `--std 2002`. A row with `—` in `Shares` carries a
determination of its own, derived from the 2002 text and the compiler's behaviour at `--std 2002`.

⚙ The Element cell opens with the 2002 catalog's subject of the item, cites the item, and repeats the item's own
cross-reference, the clause the item points at. `python scripts/doc_audits.py --check` (the conformance register checks,
`scripts/docchecks/register.py`) holds every row to the 2002 catalog and to section 7: the key is a B.1 item, the Element
cell opens with its subject and cites it, and a `Shares` cell names only rows section 7 carries.

The 2002 items not here: an item whose facility WiseOwl COBOL does not implement carries DOCUMENTED-NON-SUPPORT in the
traceability inventory and needs no determination; item 143 (whether the range of the native intermediate data item is
checked) waits for a reading of §2002:14.6.4, whose 2002 text names no exception condition for a checked native
intermediate where 2023 names EC-SIZE-OVERFLOW and EC-SIZE-UNDERFLOW; and item 181 (the action after a USE procedure
for a fatal exception condition) waits for the adjudication kb/Work PB5727 holds.
