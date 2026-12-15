## Entry 4790 — 2026-12-15 09:38 PST — The 2002 suite has a status line: rows, points, NIST n/a, second compiler, WiseOwl failures, transcription; The 1985 tests that stand unchanged at 2002 are placed there, and a 2002 row is credited by the test of the rule it continues

### The 2002 suite has a status line: rows, points, NIST n/a, second compiler, WiseOwl failures, transcription

`suite_status.py --edition 2002` answered ERROR (2,441 tests accepted at 2002 had no points record, the points catalog and
`obligations.py` measured 1985 only, the crosswalk raised). It now measures each term at 2002 from the 2002 text (kb/Work PB7208):

    === SUITE 2002: INCOMPLETE — rows 4775 · points 2394 · NIST n/a · awaiting n/a · second compiler 652 · wiseowl failures 0 (unclassified 0) · transcription 0 ===

`--edition 85` is unchanged (rows 0 · points 0 · NIST 0 · awaiting 1 · second compiler 0 · wiseowl failures 0 · transcription 0).

**Rows.** `obligations.py` takes the edition on its command line and in its verdict line (`=== OBLIGATIONS 2002: 4775 of 4808 observable
rows lack a cleared test`: no-test 2841, accepted-uncleared 1057, header-omits 448, shared-test 296, refusal-only 124, wiseowl-tree-only 9,
non-support 64, suite 33). The witness kinds and §6.1's cuts were already one mechanism parameterised by edition.

**Points.** `points.py` builds the edition's catalog from its own transcription: the 2002 figures sit under `<clause> General format`, the
FMT row names that clause, and the figures are in the same house style the 1985 reader takes. `format-points-2002.json`: 293 rows, 445
formats, 4,870 points. The 2002 figures showed three faults of the reader, each fixed once and checked against the 1985 catalog, whose
digest is unchanged: (a) a stacked row that opens with a drawn brace on the margin (`╭ COLUMN ╮`) was read as a continuation of the row
above, merging the `LINE NUMBER` and `COLUMN NUMBER` alternatives of ACCEPT/DISPLAY screen AT and COMMON beside {INITIAL | RECURSIVE}
(`formats._alternatives`); (b) a pair of choice indicators inside a brace was nullable, which gave its alternative an `omit` point
no program earns (`points.nullable`, §2002:5.1.5.3: "When enclosed by braces, one or more of the alternatives contained within the
choice indicators shall be specified"); (c) two figures the drawing cannot take, 14.1.1 format 1 (PDF page 399, whose second bracket
group closes one `]` too many) and 12.2.5.1 (PDF page 213), are read from the printed page into `DECIDED_READINGS`.

`coverage.py` takes the edition through the catalog, the record and `frames_of`. A record file holds one record per edition (a test
accepted at two editions keeps both through a re-record). The 2002 rows need grammar frames: the 230 framed rows: those whose subject names a rule, the 80
function clauses and the 40 or so named in `FRAME_OVERRIDES`; the 63 rows (1,227 points: compilation group and directives, structure rows,
identifiers, literals, conditions, the file-control entry, the report group entry, A.2 messaging) that no frame carries yet are
`coverage.UNFRAMED`: they stay owed and the status line prints the count beside the points term. `coverage.py --edition 2002 --record`
credited the 2,441 tests accepted at 2002: 2,476 of 4,870 points credited, 2,394 owed (1,227 of them unframed). Its exit status is 1:
2,176 owed points have no witness program yet (`reachable.prove`: the shells and the unframed rows are the points wave's first work),
so no nightly step reads the 2002 record yet. Both editions' records were re-recorded because the reading digest covers the harness
sources this change edits; the 1985 credit did not move.

**The other terms.** NIST and awaiting are `n/a` at 2002 (`crosswalk.applies`): neither fails the line nor reads 0, and the line is
COMPLETE when every other term is zero. Transcription reads `TEXT-LAYER-DIFF-2002.json` (0). Second compiler reads
`measurements/gnucobol/2002` as it stands: 11 of 663 recorded. WiseOwl's failures: `run.py --compiler wiseowl --editions 2002 --suites
<the 2,442 tests of cases/ accepted or flagged at 2002>` gave PASS 2442, FAIL 0, NO VERDICT 0, so the starting count is 0; `measurements.py
record --compiler wiseowl --edition 2002` wrote no file and `verify` reports CURRENT.

Re-recorded files: every `conformance-suite/wiseowl/points/*.json` (2,900 tests at 85, 2,441 at 2002; the 1985 points unchanged, the
`reading` digest moved). Self-tests added: suite_status 10-12, points 13-16, coverage 36-38, obligations 13.

### The 1985 tests that stand unchanged at 2002 are placed there, and a 2002 row is credited by the test of the rule it continues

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

