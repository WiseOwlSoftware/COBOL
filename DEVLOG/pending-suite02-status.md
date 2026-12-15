## The 2002 suite has a status line: rows, points, NIST n/a, second compiler, WiseOwl failures, transcription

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
