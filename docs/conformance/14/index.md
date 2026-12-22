---
heading: "## 14. ISO/IEC 1989:2014 Annex A.4 — optional language element register at `--std 2014` (§2014:A.4)"
columns: ["A.4 item", "Element", "Shares", "Our disposition at --std 2014", "Pinned by"]
---
"An implementor's user documentation shall identify optional language elements for which support is claimed" (§2014:A.4 p3). This
section identifies them for `--std 2014`, one row per item of the lists §2014:A.4.1 to §2014:A.4.13, as section 5 does by module for
2023. The two editions number their modules differently (screen handling is §2014:A.4.1 and §2023:A.4.2).

⚙ **THE ROW KEY IS THE 2014 INVENTORY RULE-ID.** Each row's first cell is the rule-id of the traceability-inventory row
for the item, whose anchor `docs/CONFORMANCE.md#<rule-id>` is computed from it (`tests/version-matrix/inventory-schema.json`,
`kinds.DOC.anchor-template`). One row per item.

⚙ **A SHARED DISPOSITION NAMES ITS SECTION 5 ROW** (`A.4.<n>`, the 2023 module), and says how the 2014 item differs where it does. A
row with `—` in `Shares` carries a disposition of its own: **Claimed** or **Not claimed**, as section 5 uses them. An item WiseOwl COBOL
declines carries DOCUMENTED-NON-SUPPORT in the traceability inventory on section 5's row for its module.

⚙ `python scripts/doc_audits.py --check` (`scripts/docchecks/register.py`) holds every row to the 2014 catalog and to section
5: the key is an item of the annex, the Element cell cites it, and a `Shares` cell names only rows section 5 carries.
