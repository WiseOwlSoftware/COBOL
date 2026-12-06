## Entry 4442 — 2026-12-05 21:58 PST — PB5456: the 2002 mint, the campaign imported and every new row open

The 2002 campaign of units of unnumbered text (slices 02u-01..02u-44) entered the 2002 manifest through
`import_dispositions.py`, and the 2002 catalog and its derived views were regenerated in one landing. No verdict was
made: the 1573 new rows are open. The 2023 and 1985 rule arrays are byte-identical to main's.

**Counts** (`inventory_view.py --summary --edition 2002`, `edition_status.py --edition 2002`, main then branch): rules
3298 (a lower bound) to 4871; clauses pending 89 to 0; units pending 1761 to 2; GAP 1008 to 2581; edition_status item 1
2858 to 2583; catalog prose holes 2240 to 1. The verdict line stays NOT COMPLETE.

**The import.** Two passes. Pass 1 disposed 1761 units (GR 754, SR 225, RV 206, AR 5, DOC 29, restates 398, not-a-rule
142, pending 2) and 89 blocks (86 rules, 3 not-rules). Pass 2 skipped 28 more units: the rows of three tables printed
inside numbered rules of newly admitted blocks, and a list tail now inside `2002-GR-14.6.4-L3.4`. One reader record (block
8.3.1.1.1, five lists) was restated from an `items` map to a `sublists` map.

**Root fixes the mint uncovered**, each with a self-test shown RED first:
- The importer refuses an `items` map on a block of more than one list. An entry no unit has leaves the manifest only
  by a `--skip` key (`clause_entries`).
- The ISO extraction gives a unit row its own page (an annex unit raised KeyError) and its unit designator as its
  citation (173 rows shared their clause's).
- `text_units` joins a paragraph to an unterminated unit only when it opens in lowercase (§2002:14.5.4 p2).
- `measure_sublist_levels.py` measures 2002.
- `audit_catalog_coverage.py` counts only numbered rows against a block's ordinals and reads the body as the units do.
- `cite.rule_book` places a unit row by its unit, not by a text search in catalog order. Before this, 113 rows were
  reported unanchored.

**Records.** The carved parent `2002-GR-8.8.1.3.1.3-3` was re-stamped through a split batch on an UPHELD recheck. 250
stored `§2002:<clause> item <n>` citations that now name numbered rules were rewritten to their designators: 209 by the
canonicalizer and 41 at the audit's named "right citation". The citation baseline shrank to 1749 entries. The 2002
lineage candidates and screen were regenerated, and 26 `pending.*` trigger judgments were withdrawn. Stored 2002 records
owed a lineage re-read rose from 151 to 329 (informational).

**Left open.** PB5456 stays open with two pending units. §2002:9.2.3 p3 restates rows this mint created. §2002:13.16.38.5
Table 12 row 4 normalizes to an empty string; that is filed as kb/Work PB6830. The 2002 rows themselves are owed verdicts.

**Verdicts.** `python scripts/gate.py --audits-only`: `=== GATE AUDITS: GREEN — the gate's 39 audit(s) (full lane, base
117ec363036c) in 284.3s ===`. The self-tests for import_dispositions, text_units, audit_catalog_coverage and
measure_margin_levels are GREEN, and `cite.py --self-test` and `extract_rule_catalog.py --self-test` PASS. Details are in
kb/Work PB5456 `2026-12-05-mint.md`.

