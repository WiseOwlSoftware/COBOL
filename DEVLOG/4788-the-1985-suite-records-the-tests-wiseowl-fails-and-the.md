## Entry 4788 — 2026-12-15 04:28 PST — The 1985 suite records the tests WiseOwl fails and the points measure carries one it cannot parse; The 1985 suite writes the Communication and Debug format alternatives its points owed

### The 1985 suite records the tests WiseOwl fails and the points measure carries one it cannot parse

PB7194 orders the 1985 suite written in full first, every failure triaged and each wrong test rewritten, and the compiler fixed only
then, in groups. The harness could not hold a test WiseOwl fails: nothing recorded it, and `coverage.py` raised on a test WiseOwl did
not parse. PB7195 builds both.

**The record.** `measurements.py` gained a failures-only compiler, `wiseowl`. `measurements/wiseowl/<edition>/<test id>.json` holds
`{verdict, bucket, cause[, note]}` for each test WiseOwl FAILs or has NO VERDICT on, and no file for a test it passes; there is no
`record.json`. WiseOwl is judged against each test's own expectation: a positive test fails as `refused-legal:` (the first
diagnostic), `output-differs:`, `abend:`, `hang:` or `runaway:`; a flagged (negative) test, whose correct result is the diagnostic,
fails only as `accepted-must-reject:`. The cause is `unclassified` (what `record` writes), `test-defect` or `wiseowl-defect` with its
kb/Work note. `record --compiler wiseowl` writes failing tests from a real run, removes the file of a passing test, keeps the
others; `verify` compares a run with the files and names every disagreement (the one check that sees a failure no file shows).
`generate.py --check` refuses a file on a cleared test and reports a file on a test of no `cases/`
accepted or flagged at the edition as stale. Clearing is unchanged.

**The points.** `coverage.measure` raises on an accepted test that did not parse unless WiseOwl's failure record holds that test with
a translation bucket; such a test credits no points, `--record` writes no points file for it, and `unmet` accepts its missing file.
Any other unparsed test still raises naming it.

**The status line** prints `wiseowl failures N (unclassified M)` and stays INCOMPLETE while any failure is recorded.

**Starting count.** A run of all 2,894 tests of `cases/` accepted or flagged at 85 (2,886 accepted, 8 flagged) gave PASS 2,894:
WiseOwl fails none, so no file is written. The 85 line before: `rows 0 · points 326 · NIST 0 · awaiting 1 · second compiler 0 ·
transcription 0`; after: the same with `wiseowl failures 0 (unclassified 0)`.

**Docs.** DESIGN-conformance-suite.md §3.4 (an unparsed test credits nothing), §3.5 (a test is written once and placed at every
edition where it holds), §5 (the record) and §8 (the owner's order: write, triage and rewrite, fix in groups, the 2002 suite
concurrently with the fixes).

Self-tests: measurements (cases 10 to 14), coverage (29, 30) and suite_status (8) green; `generate.py --check`, `coverage.py --edition 85
--check` and `crosswalk.py --check` green.

### The 1985 suite writes the Communication and Debug format alternatives its points owed

`suite_slices.py PB7035` owed 128 coverage points: 118 in the Communication description entry's three formats
(§1985:XIV.2.2.2), 5 in SEND format 2 and 5 in USE FOR DEBUGGING. Four new tests credit 50 of them (points 128 to 78; the
85 suite's total 326 to 276).

The CD tests are written in the printed order the matcher reads, which is also the order the standard prints. Format 2's
optional words (FOR, IS, SYMBOLIC, TIMES) and its five bracketed clauses are each left out in a CD with no record
following; a CD followed by a level 01 record is not credited, since the points matcher drops trailing entries for a file
description and not for a communication description entry, so each credited CD stands alone and the record layouts of
GR2, GR16 and GR24 are read back through other CDs of the program. Formats 1 and 3 are written with the second option, the
series of data-names (FOR INITIAL, FOR, neither), and with clauses and records; the series items' implicit descriptions are
shown by what a MOVE keeps of a value too long for them. The debugging test writes the optional words REFERENCES and OF of
`[ALL REFERENCES OF] identifier-1` in all four combinations and the bare identifier, and shows GR5 (every referencing
statement) against GR6 (a statement that changes the item).

The 78 points left are written by no legal program, because the catalog's trees read three figures out of order:
formats 1 and 3 hold the series of data-names as required and after the clauses it replaces (so a clause's `written`
event needs clauses and series together), format 2 puts INDEXED BY before TABLE OCCURS (the figure prints it on the line
below, which the column reading made a sequence), and SEND format 2 holds `WITH identifier-2` and `WITH ESI` as one
sequence (a level-2 box read as a group). `reachable.py` derives the witness of each from the tree alone and so cannot see
that it is no COBOL. Regenerating the catalog changes its digest and so every test's record; that is the operator's.

All four tests pass in WiseOwl (process and in-process, partitions 11 to 14: 1032 passed). GnuCOBOL 3.2.0 refuses them at the
Communication Section (`gnucobol-nonconformance`, §1985:XIV.2.2.3 SR1). Re-recorded: `conformance-suite/wiseowl/points/` for
the four tests only.

