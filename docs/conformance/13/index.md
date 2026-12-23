---
heading: "## 13. ISO/IEC 1989:2014 Annex A.3 — processor-dependent language element register at `--std 2014` (§2014:A.3)"
columns: ["A.3 item", "Element", "Shares", "Our disposition at --std 2014", "Pinned by"]
---
Annex A.3 of ISO/IEC 1989:2014 lists the language elements that depend on specific devices or on a specific processor capability.
This section is the register of WiseOwl COBOL's disposition of each of them at `--std 2014`, as section 2 is of the 2023 Annex A.3
and section 11 of the 2002 Annex B.3.

⚙ **THE ROW KEY IS THE 2014 INVENTORY RULE-ID.** Each row's first cell is the rule-id of the traceability-inventory row
for the item, whose anchor `docs/CONFORMANCE.md#<rule-id>` is computed from it (`tests/version-matrix/inventory-schema.json`,
`kinds.DOC.anchor-template`). One row per item.

⚙ **A SHARED DISPOSITION NAMES ITS SECTION 2 ROW** (`15`, or a range such as `28–30`), and says how the 2014 item differs where it
does. A row with `—` in `Shares` carries a disposition of its own: **Claimed**, **Not claimed** or **N/A**, as section 2 uses them.

⚙ `python scripts/doc_audits.py --check` (`scripts/docchecks/register.py`) holds every row to the 2014 catalog and to section
2: the key is an item of the annex, the Element cell cites it, and a `Shares` cell names only rows section 2 carries.
