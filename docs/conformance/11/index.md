---
heading: "## 11. ISO/IEC 1989:2002 Annex B.3 — processor-dependent language element register at `--std 2002` (§2002:B.3)"
columns: ["B.3 item", "Element", "Shares", "Our disposition at --std 2002", "Pinned by"]
---
Annex B.3 of ISO/IEC 1989:2002 lists "the COBOL language elements within this International Standard that depend on
specific devices or on a specific processor capability, functionality, or architecture" (§2002:B.3). This section is the
register of WiseOwl COBOL's disposition of each of them at `--std 2002`, as section 2 is of the 2023 Annex A.3 and
section 10 of the 2002 Annex B.1, and it is built the same way as section 10: the row key is the 2002 inventory rule-id
`2002-DOC-B.3-<n>`, whose anchor `docs/CONFORMANCE.md#2002-DOC-B.3-<n>` the inventory computes from it, one row per item.

⚙ **A SHARED DISPOSITION NAMES ITS SECTION 2 ROW.** Most B.3 items are the same processor-dependent element as an item
of the 2023 Annex A.3. Such a row names in its `Shares` cell the section 2 row key (`15`, or a range such as `28–30`)
whose disposition it shares, and the 2002 item's words are those of the A.3 item unless the row says how they differ. A
part of a shared disposition that speaks of a language element ISO/IEC 1989:2002 does not have does not arise at
`--std 2002`. A row with `—` in `Shares` carries a disposition of its own: **Claimed**, **Not claimed** or **N/A**, as
section 2 uses them.

⚙ A B.3 item prints no header, so the Element cell is the item's citation and its own words (and the 2002 catalog's
subject of a B.3 row is `?`, the catalog extractor's mark for an annex clause whose heading it does not record).
`python scripts/doc_audits.py --check` (`scripts/docchecks/register.py`) holds every row to the 2002 catalog and to
section 2: the key is a B.3 item, the Element cell cites it, and a `Shares` cell names only rows section 2 carries.

Items 7 and 8 of the list are not rows here: the 2002 catalog files them as general rules (`2002-GR-B.3-7`, positioning
the DISPLAY statement ignores, and `2002-GR-B.3-8`, the ISO/IEC 14651 elements whose syntax the implementor is required
to accept), because each states a requirement rather than a dependence. Section 2's rows 24 and 25 dispose of the same
elements in 2023.
