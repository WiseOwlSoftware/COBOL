## The COBOL-85 suite's per-slice view lives in the repository (PB7071)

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
