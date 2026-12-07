## PB6888 group C: portable witnesses for the 37 chapter IX rows the critical-status sweeps withdrew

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
