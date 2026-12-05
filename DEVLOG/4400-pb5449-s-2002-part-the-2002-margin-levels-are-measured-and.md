## Entry 4400 — 2026-12-05 02:01 PST — PB5449's 2002 part: the 2002 margin levels are measured, and PB5456 is unblocked

The owner's 2002 plan is measure first, complete the catalog, pilot, then scale. Completing the catalog is PB5456,
which waited on PB5449's 2002 part. That part was item 3: the printed level of every paragraph after a numbered rule,
measured on the 2002 PDF. The ISO reader had no way to find those paragraphs yet.

The ISO rule scan now keeps each rule's lines. The code that reads a rule block's paragraphs (its lead-ins, its
paragraphs after a rule and their keys, and the `p<n>` numbering of margin paragraphs) moved from the 1985 reader into
`text_units`, and both readers call it. `IsoEdition.margins_measured` switches the measurement on per edition. It is
on for 2002 and off for 2023. `measure_margin_levels.py` reads the 2002 PDF's text layer. The 2002 PDF is typeset, so
its margin comes from the layout: the left edge of the `1)` labels, 56.7 pt on even pages and 73.7 pt on odd ones.
Each page's own leftmost edge would not do. Page 339 prints §2002:13.16.38.3 GR13's symbol paragraphs with no line at
the margin, and page 222 prints a table legend to the left of it. Measured that way, 32 of the 40 candidates came out
wrongly at level 0.

Of the 40 2002 paragraphs after a rule, 5 print at the margin (§2002:8.8.1.3.1.3 p2 and §2002:15.2 p3 to p6), 34 are
deeper, and 1 was read on page 221 as continuing its rule. The 5 are now pending units. 2002's pending units went from
1,766 to 1,771, and its `rules` array is byte-identical. The 2023 and 1985 catalogs and manifests regenerate
byte-identical. 2023's reader exists (445 paragraphs after a rule) but is not measured yet. The 2002 prose holes stay at
2,091.

A 2002 unit's `candidate` (the 2023 unit with the same words, and its disposition) is now derived at dispatch with
`extract_rule_catalog.py --edition 2002 --unit-candidates` and is never stored. Of 1,772 units, 1,040 have one, and 5 of those are decided.
The ISO carve of a decided margin paragraph belongs to the edition's mint, and until the carve exists such a decision is
refused. Decisions: kb/Work PB6779. PB5449 narrows to 2023, and PB5456 is blocked by nothing.


The first landing left the merge queue on the Linux inert watch (run 47507612460, shard 6/16). RepoDrift's
`ArchReviewFleetDriftTests` runs `r2_collect.py --self-test`, which checks 2023 citations through `cite.check`. Its units
now come from `iso_reading`, and that reading applied the standing lists, so the test opened
`docs/rearchitecture/spec-element-standing-2023.json`, a path the inert lane classes as read by no test. The units need no
row `status`, so `extract` takes `standings` and `iso_reading` passes False: no list is read and no standing line is reported.
A CPython audit-hook trace of the self-test shows the cause and the fix. With the lists forced on, it opens that file; as
built, it opens no watched path, and both runs print `=== R2 COLLECT SELF-TEST: PASS ===`. The local gate could not see
this, because the inert watch runs only on Linux CI (kb/Work PB6786, filed).
