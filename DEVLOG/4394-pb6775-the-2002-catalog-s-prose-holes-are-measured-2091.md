## Entry 4394 — 2026-12-05 00:04 PST — PB6775: the 2002 catalog's prose holes are measured (2091)

Step 1 of the owner's 2002 plan ("measure first") needed a prose-hole count for 2002. `catalog_prose_holes.py` read only
the 1985 walk, so `edition_status.py --edition 2002` printed `catalog prose holes: not measured`. The tool now has one
per-edition table, `READERS`. 1985 keeps `rule_catalog_1985.parse`'s walk. 2002 reads the clauses of
`citation.iso_regions` through the new `extract_rule_catalog.iso_body`, which `iso_units` now uses too, and takes
`iso_units` as its units. The row test, the covers on UPHELD records, the floor and the lead are one code. Each counted
paragraph says why it is counted. `--classes` counts every excluded paragraph and line by class. An informative NOTE is
never excluded.

1985 is byte-identical: the text, the JSON and a 310-hole oracle with no dispositions each compare equal before and
after. `extract_rule_catalog.py --check` exits 0 for 1985, 2002 and 2023.

2002 measures 2,091 uncovered printed paragraphs out of 7,166: 1,520 in pending units, 570 in the lists of pending
blocks and 1 in no unit (§2002:9.2.7's NOTE after a table). 5,075 are covered by a row, and the deontic floor is 333
sentences. The analysis and what the catalog campaign must cover are in kb/Work PB6775's addendum.

