# PB6904 addendum 2026-12-08: the decision for each of the 69 tests

`suite_status --edition 85`: before `rows 791` (accepted-uncleared 99), after `rows 777` (accepted-uncleared 85); points 1006,
NIST 6651, second compiler 0 and transcription 0 unchanged. Nine tests are cleared (fourteen rows leave the owed list), 60 are kept
out. The first round cleared five (rows 781); review rounds 1 and 2 cleared two more each (below).

**How each was decided.** The `portable: unverified` mark was dropped from all 69 and `generate.py --check` run (the one portability
lint, section 3.3 of DESIGN-conformance-suite.md): it refused 68 (63 on the lint itself, five more on the status reading, whose verdict `continues` means the run goes on
past a critical I-O status). Each refusal is a rule of the 1985 text that leaves the value to the implementor, so a test that
needed that value was either made portable by rewriting the leg (five tests, each verified by running Wise Owl at `--std 85`:
`EXPECT: MATCH`, and by GnuCOBOL at `-std=cobol85`) or put back with `portable: unverified` and a reason block in its own header
(`kb/Work PB6904: NOT PORTABLE. ...`, every quotation checked with `cite.py --check`). The five rewrites and the reason texts are
the only edits to the tests; no expected line was taken from a run.

**GnuCOBOL (`cobc` 3.2.0, `-std=cobol85`, WSL, `run.py --compiler gnucobol --editions 85,2002 --record-baseline`, then
`measurements.py record` for 85 and 2002).** The five cleared tests: `1985-GR-XII_1_1-p1` PASS, `pb3563_renames_thru_numeric_leaf_characters`
PASS, `pb5677_figurative_digit_to_noninteger_85` PASS (it failed to compile with COMP-3; PACKED-DECIMAL compiles), `pb1279_redefines_within_occurs`
PASS (before the `MOVE SPACES TO U` it FAILED: `L7=123456|\x00\x00|`, GnuCOBOL left the unvalued item NUL, which "is undefined",
§1985:VI.5.2.4 p1: a defect of the test, fixed, not of GnuCOBOL), and `1985-GR-VI_6_3_1_2-p1` FAIL at its zero-length-group leg Z1 (GnuCOBOL answers
NUMERIC true; "When the class condition does not include the word NOT and identifier-1 is a zero-length group item, the result
of the class test is always false", §1985:VI.6.3.1.2 p3), cause `gnucobol-nonconformance`, the adjudication already recorded.
One line per test (decision, reason, citation):

- `1985-GR-III_2-L4_3` — KEPT OUT — DISPLAY of a numeric item; program text past column 72 — §1985:VI.6.10.4 GR1; §1985:C.2 item 7
- `1985-GR-III_2-p100` — KEPT OUT — the run goes on past a critical I-O status (status reading `continues`) — §1985:VII.1.3.5; §1985:C.2 item 43
- `1985-GR-III_2-p180` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `1985-GR-III_2-p6` — KEPT OUT — reads the native collating sequence; FUNCTION ORD; FUNCTION CHAR — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1; §1989:A.2.9.4 RV2
- `1985-GR-III_2-p7` — KEPT OUT — reads the native collating sequence; FUNCTION CHAR — §1985:VI.4.4.4 GR6; §1989:A.2.9.4 RV2
- `1985-GR-IV_4_2_2_1_1_2-p1` — KEPT OUT — DISPLAY UPON a hardware device — §1985:VI.6.10.4 GR2
- `1985-GR-IV_4_3_1_2-p6` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `1985-GR-VIII_4_5_4-16` — KEPT OUT — the run goes on past a critical I-O status (status reading `continues`) — §1985:VII.1.3.5; §1985:C.2 item 43
- `1985-GR-VII_4_3_4-12` — KEPT OUT — REVERSED is ignored where the storage medium does not apply it, so the READ order is the implementor's (PB6897's reason kept) — §1985:VII.4.3.4 GR10
- `1985-GR-VI_6_3_1_2-p1` — CLEARED — made portable: leg C6 (embedded-sign bytes copied into an unsigned item, then NUMERIC) removed with S3X and U3X; C5 stays — §1985:VI.6.3.1.2 p5
- `1985-GR-XII_1_1-p1` — CLEARED — made portable: the library item that COPY REPLACING replaces is PIC XX VALUE "07" (was numeric PIC 99 VALUE 7), the pseudo-text follows — §1985:VI.6.10.4 GR1; §1985:XII.2.4 GR5
- `1985-GR-XV_1_2-p2` — KEPT OUT — the debugging object time switch; DISPLAY of a numeric item — §1985:XV.1.3.4; §1985:VI.6.10.4 GR1
- `1985-GR-X_1_3_3-p1` — KEPT OUT — DISPLAY UPON a hardware device — §1985:VI.6.10.4 GR2
- `1985-SR-IV_7_2-p10` — KEPT OUT — program text past column 72 — §1985:C.2 item 7
- `1985-SR-IV_7_2-p9` — KEPT OUT — program text past column 72 — §1985:C.2 item 7
- `1989-GR-A_2_23_1-T1_1` — KEPT OUT — reads the native collating sequence; FUNCTION MAX; FUNCTION MIN — §1985:VI.4.4.4 GR6; §1989:A.2.23.4 RV1; §1989:A.2.27.4 RV1
- `1989-GR-A_2_23_1-T1_2` — KEPT OUT — reads the native collating sequence; FUNCTION MAX — §1985:VI.4.4.4 GR6; §1989:A.2.23.4 RV1
- `1989-GR-A_2_27_1-T1_1` — KEPT OUT — reads the native collating sequence; FUNCTION MIN — §1985:VI.4.4.4 GR6; §1989:A.2.27.4 RV1
- `1989-GR-A_2_27_1-T1_2` — KEPT OUT — reads the native collating sequence; FUNCTION MIN — §1985:VI.4.4.4 GR6; §1989:A.2.27.4 RV1
- `1989-GR-A_2_31_1-p1` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `1989-GR-A_2_32_1-p1` — KEPT OUT — reads the native collating sequence; FUNCTION ORD-MAX — §1985:VI.4.4.4 GR6; §1989:A.2.32.4 RV2
- `1989-GR-A_2_33_1-p1` — KEPT OUT — reads the native collating sequence; FUNCTION ORD-MIN — §1985:VI.4.4.4 GR6; §1989:A.2.33.4 RV2
- `1989-GR-A_2_4-p1` — KEPT OUT — reads the native collating sequence; FUNCTION ORD; FUNCTION CHAR; FUNCTION MIN — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1; §1989:A.2.9.4 RV2; §1989:A.2.27.4 RV1
- `1989-GR-A_2_9_1-p1` — KEPT OUT — reads the native collating sequence; FUNCTION CHAR — §1985:VI.4.4.4 GR6; §1989:A.2.9.4 RV2
- `1989-RV-A_2_9_4-2` — KEPT OUT — reads the native collating sequence; FUNCTION CHAR — §1985:VI.4.4.4 GR6; §1989:A.2.9.4 RV2
- `g85_bf03_03` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `g85_bf03_04` — KEPT OUT — DISPLAY of a symbolic-character — §1985:VI.4.5.4 GR8
- `g85_bf03_05` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `g85_bf03_06` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `g85_bf03_07` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `g85_bf03_08` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `g85_bf04_03` — KEPT OUT — reads the native collating sequence; FUNCTION MAX — §1985:VI.4.4.4 GR6; §1989:A.2.23.4 RV1
- `g85_bf04_07` — KEPT OUT — reads the native collating sequence; FUNCTION MAX; FUNCTION ORD-MAX — §1985:VI.4.4.4 GR6; §1989:A.2.23.4 RV1; §1989:A.2.32.4 RV2
- `g85_bf05_01` — KEPT OUT — reads the native collating sequence; FUNCTION MAX; FUNCTION ORD-MIN — §1985:VI.4.4.4 GR6; §1989:A.2.23.4 RV1; §1989:A.2.33.4 RV2
- `g85_bf12_05` — KEPT OUT — reads the native collating sequence; FUNCTION ORD; storage of an implementor-specified usage read through another view or copied unconverted; an operational sign the implementor represents — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1; §1985:VI.5.14.4 GR4; §1985:VI.5.14.4 GR3; §1985:VI.5.14.4 GR9; §1985:VI.5.12.4 GR4
- `g85_bf12_06` — KEPT OUT — reads the native collating sequence; FUNCTION ORD; storage of an implementor-specified usage read through another view or copied unconverted; an operational sign the implementor represents — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1; §1985:VI.5.14.4 GR4; §1985:VI.5.14.4 GR3; §1985:VI.5.14.4 GR9; §1985:VI.5.12.4 GR4
- `g85_bf40_05` — KEPT OUT — reads the native collating sequence; FUNCTION ORD-MAX — §1985:VI.4.4.4 GR6; §1989:A.2.32.4 RV2
- `g85_bf40_06` — KEPT OUT — reads the native collating sequence; FUNCTION ORD-MIN — §1985:VI.4.4.4 GR6; §1989:A.2.33.4 RV2
- `g85_f06_09` — KEPT OUT — reads the native collating sequence; FUNCTION ORD; FUNCTION CHAR — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1; §1989:A.2.9.4 RV2
- `g85_f08_06` — CLEARED (review round 1, R1-2) — made portable: L and T carry SIGN LEADING and SIGN TRAILING, so GR5a, not GR4, governs them, and the two legs that showed pieces of G1 and G2 now compare them in the program (`L POSITIONS OK`, `T POSITIONS OK`); the sign-carrying character is never read — §1985:VI.5.12.4 GR5a; GR5b; GR5c; GR6c
- `g85_f09_02` — KEPT OUT — SYNCHRONIZED slack and alignment — §1985:VI.5.13.4 GR2
- `g85_f12_02` — CLEARED (review round 2, R2-1) — made portable: R-SN, the one signed receiver, is SIGN LEADING SEPARATE; the test uses only format 2 ACCEPT (DATE, DAY, DAY-OF-WEEK, TIME), stored by the MOVE rules, and DISPLAYs only literals (the first round's reason, a hardware device and GR4, did not describe it) — §1985:VI.6.5.4 GR6; GR7; GR9; GR10; §1985:VI.5.12.4 GR6a
- `g85_f13_01` — KEPT OUT — DISPLAY UPON a hardware device — §1985:VI.6.10.4 GR2
- `g85_f33_04` — KEPT OUT — reads the native collating sequence; FUNCTION ORD-MAX — §1985:VI.4.4.4 GR6; §1989:A.2.32.4 RV2
- `g85_f33_05` — KEPT OUT — reads the native collating sequence; FUNCTION ORD-MIN — §1985:VI.4.4.4 GR6; §1989:A.2.33.4 RV2
- `g85_f34_02` — KEPT OUT — reads the native collating sequence; FUNCTION CHAR — §1985:VI.4.4.4 GR6; §1989:A.2.9.4 RV2
- `g85_f37_05` — KEPT OUT — reads the native collating sequence; FUNCTION ORD-MAX — §1985:VI.4.4.4 GR6; §1989:A.2.32.4 RV2
- `g85_f37_06` — KEPT OUT — reads the native collating sequence; FUNCTION ORD-MIN — §1985:VI.4.4.4 GR6; §1989:A.2.33.4 RV2
- `g85_f38_06` — KEPT OUT — reads the native collating sequence; FUNCTION ORD-MAX — §1985:VI.4.4.4 GR6; §1989:A.2.32.4 RV2
- `g85_redef_sign_views` — KEPT OUT — an operational sign the implementor represents — §1985:VI.5.12.4 GR4
- `l1c01_native_ordinal_positions` — KEPT OUT — reads the native collating sequence; FUNCTION ORD; FUNCTION CHAR — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1; §1989:A.2.9.4 RV2
- `l1c10_figurative_space_quote_zero_chars` — KEPT OUT — reads the native collating sequence; FUNCTION ORD (a rewrite of the ORD leg was tried and withdrawn: the inventory names the test as the witness of DOC-A.1-74, whose values are the ORD positions) — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `pb1023_write_advancing_count` — CLEARED (review round 1, R1-1) — made portable: N-PACK is PACKED-DECIMAL (was COMP-3); each LINAGE-COUNTER value re-derived from the 1985 text: OPEN 1, +3, +0, +2, +1 — §1985:VII.3.7.4 GR9d; GR9c.2; §1985:VII.4.7.3 SR4; SR5; §1985:VI.5.14.4 GR9
- `pb1054_renames_thru_binary_packed_span` — KEPT OUT — storage of an implementor-specified usage read through another view or copied unconverted; an operational sign the implementor represents — §1985:VI.5.14.4 GR4; §1985:VI.5.14.4 GR3; §1985:VI.5.14.4 GR9; §1985:VI.5.12.4 GR4
- `pb1279_redefines_within_occurs` — CLEARED — made portable: `MOVE SPACES TO U` is now the first statement, because L7 read GA(1,1), an item with no VALUE clause, as spaces and its initial value is undefined (GnuCOBOL left NUL) — §1985:VI.5.2.4 p1
- `pb141_close_forms` — KEPT OUT — the run goes on past a critical I-O status (status reading `continues`) — §1985:VII.1.3.5; §1985:C.2 item 43
- `pb243_display_all_literal` — KEPT OUT — DISPLAY of a symbolic-character; DISPLAY of the ALL form of a figurative word — §1985:VI.4.5.4 GR8; §1985:VI.6.10.4 GR1
- `pb3563_renames_thru_numeric_leaf_characters` — CLEARED — made portable: leg 5 shows R-B through the numeric-edited ED PIC ZZ9 and leg 11 shows the group-moved characters through the alphanumeric view RE-X — §1985:VI.6.10.4 GR1; §1985:VI.5.9.5 GR8; §1985:VI.6.19.4 GR5
- `pb5162_ord_numeric_edited_85` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `pb5209_all_subscript_reference_modified_85` — KEPT OUT — reads the native collating sequence; FUNCTION MAX; FUNCTION MIN — §1985:VI.4.4.4 GR6; §1989:A.2.23.4 RV1; §1989:A.2.27.4 RV1
- `pb5677_figurative_digit_to_noninteger_85` — CLEARED — made portable: NP is PACKED-DECIMAL (was COMP-3, no usage of the 1985 format) — §1985:VI.5.14.2; §1985:VI.5.14.4 GR9
- `pb5790-sign-separate-blank-when-zero-85` — CLEARED (review round 2, R2-2) — made portable: the DISPLAY of WE (SIGN LEADING, embedded, BLANK WHEN ZERO) is removed and WE is never read; every shown line is a SEPARATE sign or BLANK WHEN ZERO spaces — §1985:VI.5.12.4 GR5c; GR6c; §1985:VI.5.4.4 GR1; GR2
- `pb5845_linage_open_refused_85` — KEPT OUT — the run goes on past a critical I-O status (status reading `continues`) — §1985:VII.1.3.5; §1985:C.2 item 43
- `pb5882_io_status_1985_values` — KEPT OUT — the run goes on past a critical I-O status (status reading `continues`) — §1985:VII.1.3.5; §1985:C.2 item 43
- `pb5924-reference-format-85` — KEPT OUT — DISPLAY of a numeric item; program text past column 72 — §1985:VI.6.10.4 GR1; §1985:C.2 item 7
- `pb6019_argument_breach_text_85` — KEPT OUT — reads the native collating sequence; FUNCTION CHAR — §1985:VI.4.4.4 GR6; §1989:A.2.9.4 RV2
- `pb690_file_character_set_85` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `pb803_sign_default_representation_85` — KEPT OUT — an operational sign the implementor represents — §1985:VI.5.12.4 GR4
- `pb873_signed_argument_image_carried_formal` — KEPT OUT — an operational sign the implementor represents — §1985:VI.5.12.4 GR4

## Review round 1 (acct2-r19, FINDINGS 2 at eb4b6383cb)

`suite_status --edition 85`: `rows 781` at eb4b6383cb (measured in a detached checkout of that head), `rows 779` after
(accepted-uncleared 89 to 87); points 1006, NIST 6651, second compiler 0, transcription 0 unchanged.

- **R1-1** `pb1023_write_advancing_count` cleared: COMP-3 became PACKED-DECIMAL, every LINAGE-COUNTER line re-derived from the 1985
  text (lines above). It witnesses `1985-SR-VII.4.7.3-4`. GnuCOBOL 85: PASS (it failed to compile with COMP-3).
  **The sweep** of the other 63 kept-out tests for a reason a one-word rewrite removes (an implementor usage, a construct with an
  exact 1985 equivalent): `grep -v '^ *\*>' <file> | grep -o -i -E 'COMP(UTATIONAL)?-[0-9X]+|BINARY-[A-Z]+|POINTER|NATIONAL|SIGN IS|SIGN (LEADING|TRAILING)|SYNC[A-Z]*'`
  over each kept-out file finds no implementor usage left (but see round 2: the sweep looked only for one-word rewrites); the SIGN hits (pb803, pb873, g85_bf04_03, pb5790) each also read a sign
  no SIGN clause places (pb803 GN-V, pb873 SM), the native order (g85_bf04_03's MAX of nonnumeric literals) or an embedded leading
  sign's character (pb5790 WE), and the SYNC hit (g85_f09_02) is SYNCHRONIZED slack itself. No further test clears by a one-word rewrite.
- **R1-2** `g85_f08_06` cleared: GR5a governs L and T (each has a SIGN clause), not GR4; lines 52-53 became IF comparisons that
  DISPLAY a literal naming the outcome. It witnesses `1985-GR-VI.5.12.4-5`. GnuCOBOL 85: PASS. pb5790's reason now cites GR5c.
- **R1-3** the Area B quotation in `1985-SR-IV_7_2-p9`, `-p10`, `1985-GR-III_2-L4_3` and `pb5924-reference-format-85` now cites
  §1985:C.2 item 7 ("Area B occupies a finite number of character positions specified by the implementor", cite.py OK; the
  IV.7.2 text crosses the IV-41 page break, which cite.py does not join).
- **R1-4, the convention.** 1985 fixes no order and no contiguity in the native character set or the native collating sequence:
  the native character set is "The implementor-defined character set" (§1985:III.2 p179) and the native collating sequence "The
  implementor-defined collating sequence associated with the computer" (§1985:III.2 p180). Read for a rule that fixes either: the
  character set (§1985:IV.4.1, which names the characters and no order), the comparison of nonnumeric operands (§1985:VI.6.3.1.1.2,
  "a comparison is made with respect to a specified collating sequence of characters"), the class condition (§1985:VI.6.3.1.2,
  NUMERIC and the ALPHABETIC tests name characters, never a range), the CLASS clause and the alphabet-name (§1985:VI.4.5.4 GR4d,
  GR10, which take their THRU runs from the native set). None does. So the convention the ORD/CHAR/MAX/MIN keep-outs already use
  holds for CLASS THRU too: a THRU phrase of two alphanumeric literals holds for certain only its two end characters and excludes no
  other character for certain ("the contiguous characters in the native character set", §1985:VI.4.5.4 GR10); numeric literals
  name ordinal positions, whose run is fixed. The ORD-MAX and ORD-MIN keep-outs stay out (no fixed order to clear them on).
  Recorded in DESIGN-conformance-suite.md section 3.3.
  **The grep** (every `cases/` test accepted at 85 whose SPECIAL-NAMES holds a THRU or THROUGH phrase, run from `conformance-suite/cases`):
  `grep -l -i -E "^[^*]{6}[ ].*CLASS +[A-Z0-9-]+ +(IS +)?.*(THRU|THROUGH)|^[^*]{6} +\"[^\"]*\" +(THRU|THROUGH) +\"" -r --include=*.cob .`,
  kept where `accept:` names 85 and `portable: unverified` is absent: 13 portable tests, each decided below (each re-run at `--std 85`:
  `EXPECT: MATCH`; GnuCOBOL verdicts unchanged in the 85 and 2002 re-record).
  - `1985-GR-VI_6_3_1_2-p1` — H2/H3 ("09AG") now test HEXL, a class whose literal lists its sixteen characters; H1 reads only HEXD's ends.
  - `nested_special_names_inheritance` — X "1A9F" became "0A9F" (ends only); output unchanged.
  - `g85_f06_04` — WS-X "1A9F" became "0A9F"; the "1G9F" leg (G outside 0-9 and A-F) removed.
  - `1985-FMT-VI_4_5_2` — WS-A "1F9C" became "0F9A"; the "1G9C" leg removed.
  - `1985-GR-VI_4_5_4-10` — "EDCBA" became "EAEAE", "56789" became "59595"; the ABCDF, 45678 and ZY4X0 legs (a character outside a
    THRU run) removed; the ordinal legs (66, 68 THRU 66) stay, their runs are ordinal positions.
  - `1985-GR-VI_4_3_1-p1` — the class leg tests "F", not "C"; its ordering leg runs under STANDARD-1.
  - `1985-GR-IV_4_2_2_1_1-1` — DATA-7 and its COND-8 value "ABCA" became "ACCA".
  - `l1c30_thru_through_equivalent` — keeps D < B (both ends of the alphabet's run) and "0330" IS CL, adds IS NOT CL; the C < B,
    B < A and "0124" legs the native order decides are removed.
  - `pb3373_literal_lists_beside_the_residue` — the class leg tests W-H "F"; B > Y holds under every native set (Y is listed second).
  - `pb571_class_condition_one_table` — XD "0012" became "0099"; leg C is XD IS NOT DIGIT.
  - `pb655_post85_words_user_words` — X "ABC" became "ACA".
  - `pb845_national_bit_user_words` — Y "B" became "C".
  - `pb3153_inherited_special_names_words` — "7" became "9"; and the sweep found a sibling: the leg that showed the symbolic
    character at native ordinal 66 ("A" only where ordinal 1 is X"00") now compares X = PB3153B and DISPLAYs SYMBOLIC
    (§1985:VI.4.5.4 GR8).
  A nonnumeric relation condition, a SORT or MERGE key and a condition-name THRU range under the native order remain PB6853's sweep.
- **R1-5** `measurements.bucket_of` finds a diagnostic by its structure: the message follows the first `:<line>[:<column>]: error: `
  or `warning: `, whatever precedes is the name; a self-test arm holds a garbled name with a colon (`2H:x_:26: error: ...`).

## Review round 2 (acct2-r19b, at 5753e55f50)

`suite_status --edition 85`: `rows 779` at 5753e55f50 (accepted-uncleared 87), `rows 777` after (85); points 1006, NIST 6651,
second compiler 0, transcription 0 unchanged.

- **R2-1** `g85_f12_02` cleared (the only witness of `1985-GR-VI.6.5.4-6`): R-SN is SIGN LEADING SEPARATE; the reason block now
  derives the test from format 2 ACCEPT (§1985:VI.6.5.4 GR6, GR7, GR9, GR10). Wise Owl `EXPECT: MATCH`; GnuCOBOL 85 PASS.
- **R2-2** `pb5790-sign-separate-blank-when-zero-85` cleared (the only witness of `1985-SR-VI.5.12.3-1`), but not by the proposed
  `IF WE = -7`: with BLANK WHEN ZERO "the category of the item is considered to be numeric edited" (§1985:VI.5.4.4 GR2), so WE
  compares as a nonnumeric operand and -7 is "treated as though it were moved to an elementary alphanumeric data item"
  (§1985:VI.6.3.1.1.2 GR1): the outcome then rests on the implementor's sign character (GR5c), and Wise Owl printed nothing for that
  leg. WE stays declared and is stored but never read; its entry still witnesses SR1. Wise Owl `EXPECT: MATCH`. GnuCOBOL 85 FAIL,
  `compile: 'N' cannot have S in PICTURE string and BLANK WHEN ZERO`, cause `gnucobol-nonconformance` (§1985:VI.5.12.3 SR1), the
  adjudication already recorded.
- **The sweep, done as the reviewer did.** In a detached scratch checkout of 5753e55f50 `portable: unverified` was dropped from all 62
  kept-out tests at once and `generate.py --check` run (247 refusals); each test's refusals were read (summary kept at
  `E:\COBOL-coord\scratch\finish-wf_1731910d-60e-1\sweep2-sum.txt`). Besides g85_f12_02 and pb5790, no test's only refusal is a
  leg a rewrite removes: the collating-function tests (CHAR, ORD, MAX, MIN, ORD-MAX, ORD-MIN; 40) are refused on the function the
  test is about, so clearing one is a re-authoring under a fixed alphabet with every value re-derived; the six status-read-only
  tests read `continues` (or, for 1985-GR-VII_4_3_4-12, REVERSED); 1985-GR-IV_4_2_2_1_1_2-p1, g85_f13_01 and 1985-GR-X_1_3_3-p1
  test DISPLAY UPON a device, the leg the rule is about; 1985-SR-IV_7_2-p9, -p10, 1985-GR-III_2-L4_3 and pb5924 put text past
  column 72; 1985-GR-XV_1_2-p2's one lint refusal (DISPLAY W) hides its real reason, the debugging object time switch
  (§1985:XV.1.3.4), which the lint does not model; g85_bf03_04 and pb243 show symbolic characters and ALL figuratives; g85_f09_02
  (SYNCHRONIZED), g85_redef_sign_views, pb803, pb873, pb1054, g85_bf12_05 and g85_bf12_06 are about storage the implementor
  represents, in every refused leg.
