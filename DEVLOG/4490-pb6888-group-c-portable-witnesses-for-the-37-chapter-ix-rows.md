## Entry 4490 — 2026-12-07 13:25 PST — PB6888 group C: portable witnesses for the 37 chapter IX rows the critical-status sweeps withdrew; PB6888 group B: portable witnesses for the 54 relative-file and report-file rows the critical-status sweeps withdrew; PB6888 group A: 54 portable use-ends-run witnesses for the rows PB6880 and PB6883 withdrew (chapters VII, II, III, VI, X, XV, XVI)

### PB6888 group C: portable witnesses for the 37 chapter IX rows the critical-status sweeps withdrew

PB6880 and PB6883 withdrew every portable 85 test that goes on past a critical I-O status (§1985:IX.1.3.4 p3: the implementor
determines what happens after the USE procedure), and the 85 suite's `rows` term rose from 784 to 936. This group re-witnesses the 37
rows of chapter IX (rows list `E:\COBOL-coord\scratch\acct2-w20262368\rows-C.txt`).

**Re-probe.** The withdrawn tests are unchanged (`portable: unverified`). For each row the withdrawn test(s) naming it were read (the
`rules` headers; `git log -S` on the row id), and 25 new indexed-file tests were written beside them, `<withdrawn id>-use-85`, accepted
at 85 only, in the shape the 28 kept tests use: a FILE STATUS item, a USE procedure for the file, the one critical status displayed
inside it and STOP RUN as its last statement. Nineteen read `use-ends-run` under `status_reads.py`; six need no critical status at
all and read `none`. No compiler change: all 25 PASS under WiseOwl at 85 (`run.py`; and 25 `UnitTestResult`s `Passed` in
`Conformance.trx` of `dotnet test --filter "DisplayName~-use-85"`).

**Expected output** is each rule's text (every header quotes the rule, each quotation `cite.py --check`ed OK), not a
run. Where the withdrawn test had several critical statuses the test keeps one, at the end, so that what the rule shows comes first;
the sequential-access DELETE and REWRITE tests (g85_f25_01, g85_f25_04) now read the file back before the 43 and so show the
removal and the replacement as well.

**Rows.** `suite_status --edition 85` rows 936 to 899 (37 rows, all of them), points 1006 and NIST 6651
unchanged, second compiler 0. Two pairs are partial, each with its reason in `kb/Work/PB6888/2026-12-07-rows-c.md`: a key described
differently from the file's creation (IX.2.5.4-2, IX.2.7.4-2: what an OPEN does with it is the implementor's, §1985:IX.4.4.4 GR8) and
"the update does not take place" (IX.4.6.4-12, IX.4.9.4-8: visible only past the critical status).

**GnuCOBOL (cobc 3.2.0, -std=cobol85).** 24 PASS; one FAIL, 1985-GR-IX_4_5_4-12-use-85 (READ NEXT after an unsuccessful READ goes on
instead of giving 46), gnucobol-nonconformance §1985:IX.4.5.4 GR12, the cause its withdrawn twin carries. The first measurement also
showed three legs that were not the rows' observable on which GnuCOBOL differs (random REWRITE of an absent key gives 21 not 23;
status 02 on a READ by a duplicated alternate key; EXTEND WRITE of a lower key gives 00 not 21); each leg was taken out of its test
rather than pinned. A fourth, a WRITE of an over-long VARYING record that GnuCOBOL answers 00 not 44, is the other half of row
IX.4.9.4-8 and has its own witness, `pb1190_varying_advancing_bounds-max-indexed-use-85`.

**Self-review.** Architecture: no code changed, only tests, their records (`status-reads/85.json`, `points`, the two GnuCOBOL
files). Duplication: each new test is a rule's witness, not a copy; the derived ones add STOP RUN to the USE and drop what is not the
row's. Comments: every § in a header was `cite.py --check`ed (a first draft cited `IX.1.3.5 p3` and `IX.4.7.4 GR2` for text that is
`GR3` of each, and "item 5h" for the status list, which is `GRL2.5h`; all corrected).

### PB6888 group B: portable witnesses for the 54 relative-file and report-file rows the critical-status sweeps withdrew

PB6880 and PB6883 withdrew every portable 85 test that goes on past a critical I-O status, because §1985:VII.1.3.5 p3 (and
VIII.1.3.4 p3, IX.1.3.4 p3) leave what follows to the implementor. 152 observable rows lost their only witness; this entry is
the 54 of chapters VIII (relative I-O) and XIII (report writer I-O). No compiler change was needed or made.

**What the re-probe showed.** The 54 rows lead to 30 withdrawn tests (`git log -S` and the headers' `rules` lists). Each program
reaches a critical status late (the last statement, or after the observations the row's rule fixes), so each yields a witness
by keeping the observations and making the one critical status the last thing the run does: a FILE STATUS item and a USE
procedure that displays the status and executes STOP RUN. The sweep's shape (one critical status per run) decided the
splits: `g85_bf18_05`, `g85_bf18_09`, `l1c26_rewrite_relative_invalid_key`, `pb370_use_file_beats_mode` and `g85_bf26_09` each
had several critical statuses and became two or three tests.

**An organization check found three wrong witnesses.** A VIII row is a relative-file rule and an XIII row a report-file rule;
`pb140_close_status`, `pb141_close_forms` and `pb1190_varying_advancing_bounds` are sequential programs whose headers listed every
organization's row. Their new siblings are not copies: `pb140_close_status-relative-use-85` is relative (and drops REEL/UNIT, which a relative
CLOSE does not have, COBOL1693), `pb6888-report-close-forms-85` is a report file (OPEN and CLOSE NO REWIND, REEL, UNIT, a plain CLOSE,
then the 42), and `pb6888-rel-write-size-large/small-85` are new relative WRITE tests (44 for 9 and for 2 characters in a 3-to-8 record).
`g85_bf29_02`'s DK widened to PIC 99 so the 14-status key-size leg is not part of the witness.

**Goldens.** 33 new tests in `conformance-suite/cases/<clause>@1985-<Name>/`, all accepted at 85 only, each beside the sibling it
adapts; expected outputs are the 1985 rules' (the notes' 39 citations all `cite.py --check` OK), not runs; WiseOwl passes all 32 that remain
and `status_reads.py --edition 85 --record` reads every one `use-ends-run` (28 kept before, 61 now). `coverage.py --edition 85 --record` gave
them their points records. `suite_status --edition 85`: rows 936 to 882 for this group alone (the 54), points, NIST and transcription unchanged. Review
round 1 reopened two of the 54 with no portable witness (VIII.4.5.4-16, the READ length conflict, whose OPEN may refuse the file first,
§1985:VIII.4.4.4 GR8; XIII.4.5.4-8, NO REWIND ignored where the medium makes it inapplicable) and withdrew `1985-GR-VIII_4_5_4-16-use-85`.

**Second compiler.** GnuCOBOL 3.2.0 at `-std=cobol85`: 26 PASS, 6 FAIL over the 32 tests that review round 1 left, each FAIL adjudicated `gnucobol-nonconformance`: the first five are
the causes of their withdrawn originals (REWRITE/DELETE of an absent record in dynamic access without an invalid key,
OPTIONAL applied to OUTPUT, DELETE moving the file position indicator, a REWRITE that keeps the old record length); one is new
(`pb6888-rel-write-size-large-85`: no 44 for a record above the maximum). The 39 of a record-size mismatch at OPEN and the 07 of an
OPEN WITH NO REWIND are implementor latitude (§1985:VIII.4.4.4 GR8; the medium), so their tests were withdrawn or now show the status class.

**Not done, with the reason.** `pb5878-report-file-both-modes-85` stays `portable: unverified`: its two USE procedures both apply to an
OPEN EXTEND of a file open OUTPUT and the standard orders neither (an implementor choice). Row-by-row mapping and the no-sibling
withdrawn tests are in `kb/Work/PB6888/2026-12-07-rows-b.md`.

**Verdicts.** `generate.py --check` GREEN (11674 tests); `generate.py --self-test` ALL GREEN; `dotnet test` over the new ids Passed 36,
Failed 0; `gate.py --audits-only` see the report.

### PB6888 group A: 54 portable use-ends-run witnesses for the rows PB6880 and PB6883 withdrew (chapters VII, II, III, VI, X, XV, XVI)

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

**Rows.** 59 of the 61 rows are witnessed again; two have no portable witness, each with its reason in
`kb/Work/PB6888/2026-12-07-rows-a.md`: III.2-p100 (the glossary entry File Attribute Conflict Condition: which fixed file attributes
OPEN validates is the implementor's, §1985:VII.4.3.4 GR8) and VII.1.3.5-L2.5 (the 9x status is the implementor's). VII.1.3.5-p5, the
preamble of the status list, is witnessed by `1985-GR-VII_1_3_5-p1-use-85`.

**What the sibling work found in the withdrawn tests.** pb3256's R2 status 04 and the pb5845 / pb5882 9x statuses were
WiseOwl's determinations, not the standard's: the framing of a plain byte file into records and the value of x in 9x are the
implementor's. Row VI.5.10.4-1 is now witnessed by `pb6888-redefines-record-size-85` (three records written through the redefining
record descriptions are read back through a four-position record).

**Second compiler.** GnuCOBOL 3.2.0 at `-std=cobol85`: 45 PASS, 9 FAIL, all `gnucobol-nonconformance` with citation: no debugging section of a file-name (XV.3.2.4 GR2), the length item ignored by WRITE and REWRITE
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

