## Entry 4503 — 2026-12-07 20:59 PST — PB6904: the 69 accepted-but-uncleared 1985 tests are decided: nine cleared, 60 kept out with their reasons

**What it was.** `suite_status --edition 85` read rows 791, and 99 of those rows were `accepted-uncleared`: the only tests naming
them were 69 `cases/` tests that accept at 85 and carried a bare `portable: unverified` with no reason. This change decides each
of the 69 (`kb/Work/PB6904/2026-12-08-decisions.md`: one line per test, its decision, reason and citation).

**The method.** `portable: unverified` was dropped from exactly the 69 files (not `clear.py`, which clears whole folders) and
`generate.py --check` run: it refused 68. The refusals are the lint's own, each a place where the 1985 text leaves the value to the
implementor: the native collating sequence the CHAR, ORD, ORD-MAX, ORD-MIN, MAX and MIN tests read (§1985:VI.4.4.4 GR6,
§1989:A.2.31.4 RV1, A.2.9.4 RV2), an operational sign or a usage the implementor represents (§1985:VI.5.12.4 GR4,
VI.5.14.4 GR3/GR4/GR9), the device form of DISPLAY and ACCEPT (§1985:VI.6.10.4 GR1/GR2, VI.6.5.4 GR1), where margin R lies
(§1985:IV.7.2), SYNCHRONIZED positioning (§1985:VI.5.13.4 GR2), the debugging object time switch (§1985:XV.1.3.4), and, by the
status reading (`status_reads.py --edition 85 --record`, five verdicts `continues`), the run going on past a critical I-O status
(§1985:VII.1.3.5, C.2 item 43). A test the lint refused went back to `portable: unverified` with a `kb/Work PB6904: NOT PORTABLE.`
block in its header naming those rules (every quotation checked with `cite.py --check`); 60 are kept out this way.

**The five cleared** (all five run at `--std 85` and match their `.out`; GnuCOBOL at `-std=cobol85` is recorded for each):
- `pb1279_redefines_within_occurs`: L7 read GA(1,1), an item with no VALUE clause, as spaces; its initial value "is undefined"
  (§1985:VI.5.2.4 p1) and GnuCOBOL left NUL, so the program now stores spaces first (`MOVE SPACES TO U`). GnuCOBOL FAIL to PASS.
- `pb3563_renames_thru_numeric_leaf_characters`: two DISPLAYs of a numeric item went through a numeric-edited `ZZ9` item and an
  alphanumeric REDEFINES view (§1985:VI.5.9.5 GR8, VI.6.19.4 GR5); output unchanged.
- `1985-GR-XII_1_1-p1`: the library item COPY REPLACING replaces is `PIC XX VALUE "07"`, the pseudo-text follows; output unchanged.
- `pb5677_figurative_digit_to_noninteger_85`: `COMP-3` (no usage of the 1985 format) became `PACKED-DECIMAL` (§1985:VI.5.14.2);
  GnuCOBOL FAIL (it did not translate) to PASS.
- `1985-GR-VI_6_3_1_2-p1`: leg C6 (an embedded sign's bytes copied into an unsigned item, then NUMERIC) is removed with its two
  REDEFINES; "the implementor defines what constitutes valid sign(s)" (§1985:VI.6.3.1.2 p5). GnuCOBOL FAIL at Z1 (a zero-length group's
  NUMERIC test, §1985:VI.6.3.1.2 p3), the adjudication `gnucobol-nonconformance` already recorded.
A rewrite of `l1c10_figurative_space_quote_zero_chars` (the ORD leg to an equality leg) was tried and withdrawn: the inventory names
the test as a witness of DOC-A.1-74, whose values are the ORD positions, and `generate.py` refuses the test when `rules` drops it.

**Result.** `suite_status --edition 85`: rows 791 to 777 (accepted-uncleared 99 to 85), points, NIST, second compiler and
transcription unchanged. The status-read record lost the five `continues` entries it briefly held; the GnuCOBOL baseline gained the
five cleared tests and its 2002 half re-recorded with one improvement (pb1279).

**Tooling found on the way.** `measurements.bucket_of` bucketed a compile failure by its first diagnostic with the location
stripped by `\S+?:\d+: `; cobc 3.2.0 prints a garbled source name for an unclosed pseudo-text at end of file (bytes that include
U+001F, different each run), which `\S` does not match, so the bucket held the garbage and the re-record dropped the
adjudication of `1985-GR-XII_3_4-8`. The location is now `[^:]*:\d+: `, with a self-test arm.

**Ride-alongs from the PB6903 review.** `docs/VERSION_CHANGE_REFERENCE.md` row 7.64 names the portable half
(`14.9.51-WRITE/pb1192_relative_write_boundary_85`) and the WiseOwl-only half (`pb1192_relative_write_implementor_boundary_85`, the K3E9 leg);
six 2002 citations in `measurements/gnucobol.json` (11.8.4.2 GR2 x4, 14.8.45 Format 3 x2) now cite §2002:14.8.31, the RESUME statement
cobc refuses (`'RESUME' is a reserved word, but isn't supported`); the correction that §2002:14.8.47.3 GR29b does hold the boundary
sentence, as 9.1.12.4 GR4 does, is `kb/Work/PB6903/2026-12-08-gr29b.md` (the stamped DEVLOG 4500 stays as it was).

**Records re-recorded** (the change intends each): `conformance-suite/baselines/gnucobol.json`, `conformance-suite/measurements/gnucobol.json`,
`conformance-suite/wiseowl/points-inputs.json`, `wiseowl/points/1985-GR-VI_6_3_1_2-p1.json`, `wiseowl/points/pb5677_figurative_digit_to_noninteger_85.json`.

**Self-review.** Architecture: no compiler or runtime file changed; the one mechanism changed is a regular expression of the measurement
writer, with a self-test. Full code: every quotation in a reason block and in the rewrites was `cite.py --check`ed (the first draft's
SIGN citation named a nonexistent SR4, fixed before use; the Area B quotation, which crosses the IV-41 page break and so fails
`cite.py` at §1985:IV.7.2, went out in four headers and was re-cited to §1985:C.2 item 7 in review round 1). Duplication: the reason texts come from one
table, so sibling tests agree word for word. Findings left: the 64 kept-out tests are the next campaign, each needs a rewrite that fixes
the collating sequence by an ALPHABET or removes the implementor's leg; none is a WiseOwl defect (no expected line was changed to match a run).

**Verdicts.** `generate.py --check` GREEN (2378 tests in the suites); `test_measurements.py` GREEN; `status_reads.py --edition 85 --record`
RECORDED (1070 tests, continues 0); `coverage.py --record --edition 85` recorded 2594; `run.py --compiler gnucobol --editions 85,2002 --record-baseline`
BASELINE RECORDED; `measurements.py record` RECORDED at 85 and 2002.

**Review round 1** (acct2-r19, FINDINGS 2; `kb/Work/PB6904/2026-12-08-decisions.md`, its last section). Two more cleared:
`pb1023_write_advancing_count` (COMP-3 to PACKED-DECIMAL, its LINAGE-COUNTER lines re-derived from §1985:VII.3.7.4 GR9c.2 and GR9d;
the only witness of `1985-SR-VII.4.7.3-4`) and `g85_f08_06` (its items carry SIGN clauses, so §1985:VI.5.12.4 GR5a governs, not GR4;
two DISPLAYs of group pieces became comparisons; the only witness of `1985-GR-VI.5.12.4-5`); both PASS under GnuCOBOL at 85. A sweep
of the other kept-out tests for one-word rewrites found none. pb5790 cites GR5c. The convention for the native order is decided and
recorded in DESIGN-conformance-suite.md section 3.3: 1985 fixes no order and no contiguity in the native character set or collating
sequence (§1985:III.2 p179, p180), so a CLASS THRU class of alphanumeric literals holds for certain only its two end characters
(§1985:VI.4.5.4 GR10). Thirteen portable tests with a CLASS THRU phrase were read under it and rewritten to read only end
characters or a listed class (five lost a leg that needed a character outside a run), and `pb3153_inherited_special_names_words`
no longer shows the character at native ordinal 66. `measurements.bucket_of` now finds a diagnostic by its line and tag, so a
garbled cobc source name holding a colon stays out of the bucket (self-test arm added).

**Review round 2** (acct2-r19b). `g85_f12_02` is cleared: its reason named a hardware device and GR4, but it uses only format 2
ACCEPT (§1985:VI.6.5.4 GR6), and its one signed receiver is now SIGN LEADING SEPARATE. `pb5790-sign-separate-blank-when-zero-85` is
cleared by removing its DISPLAY of WE, an embedded sign under BLANK WHEN ZERO; the proposed `IF WE = -7` was not portable, because the
item is numeric edited (§1985:VI.5.4.4 GR2) and compares as a nonnumeric operand (§1985:VI.6.3.1.1.2 GR1). A whole-set sweep (every
kept-out test unmarked at once on a scratch checkout, each refusal read) found no other test whose only refusal a rewrite removes.
Rows 779 to 777; GnuCOBOL 85: g85_f12_02 PASS, pb5790 FAIL (S beside BLANK WHEN ZERO refused; adjudication already recorded).

