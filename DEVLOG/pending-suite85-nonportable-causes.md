## The COBOL-85 suite no longer holds a test its own GnuCOBOL record calls non-portable

`generate.py --check` now refuses a cleared test whose recorded GnuCOBOL cause, at an edition the test is cleared at, is
`non-portable-test` (`measurements.cleared_non_portable`, wired in `generate()` beside the other tree-against-record
refusals). A planted tree in `generate.py --self-test` and a unit case (`case_09` of the measurements self-test) prove it:
a cleared test with that cause is refused against its own record file, and a withdrawn test, a cleared test of another cause
and a test cleared at another edition are not. At this tree it refused 173 tests (the note counted 175 at an older main), all
accepting 85 only.

I read each test's program and its GnuCOBOL 3.2.0 run, and decided by the clause that the dependence rests on:

- 159 withdrawn: `portable: unverified` and a `*> NOT PORTABLE: <reason>` line with the clause. 99 execute a message control
  statement against queues the MCS must have defined (§1985:XIV.2.2.4 GR4), 40 print from a debugging section that needs the
  object time switch (§1985:XV.1.3.4 p1), and 20 depend on one implementor choice each (the ALPHABET ordinal range, the medium
  of STOP literal, the print file's form, OPEN's attribute validation, the report record structure, the ACCEPT transfer
  size, VALUE OF consistency, a size-error condition's truth value, the RERUN form, ASSIGN operands, the INITIAL CD items).
- 13 portable, so their cause is corrected from `non-portable-test` to `gnucobol-nonconformance` with the rule each run
  breaks, written through `measurements.write`. They are declaration-only Communication programs, and GnuCOBOL 3.2.0 ignores
  the whole COMMUNICATION SECTION.
- 1 repaired: `pb421_move_general_formats` displayed an item no statement sets, which GnuCOBOL leaves as NUL bytes.
  `F9` has `VALUE SPACES`, and the test passes on GnuCOBOL now.

The withdrawal guard (`WITHDRAWN`) reads the `*> NOT PORTABLE:` form with no note id as well as the older
`*> kb/Work PB<n>: NOT PORTABLE.`, so `clear.py` cannot put a withdrawn test back without a decision.

Re-recorded, each by its own tool: `status_reads.py --edition 85 --record` (159 entries gone), `coverage.py --edition 85
--record` (160 points records with the new text digest), `run.py --compiler gnucobol --editions 85 --record-baseline` (159
baselines gone, `pb421` now PASS) and `measurements.py record` over that run (the 13 causes kept, `pb421` PASS). `git status`
shows no other record changed.

The status line before and after (`obligations.py`, `suite_status.py --edition 85`):

| | before | after |
|---|---|---|
| tests in the suites | 2612 | 2453 |
| observable rows with no cleared test | 5 of 2921 | 154 of 2921 |
| rows counted `suite` | 2916 | 2767 |
| rows accepted-uncleared (withdrawn, joining the residue) | 2 | 151 |
| NIST units owed | 208 | 747 |
| second compiler | 0 untested, 4 uncaused | 0 untested, 4 uncaused |

Ruling candidates are in the PB7142 addendum of 2026-12-14: the 22 Communication tests that may fail before the MCS is
read, the two INITIAL CD tests, the print-file read-back, and the ASSIGN list.

Self-review: architecture (one refusal in `measurements.py`, called once from `generate()`; the guard regex stays the one
reading of a withdrawal), full code (the refusal reads the cleared set the generator itself defines, `in_suite` and
`accept`), performance (one pass over the cases), duplication (no second copy of the cause vocabulary: the refusal uses the
module's own `NON_PORTABLE`).
