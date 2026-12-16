## Entry 4808 — 2026-12-15 17:56 PST — The 2002 suite branches integrated: GnuCOBOL measured on every test judged at 2002, cleared or not

suite02-final merges the WiseOwl-failures runner (PB7228), suite02-twins (with classify-fix and reads), suite02-validate and
suite02-measure2 onto main, and finishes what the merge left owed.

- The twins placed 302 tests at 2002 that no branch had measured with GnuCOBOL. 102 of them were in the 2002 population but not in
  the written 2002 suite, and run.py could run only the suite. The population is wider than the suite by design: a test clears into
  the suite only once its second-compiler verdict is recorded (§8 Stage 2). `run.py --population` now runs every `cases/` test the
  wiseowl manifest holds at an edition, cleared or not, and keeps the controls of the flagged tests a `--test` run picks out.
  GnuCOBOL 3.2.0 on the 302: PASS 217, FAIL 80, NOT APPLICABLE 3, NO VERDICT 2 (two programs that write without end under cobc).
  The 2002 record is complete: 3,415 of 3,415 tests.
- `measurements.py record` wrote a baseline for every portable test accepted at the edition, and `cleared_non_portable` judged
  every accepted edition. PB7226 made a test cleared only at the editions WiseOwl passes it at, so the record wrote 5 baselines
  generate.py refused. Both now read `Case.cleared_at`.
- The 85 and 2002 points records are re-measured over the merged tests (85: 2,900 tests; 2002: 3,378).

`generate.py --check` GREEN (12,355 tests, 2,546 in the suites); `coverage.py --check` CURRENT at 85 and 2002.
