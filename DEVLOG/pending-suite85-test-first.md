## The 1985 suite records the tests WiseOwl fails and the points measure carries one it cannot parse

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
`generate.py --check` refuses a file on a cleared test or a defect naming no note, and reports a file on a test of no `cases/`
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
