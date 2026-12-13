## Entry 4726 — 2026-12-12 18:16 PST — Suite 85: the second compiler's record is complete and stays so; seven 85-only witnesses of III and IV; The COBOL-85 suite's per-slice view lives in the repository (PB7071)

### Suite 85: the second compiler's record is complete and stays so; seven 85-only witnesses of III and IV

**PB7025.** `suite_status.py --edition 85` read `second compiler 60` (the note's 59 and one more). The 60 tests (the fix lanes' and the witness lanes' since PB6054
closed the term) were run on cobc 3.2.0 under WSL at `-std=cobol85` through `run.py --compiler gnucobol --suites <scratch>`: a test that is `portable:
unverified` is in no suite, so a scratch manifest took its entry from `suites/wiseowl/manifest.json` (four of the 60 were of that kind). PASS 47, FAIL 11,
NOT APPLICABLE 2. Each FAIL was re-run, its whole output diffed against the `.out` and read against the rule it names: ten are `gnucobol-nonconformance`
with a `cite.py`-checked 1985 citation, one (`pb7007_linage_violation_then_advancing_page_85`, the implementor's 9x status) is `non-portable-test`. The term
reads 0. The mechanism that keeps it there: `measurements.py record` writes `complete: true` into an edition's record the first time the record covers the
whole population (it keeps it), and `generate.py` reports every population test of a complete edition with no verdict as an out-of-date record, which leaves
the tree RED but writes the suites, because the new test's own run needs them (`measurements.unrecorded_verdicts`; first written as a refusal, which made a
new test unmeasurable: found when the first new test of this branch could not be generated). Self-test `case_08_...` plants the partial record, the complete
one, a grown population and a `complete: false`. README 'Adding a test', design section 5 and the implementer's step 6 carry the rule. 2002 is unclaimed (651
of 662 unrecorded).

**PB7028 (first tests).** Seven portable 85-only tests (rows 682 -> 666, NIST 3935 -> 3927): the glossary's integer, variable, pseudo-text delimiter and
section header; areas A and B of the reference format; the implicit transfers of control (PERFORM range end, iteration, the implicit EXIT PROGRAM of a called
program); nested scope terminators. Both compilers PASS each. The seven `SuiteTest_IsNoWorseThanItsVerdictAllows` results are Passed (7 of 7 in the Conformance
trx). Cost: about 25 tool calls for the seven after the pipeline was built, over the pilot's 2.4 per test only because of the one-off setup.

**Re-probed and not changed.** PB7024's first bucket run through `clear.py`: 0 of 26 candidates clear (kb/Work/PB7024/2026-12-12-no-reason-bucket-lint-run.md).
PB4690 is blocked on PB4689; PB7026 and PB7029 to PB7034 are not started.

Re-recorded: `measurements/gnucobol.json`, `baselines/gnucobol.json`, `wiseowl/points-inputs.json`, `wiseowl/points/pb7028_*.json` (the intended output of the new tests).

### The COBOL-85 suite's per-slice view lives in the repository (PB7071)

PB7028 to PB7035 took their exit criterion and share measurement from `E:/COBOL-coord/scratch/op1985/k/partition.py`, a script no checkout
carries. `conformance-suite/harness/suite_slices.py` ports it (not calls it): `partition` implements PB7023's attribution rule once on plain
data (a row to its module's slice, VI split at VI.6; a point to its FMT row's slice or PB7026 when no parse node carries the row; a NIST unit
to PB7024 when every unmet row is residue, else to the slice holding most of its other unmet rows, non-support rows not attributing; an
unenumerated site to its program prefix's slice), `read` feeds it from `obligations`, `coverage` and `crosswalk`, and every run checks the
slices' sums equal the status line's terms and exits 2 when they differ. `suite_status.measure(edition)` is the extracted read of the
status line's terms, which the new tool reuses.

Re-probe on this tree (main cb55149c0a): the old script and the new table agree on every share (PB7031 51 rows / 55 points / 430 NIST / awaiting 57,
PB7033 NIST 75, PB7035 614, PB7024 residue 104 rows / 256 units, PB7026 133 points; TOTAL 682 / 1006 / 3935 / 59, equal to
`suite_status.py --edition 85`). A first port counted non-support rows in the attribution (PB7031 read 461, not 430); the self-test case for
it now plants a non-support row. Self-test `selftests/suite_slices/test_suite_slices.py` (6 cases): the module map, residue and no-frame
shares beside their slice, one unit one slice, awaiting, a loss or repeat named, an edition without a table refused. The eight slice notes and
PB7023 name `suite_slices.py <slice>` in place of the scratch script. No inventory row closes.

