## Entry 4794 — 2026-12-15 06:21 PST — GnuCOBOL's verdicts at 2002 are recorded and classified; the earnability proof has its first clause shells

GnuCOBOL 3.2.0 (WSL `cobc`, `run.py --compiler gnucobol --editions 2002`) ran the 663 tests of the second-compiler
population at 2002 (652 had no verdict, 11 were recorded): PASS 152, FAIL 494, NOT APPLICABLE 4, NO VERDICT 13. The 507
failures are recorded in `measurements/gnucobol/2002` with bucket, cause and citation. Each failure is a program the 2002 text
makes legal (every test's expected value derives from the clause its header cites) that `cobc` refuses to translate (140
COMMUNICATION SECTION, 42 USAGE NATIONAL, 29 USE AFTER EXCEPTION CONDITION and the reserved-word and syntax refusals of the
2002 features it lacks) or runs to another result (exception conditions it never raises, locale, file sharing and locking,
REPORT and SORT/MERGE rules); every cause is `gnucobol-nonconformance`, its citation the clause the test's header cites,
each `cite.py --check`ed against a sentence of that clause. No failure is a `wiseowl-expectation-defect` or a
`non-portable-test`. The 2002 line's second-compiler term is 0.

`reachable.py` gains `CLAUSE_SHELLS` and `CLAUSE_FRAMES`: the entry a clause is set in (data description, file description,
report description, report group, screen item, SELECT). `reachable.py --edition 2002 --prove` reports 2735 points that
cannot be earned (3418 before): 1227 in the 63 `coverage.UNFRAMED` rows, 1113 in frames with no shell, 395 whose witness does
not parse. The nightly has no 2002 `coverage.py --verify` step until `--record` exits 0.
