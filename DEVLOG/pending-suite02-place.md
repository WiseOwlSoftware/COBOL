## The 1985 tests that stand unchanged at 2002 are placed there, and a 2002 row is credited by the test of the rule it continues

The 2002 rows term (`obligations.py --edition 2002`) credited a row only from a test that named the row's own 2002 id, so
the 1985 suite, which names 1985 rules, credited none. PB7209 had classed 1095 of 2962 tests accepted at 85 as `unchanged`
across the 85|2002 edge; none was accepted at 2002.

Three pieces, one mechanism each. `lineage.continued_by` is the one continuation rule: a 2002 row continues the 1985 rules
whose chained (KEPT) record names the same rule of the next linked edition as the row's own chained record (the records
bridge over 2002, DESIGN-spec-conformance-review.md section 10.2). Of the 4872 2002 rows, 706 carry a chained record and 245 of
those meet a chained 1985 rule; the other 4166 have no change record yet, so they continue nothing and wait for the 1985 to
2002 adjudication. `obligations.classify` takes that map (`continues`): a test of such a 1985 rule that accepts at 2002 names
the row too, less each 1985 rule the 85|2002 register records a variant of (`obligations.continuation`). `Inputs.band` reads
`lineage.spanned` for a chained 1985 rule, so a test of it may accept at 2002 (the band rule of DESIGN-spec-conformance-review.md section 10.2: "a bridged one through
2002 and 2014 as well"). `placement.py --place` writes `accept: [85, 2002]` for each `unchanged` test, through
`inventory_schema.spell_placement`.

The re-probe: `placement.py --place` wrote 989 tests. `generate.py --check` then refused 856 on stale status readings (the
header is part of a reading's digest) and 108 on a missing 2002 verdict. Each of the 108, and each of 12 more the harness
run at 2002 failed (PASS 926, FAIL 12 of 938), is a 2002 rule the 85|2002 register does not record, not a WiseOwl fault; the
compiler cites the 2002 text: a removed clause the test's program uses (LABEL RECORDS, DATA RECORDS, a section's segment
number, SEGMENT-LIMIT, USE FOR DEBUGGING and WITH DEBUGGING MODE: §2002:F.1 item 1), a word 2002 reserves (EC), a contained
program's input-output statement on a containing program's file without a GLOBAL file description (§2002:F.1 item 5, §2002:14.8.47.2
SR20), a record of a sort-merge file in an input-output statement (§2002:13.3.5.2 SR4), an index data item in a CONTROL clause
(§2002:13.16.58.2 SR9), NULL, the zero-length item and NEXT GROUP rules, and six tests whose status 44 goes on past a critical
status at 2002 only. The 197 placed tests no suite holds (`portable` unverified) were run at 2002 by hand (compile and compare with the
`.out`): 66 differed or did not translate, and the 90 with no `rules` (`_unassigned/`) have nothing that proves them unchanged. All
242 placements were withdrawn, the tests left at 85 alone. The 10 placed tests of `wiseowl/cases/` were withdrawn too: no run
judges that tree. 747 tests stay placed; the harness run at 2002 over the suite: PASS 926, FAIL 0, NO VERDICT 0, so
`measurements.py record` has no failure to write and none is recorded.

Re-recorded, each because the header of a placed test is in its digest: `wiseowl/status-reads/85` and `/2002`
(`status_reads.py --record`), `wiseowl/points/` at both editions (`coverage.py --edition 85 --record`, `--edition 2002 --record`; the latter
exits 1 for the owed points no legal program earns, 2166 now, 2176 before).

The status lines. Before: `=== SUITE 2002: INCOMPLETE — rows 4775 · points 2394 · NIST n/a · awaiting n/a · second compiler 652 · wiseowl failures 0 (unclassified 0) · transcription 0 ===`.
After: `=== SUITE 2002: INCOMPLETE — rows 4623 · points 2365 · NIST n/a · awaiting n/a · second compiler 652 · wiseowl failures 0 (unclassified 0) · transcription 0 ===`.
The 85 line reads rows 0 · points 0 · NIST 0 · awaiting 1 · second compiler 0 · wiseowl failures 0, as before. The rows term
fell by 152: `suite` 33 to 185, `header-omits` 448 to 411, `shared-test` 296 to 197, `no-test` 2841 to 2821. The second-compiler term does
not move, because its population is the tests that name a row of the 2002 catalog and a credited 1985 test names none; GnuCOBOL
was not run.

Self-review. Architecture: the continuation rule lives in `lineage.py` beside `chain_bands`, the credit in `classify`, the
writer in `placement.py`; no second copy of a band or a variant. Full code: `continuation` reads the register's `by_rule()`, so a
variant on a 1985 rule stops the credit at the rule, not at the test. Duplication: none; `placed` and `with_accept` are the
only header writer, and refuse a wrapped `accept`. Performance: `continued_by` is one pass over each catalog.

Tests: `lineage.py --self-test` PASS (the continuation rule), `harness/selftests/obligations` case 14, `harness/selftests/placement`
case 08, `generate.py --self-test` ALL GREEN, `generate.py --check` GREEN (12285 tests), `coverage.py --check` CURRENT at 85 and 2002,
`audit_variants.py --check` GREEN (167 items), `crosswalk.py --check` GREEN, `work.py check` OK.
