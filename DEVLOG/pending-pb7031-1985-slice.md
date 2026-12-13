## Sequential I-O: eighteen spec-derived 1985 tests, both compilers measured

PB7031 is the VII slice (Sequential I-O) of the 1985 suite's content. This branch writes eighteen tests in
`conformance-suite/cases/VII.*@1985-*`, each accepted at 85 alone, each with its expected output derived from
`specs/ANSI_COBOL_1985.md` before any run, each citation checked with `cite.py --check`.

**What the tests cover.** The RERUN clause (the RECORDS and END OF forms apart from CLOCK-UNITS, then CLOCK-UNITS alone),
VALUE OF with a literal and a qualified data-name, LINAGE through data-names (the page values of the next page, the footing
line, the counter reset by ADVANCING PAGE), LINAGE margins read off the medium, LINAGE-COUNTER's size, the SAME clause
forms, RECORD IS VARYING in its several spellings and the record-size sum of GR15, the I-O status after OPEN and WRITE
(including the optional file's 05), WRITE ADVANCING forms (zero, PAGE, BEFORE, a mnemonic-name), READ INTO, USE without AT
END, REWRITE FROM and WRITE FROM, CODE-SET with DATA RECORDS, PADDING CHARACTER with a data-name, the external file connector
shared by a contained program, OPEN EXTEND outside a multiple file reel, and three tests that write every optional word of
the FD, SELECT, I-O-CONTROL, OPEN, CLOSE, READ, USE and WRITE formats as omitted.

**The measure.** `suite_status.py --edition 85`: rows 682 to 634, points 1006 to 906, NIST 3935 to 3862. This slice's own
share by `partition.py`: rows 51 to 5, points 55 to 10, NIST 430 units to 327. WiseOwl passes all eighteen. GnuCOBOL 3.2.0
passes fourteen; the four failures are classified: LINAGE-COUNTER is 0 after OPEN OUTPUT (§1985:VII.3.7.4 GR9d wants 1), the
first AFTER ADVANCING write is not advanced (§1985:VII.4.7.4 GR16f), `RERUN ... EVERY REEL` with no END OF is refused (the
format makes END OF optional), and CLOCK-UNITS is not supported (the standard lets an implementor omit forms, GR2, so that
test is `non-portable-test`).

**The method.** The first thirteen tests were validated as one batch, the next six as a second; a read-only refuter
re-derived each expected output from the 1985 text before looking at the `.out`. The first refuter (13 tests, 114k tokens, 273 s) found three
problems: the STANDARD-1 delimiter on a disk file breaks §1985:VII.2.8.3 SR2 (the test was rewritten
around PADDING CHARACTER alone); the RERUN test depended on every form being provided, which GR2 does not require (CLOCK-UNITS
moved to a test of its own); an incidental RERUN in the SAME test was removed. The second refuter (9 tests, 120k tokens,
341 s) found three more, all fixed: BLOCK CONTAINS n RECORDS with a PADDING CHARACTER clause breaks §1985:VII.3.3.3 GR2b (the
block clause left the padding test); a bare `BLOCK 4` smaller than the logical record is legal only on mass storage
(now `BLOCK 24`); CLOSE REEL REMOVAL has a medium-dependent effect (dropped, which leaves one point, `omit:FOR`, uncovered).
That is about 5k refuter tokens per test. Writing and validating cost about 4 minutes
of `status_reads.py` per cycle; the cycle runs on a content hash, so any edit to any test, comment included, voids the record
and costs a re-record. The count of cycles was five; the next slice should finish its comments before the first record.

**What the slice found and could not close.** Rows `GR-VII.4.7.4-14`, `GR-VII.4.3.4-8`, `SR-VII.2.8.3-1`, `SR-VII.2.8.3-2`
and `GR-VII.2.8.4-6` have no portable witness (the boundary, the attribute conflict and the tape medium are the implementor's).
Nine points are not creditable by `coverage.py` and one (`omit:FOR`) has no portable form: the RECORD DELIMITER format's tree holds literal parentheses, and the four
`omit:` points of an `[A] [B]` alternative are unreachable by `_mark`. 327 NIST units wait on those rows and on PB7024's
(REVERSED, CLOSE categories, the 9x status). Each is in `kb/Work/PB7031/2026-12-12-slice-progress.md`.
