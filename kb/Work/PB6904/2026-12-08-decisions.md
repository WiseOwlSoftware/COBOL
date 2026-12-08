# PB6904 addendum 2026-12-08: the decision for each of the 69 tests

`suite_status --edition 85`: before `rows 791` (accepted-uncleared 99), after `rows 781` (accepted-uncleared 89); points 1006,
NIST 6651, second compiler 0 and transcription 0 unchanged. Five tests are cleared (ten rows leave the owed list), 64 are kept out.

**How each was decided.** The `portable: unverified` mark was dropped from all 69 and `generate.py --check` run (the one portability
lint, section 3.3 of DESIGN-conformance-suite.md): it refused 68 (63 on the lint itself, five more on the status reading, whose verdict `continues` means the run goes on
past a critical I-O status). Each refusal is a rule of the 1985 text that leaves the value to the implementor, so a test that
needed that value was either made portable by rewriting the leg (five tests, each verified by running WiseOwl at `--std 85`:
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

- `1985-GR-III_2-L4_3` — KEPT OUT — DISPLAY of a numeric item; program text past column 72 — §1985:VI.6.10.4 GR1; §1985:IV.7.2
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
- `1985-SR-IV_7_2-p10` — KEPT OUT — program text past column 72 — §1985:IV.7.2
- `1985-SR-IV_7_2-p9` — KEPT OUT — program text past column 72 — §1985:IV.7.2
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
- `g85_f08_06` — KEPT OUT — an operational sign the implementor represents — §1985:VI.5.12.4 GR4
- `g85_f09_02` — KEPT OUT — SYNCHRONIZED slack and alignment — §1985:VI.5.13.4 GR2
- `g85_f12_02` — KEPT OUT — an operational sign the implementor represents; ACCEPT from a hardware device — §1985:VI.5.12.4 GR4; §1985:VI.6.5.4 GR1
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
- `pb1023_write_advancing_count` — KEPT OUT — USAGE COMP-3, not in the 1985 USAGE format — §1985:VI.5.14.2
- `pb1054_renames_thru_binary_packed_span` — KEPT OUT — storage of an implementor-specified usage read through another view or copied unconverted; an operational sign the implementor represents — §1985:VI.5.14.4 GR4; §1985:VI.5.14.4 GR3; §1985:VI.5.14.4 GR9; §1985:VI.5.12.4 GR4
- `pb1279_redefines_within_occurs` — CLEARED — made portable: `MOVE SPACES TO U` is now the first statement, because L7 read GA(1,1), an item with no VALUE clause, as spaces and its initial value is undefined (GnuCOBOL left NUL) — §1985:VI.5.2.4 p1
- `pb141_close_forms` — KEPT OUT — the run goes on past a critical I-O status (status reading `continues`) — §1985:VII.1.3.5; §1985:C.2 item 43
- `pb243_display_all_literal` — KEPT OUT — DISPLAY of a symbolic-character; DISPLAY of the ALL form of a figurative word — §1985:VI.4.5.4 GR8; §1985:VI.6.10.4 GR1
- `pb3563_renames_thru_numeric_leaf_characters` — CLEARED — made portable: leg 5 shows R-B through the numeric-edited ED PIC ZZ9 and leg 11 shows the group-moved characters through the alphanumeric view RE-X — §1985:VI.6.10.4 GR1; §1985:VI.5.9.5 GR8; §1985:VI.6.19.4 GR5
- `pb5162_ord_numeric_edited_85` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `pb5209_all_subscript_reference_modified_85` — KEPT OUT — reads the native collating sequence; FUNCTION MAX; FUNCTION MIN — §1985:VI.4.4.4 GR6; §1989:A.2.23.4 RV1; §1989:A.2.27.4 RV1
- `pb5677_figurative_digit_to_noninteger_85` — CLEARED — made portable: NP is PACKED-DECIMAL (was COMP-3, no usage of the 1985 format) — §1985:VI.5.14.2; §1985:VI.5.14.4 GR9
- `pb5790-sign-separate-blank-when-zero-85` — KEPT OUT — an operational sign the implementor represents — §1985:VI.5.12.4 GR4
- `pb5845_linage_open_refused_85` — KEPT OUT — the run goes on past a critical I-O status (status reading `continues`) — §1985:VII.1.3.5; §1985:C.2 item 43
- `pb5882_io_status_1985_values` — KEPT OUT — the run goes on past a critical I-O status (status reading `continues`) — §1985:VII.1.3.5; §1985:C.2 item 43
- `pb5924-reference-format-85` — KEPT OUT — DISPLAY of a numeric item; program text past column 72 — §1985:VI.6.10.4 GR1; §1985:IV.7.2
- `pb6019_argument_breach_text_85` — KEPT OUT — reads the native collating sequence; FUNCTION CHAR — §1985:VI.4.4.4 GR6; §1989:A.2.9.4 RV2
- `pb690_file_character_set_85` — KEPT OUT — reads the native collating sequence; FUNCTION ORD — §1985:VI.4.4.4 GR6; §1989:A.2.31.4 RV1
- `pb803_sign_default_representation_85` — KEPT OUT — an operational sign the implementor represents — §1985:VI.5.12.4 GR4
- `pb873_signed_argument_image_carried_formal` — KEPT OUT — an operational sign the implementor represents — §1985:VI.5.12.4 GR4
