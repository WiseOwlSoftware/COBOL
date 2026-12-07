## PB6888 group A: 54 portable use-ends-run witnesses for the rows PB6880 and PB6883 withdrew (chapters VII, II, III, VI, X, XV, XVI)

`suite_status --edition 85` read `rows 936` on main (61 of those rows were chapters VII, II, III, VI, X, XV and XVI) because the
tests that witnessed them go on past a critical I-O status (§1985:VII.1.3.5: "the implementor determines what action is taken").
This landing adds the portable witnesses; no compiler code changed.

**Re-probe.** Every withdrawn test was run under the I-O status trace (`status_reads.py --survey`) on this build: each `continues`,
each at the status the note names (35, 38, 39, 41/42, 43/44, 46, 47, 48, 49, 90, 99). The note's claim held on today's tree.

**Fix shape.** One sibling per withdrawn test, or one per critical status where a withdrawn test had several that each carry a
row: the valid uses come first, the refused statement last, and a USE procedure for the file displays the status and executes
STOP RUN. The expected output is the withdrawn test's lines up to that point, derived from the cited rules (every citation
`cite.py --check`'d), and none comes from a run. 48 of the 54 tests read `use-ends-run`; 6 need no critical
status (`none`): the REDEFINES record-size
test, the two CANCEL / EXIT PROGRAM implicit-close tests, and pb141 and VII.1.2-p1 and XV.3.2.4-2 (no critical status remains).

**Rows.** 58 of the 61 rows are witnessed again (rows 936 -> 878); three have no portable witness, each with its reason in
`kb/Work/PB6888/2026-12-07-rows-A.md`: III.2-p100 (the withdrawn test pinned WiseOwl's validation of fixed file attributes, which
§1985:VII.4.3.4 GR8 leaves to the implementor, and the row's page is the subscripting example) and VII.1.3.5-L2.5 and -p5 (the 9x
status is the implementor's). PB6888 stays open for groups B and C.

**What the sibling work found in the withdrawn tests.** pb3256's R2 status 04 and the pb5845 / pb5882 9x statuses were
WiseOwl's determinations, not the standard's: the framing of a plain byte file into records and the value of x in 9x are the
implementor's. Row VI.5.10.4-1 is now witnessed by `pb6888-redefines-record-size-85` (three records written through the redefining
record descriptions are read back through a four-position record).

**Second compiler.** GnuCOBOL 3.2.0 at `-std=cobol85`: 44 PASS, 10 FAIL, all `gnucobol-nonconformance` with citation: OPEN REVERSED
ignored (VII.4.3.4 GR12), no debugging section of a file-name (XV.3.2.4 GR2), the length item ignored by WRITE and REWRITE
(VII.3.8.4 GR10, VII.4.5.4 GR10), no 44 for a varying record over the maximum (VII.4.7.4 GR8, VII.3.8.4 GR10), CLOSE UNIT closes an
optional absent file (VII.4.2.4 GR3), no implicit CLOSE at CANCEL or the EXIT PROGRAM of an INITIAL program (X.5.3.4 GR10, X.5.4.4
GR3) and C that does not compile for a contained program writing the container's global file (X.4.6.4 GR2).

**Tests.** WiseOwl passed all 54 on the first run (`run.py --compiler wiseowl --editions 85`, PASS 54, FAIL 0). The expected
outputs were written before any run, so the first-run agreement is the check on the derivation. `generate.py --check` GREEN,
`status_reads.py --edition 85 --record` (now use-ends-run 76, none 938), `coverage.py --edition 85 --record`.

Groups B and C landed through this branch: train.py had dropped both on conflicts in the generated records, which were
re-recorded from the merged tree by their own tools. Three test ids collided across the groups (a sequential test and its
relative or indexed sibling took the same `<withdrawn id>-use-85`), so the later siblings carry the organization in the id.
Together the groups take the 85 rows term from 936 to 787.
