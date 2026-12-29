# PB6843 addendum 2026-12-07: the lint judges where a value's bytes came from; the 1989 rows join the 85 population

Finisher round 2 of branch `worktree-wf_730b9d1b-fff-1` (review round 1 FINDINGS, after merging origin/main 33a78adb00).

## R1-1: a computational value read from another description's bytes is not portable

Routing a COMPUTATIONAL, BINARY or PACKED-DECIMAL item (or a signed one whose sign is not separate) through an edited item
shows its VALUE, which is portable only while its own description writes it: its representation is the implementor's
(§1985:VI.5.14.4 GR3, GR4). `cobol_source._StorageFlow` (one reader, used by the lint
`storage_issues` and by `data_items`, so `rewrite.py` no longer offers such an item for routing) marks an item whose bytes
may be written another way: another entry describes its storage (REDEFINES either way, a file's records, SAME RECORD AREA),
a 66-level entry renames a span or group holding it, or a statement writes it as characters (MOVE to a group holding it or
from a group to it, §1985:VI.6.19.4 GR5; READ/RETURN INTO; ACCEPT; INSPECT REPLACING/CONVERTING; WRITE/REWRITE/RELEASE FROM).
INITIALIZE and MOVE CORRESPONDING write by the item's own description (§1985:VI.6.17.4 GR2) and are not such writes. Any
reference to a marked item is refused. A MOVE whose operands may share storage and are not one entry is refused as well:
its result is undefined (§1985:VI.6.4.5). Self-tests: `selftests/cobol_source` six `storage_` cases,
among them the must-accept case (an item written only arithmetically, INITIALIZE, MOVE CORRESPONDING).

The sweep (`generate.py --check` over every `cases/` test with the new rule) refused 18 tests; each has
`portable: unverified` restored and its GnuCOBOL baseline entry dropped:

| test | reason |
|---|---|
| pb1054_renames_thru_binary_packed_span (this branch) | R2B written by a group MOVE; RB inside RENAMES spans |
| pb1910_overlap_in_place_move (this branch) | AP etc. PACKED under REDEFINES; overlapping MOVEs |
| pb1759_high_value_record_round_trip_85 (this branch) | SB/IB in records moved HIGH-VALUES; RN in a shared record area |
| pb1907_overlap_move | MOVE R1 TO R2: overlapping operands |
| pb394_sending_value_evaluated_once_85 | MOVE W-G TO G2: G2 inside W-G |
| pb5782_numeric_control_signed_zero | K2 PACKED written through K2-X (REDEFINES) |
| pb970_image_carried_binary_packed_argument | RP under REDEFINES |
| pb5132-numeric-embedded-sign-with-group-1985 | SE signed, REDEFINES |
| l1c01_group_start_coincident | G1 COMP under REDEFINES (its layout) |
| g85_redef_sign_views, redef_sign_views | FS signed, REDEFINES |
| 1985-GR-VI_5_14_4-8 | ID2 written by a group MOVE |
| 1985-GR-VI_5_14_4-9 | GB-1 written by a group MOVE |
| 1985-GR-VI_6_3_1_2-p1 | S3 signed, redefined by S3X |
| g85_f12_02 | R-SN written by an ACCEPT of its group |
| pb3512_group_sender_national_bit_slice, pb3512_numeric_sender_national_slice | N6 national written by a group MOVE |
| pb3562_group_move_function_values | GB written by a group MOVE |

## R1-4: the 85 population is the tests naming a row of the 85 catalog

`measurements.population` took only `1985-` rule ids; the 85 catalog (`Edition.rules`, the inventory's rows) also holds the
1989 amendment's 252 `1989-` rows. It now reads the catalog's ids: the population went from 1778 to 1961 tests. GnuCOBOL 3.2
(`run.py --compiler gnucobol --editions 85`, WSL) ran the 183 new tests and l1c04: PASS 157, FAIL 27. `measurements.CITATION`
accepts `§1989:` (the amendment is the 85 edition's text). Causes recorded (every citation `cite.py --check` OK):

- gnucobol-nonconformance, no ALL subscript in a function argument, §1985:IV.4.3.8.2.3 SR7: 1989-AR-A_2_2-4, 1989-AR-A_2_2-p4,
  g85_bf05_05..09, g85_bf40_02, g85_bf40_03, g85_bf40_08, g85_bf42_01..03, g85_f33_08, pb1000_present_value_rate_near_minus_one,
  pb1565_variadic_exact_argument_list, pb5833-all-refmod-alphanumeric-max-min-85 (17).
- gnucobol-nonconformance, refuses reference modification of MIN of alphanumeric arguments, §1985:IV.4.3.8.3.3 SR2 (MIN's
  type follows its arguments, §1989:A.2.27.1): 1989-GR-A_2_27_1-T1_1, -T1_2.
- gnucobol-nonconformance, CHAR ignores the program collating sequence (returns X"00"), §1989:A.2.9.1: 1989-RV-A_2_9_4-1,
  g85_f06_09, g85_f34_02.
- gnucobol-nonconformance, ORD ignores the program collating sequence, §1989:A.2.31.1: g85_bf03_08. Lead: its ORD-D leg (69)
  counts the native characters before "A", the native set's, a portability question the lint does not see.
- gnucobol-nonconformance, year 10000 refused (the 1989 module bounds the year below only), §1989:A.2.16.3 AR1:
  pb5130_integer_date_year_10000_85.
- gnucobol-nonconformance, currency string content refused, §1989:A.2.30.3 AR1: pb5161_numval_c_currency_content_85.
- non-portable-test, an argument breach makes "the result of the reference to the function-identifier" undefined
  (§1989:A.2.2 p5): pb6019_argument_breach_85, pb6019_argument_breach_text_85. Both restored to `portable: unverified`, their
  headers' citation corrected from §1989:A.2.2 p3 (the quoted text is §1989:A.1.2.2) to §1989:A.2.2 p5.

## suite_status --edition 85

- before (edf186f966): `=== SUITE 85: INCOMPLETE — rows 735 · points 1006 · NIST 6649 · second compiler 0 · transcription 0 ===` (0 of 1778 unrecorded)
- after: `=== SUITE 85: INCOMPLETE — rows 744 · points 1006 · NIST 6651 · second compiler 0 · transcription 0 ===` (0 of 1961 unrecorded)

The rows and NIST terms rose because 20 tests left the portable suite (18 swept, pb6019 x2).

## Review round 2 (finisher round 2 of the R2 findings)

- **R2-1, R2-5 (one mechanism):** `_StorageFlow` now records every copy without conversion as a `_Transfer` and carries
  them to a fixed point (`_settle`), both ways: an item of any description that receives the bytes of an item whose
  representation is the implementor's (or of one already foreign) is refused where it is read ("an item holding bytes
  whose representation is the implementor's"). The copies: a MOVE with a group operand or a reference-modified sender,
  READ/RETURN INTO, WRITE/REWRITE/RELEASE FROM, a MOVE CORRESPONDING pair with a group in it (§1985:VI.6.4.3 GR2), an
  UNSTRING into a group, a STRING of a group, ACCEPT, INSPECT REPLACING/CONVERTING, a CALL whose callee in the
  compilation group describes the argument another way (§1985:X.5.2.4 GR13, both ways BY REFERENCE), and the entries
  of one shared area (REDEFINES, a file's records, SAME RECORD AREA). The 66-level RENAMES rule is the flow's too (a
  span is a group operand), so `_Tree.representation_elsewhere` is deleted. Self-tests:
  `case_storage_bytes_flow_out_of_a_representation`, `case_storage_other_copies`.
- **R2-3:** a copy between two identical layouts (PICTURE, usage, SIGN, SYNCHRONIZED, OCCURS item for item; COMP and
  COMPUTATIONAL one usage) maps item to twin and passes only a foreign value; a shared area counts only when another
  of its descriptions is written (a VALUE clause, a name a procedure division names, a READ of its file). The
  receiver of a MOVE is a write, not a read. 1985-GR-VI_5_14_4-8 and -9 are back in the 85 suite: Wise Owl (run.py
  --compiler wiseowl, this tree's Debug build) PASS 2 of 2; GnuCOBOL 3.2 -std=cobol85 (WSL) PASS 2 of 2, their baseline
  PASS restored.
- **R2-2:** `collating_issues` refuses ORD, CHAR, and ORD-MAX, ORD-MIN, MAX, MIN of arguments not all numeric, wherever
  the result goes, unless the unit's sequence fixes the place read (STANDARD-1 or STANDARD-2; an alphabet of literals
  for literals of the characters it lists before its first THRU or numeric literal, §1985:VI.4.5.4 GR4d). The DISPLAY
  lint's collated class is gone: CHAR's and MAX's results are alphanumeric there, their place is this rule's.
  Self-test `case_collating_functions_are_portable_only_under_a_fixed_sequence` (must-accept: ORD('B'), CHAR(3), MAX
  and ORD-MIN of listed literals under `ALPHABET AL IS 'C' 'B' 'A'`; must-refuse: the g85_bf03_08 shape, ORD('D')).
- **R2-4:** RENAMES THRU is §1985:VI.5.11.4 GR1, without THRU GR2; the 2023 wording is gone with the method that quoted it.
- **R2-6:** `rewrite.probe_runner` raises on any non-zero run, a timeout (124) or an abend after partial output included.
- **R2-7:** `account.main_checkout`, `prune_worktrees.survey` and `land_lane` read the common dir through
  `gate_slot.git_common_dir`.

The sweep (every `cases/` test, the lint at 3cca270c88 against this one, `generate.main(["--check"])` with each test
judged whatever its `portable` field): 57 tests newly refused, each restored to `portable: unverified` and its GnuCOBOL
85 baseline entry dropped (56; pb3587 accepts no 85); 2 newly admitted (the R2-3 witnesses above). Five older
`portable: unverified` tests the new lint no longer refuses (intrinsic_max_collating, pb1175_table_sort_shared_storage,
pb178_convert_any_redefines_group, pb560_condition_value_is_the_value_clause_85,
pb6259_options_initialize_alias_index_float) carried the marker before this branch, so they stay unverified until a
verification of their own. The 57:

- `1985-GR-III_2-p143` (85): FUNCTION CHAR: collating sequence; FUNCTION ORD: collating sequence
- `1985-GR-III_2-p180` (85): FUNCTION ORD: collating sequence
- `1985-GR-III_2-p6` (85): FUNCTION CHAR: collating sequence; FUNCTION ORD: collating sequence
- `1985-GR-III_2-p7` (85): FUNCTION CHAR: collating sequence; FUNCTION ORD: collating sequence
- `1985-GR-IV_4_3_1_2-p6` (85): FUNCTION ORD: collating sequence
- `1989-GR-A_2_23_1-T1_1` (85): FUNCTION MAX: collating sequence; FUNCTION MIN: collating sequence
- `1989-GR-A_2_23_1-T1_2` (85): FUNCTION MAX: collating sequence
- `1989-GR-A_2_27_1-T1_1` (85): FUNCTION MIN: collating sequence
- `1989-GR-A_2_27_1-T1_2` (85): FUNCTION MIN: collating sequence
- `1989-GR-A_2_31_1-p1` (85): FUNCTION CHAR: collating sequence; FUNCTION ORD: collating sequence
- `1989-GR-A_2_32_1-p1` (85): FUNCTION ORD-MAX: collating sequence
- `1989-GR-A_2_33_1-p1` (85): FUNCTION ORD-MIN: collating sequence
- `1989-GR-A_2_4-p1` (85): FUNCTION CHAR: collating sequence; FUNCTION MIN: collating sequence; FUNCTION ORD: collating sequence
- `1989-GR-A_2_9_1-p1` (85): FUNCTION CHAR: collating sequence; FUNCTION ORD: collating sequence
- `1989-RV-A_2_9_4-2` (85): FUNCTION CHAR: collating sequence
- `func_expr_arg` (2014, 85): FUNCTION CHAR: collating sequence; FUNCTION ORD: collating sequence
- `g85_bf03_05` (85): FUNCTION ORD: collating sequence
- `g85_bf03_06` (85): FUNCTION ORD: collating sequence
- `g85_bf03_07` (85): FUNCTION ORD: collating sequence
- `g85_bf04_03` (85): FUNCTION MAX: collating sequence
- `g85_bf04_07` (85): FUNCTION MAX: collating sequence; FUNCTION ORD-MAX: collating sequence
- `g85_bf05_01` (85): FUNCTION MAX: collating sequence; FUNCTION ORD-MIN: collating sequence
- `g85_bf12_05` (85): FUNCTION ORD: collating sequence; XB: holds implementor bytes
- `g85_bf12_06` (85): FUNCTION ORD: collating sequence; XB: holds implementor bytes; XC: holds implementor bytes; XU: holds implementor bytes
- `g85_bf40_05` (85): FUNCTION ORD-MAX: collating sequence
- `g85_bf40_06` (85): FUNCTION ORD-MIN: collating sequence
- `g85_bf42_01` (85): FUNCTION ORD-MAX: collating sequence
- `g85_bf42_02` (85): FUNCTION ORD-MIN: collating sequence
- `g85_f33_04` (85): FUNCTION ORD-MAX: collating sequence
- `g85_f33_05` (85): FUNCTION ORD-MIN: collating sequence
- `g85_f37_05` (85): FUNCTION ORD-MAX: collating sequence
- `g85_f37_06` (85): FUNCTION ORD-MIN: collating sequence
- `g85_f38_06` (85): FUNCTION ORD-MAX: collating sequence
- `l1c01_alnum_literal_characters` (2002, 85): FUNCTION ORD: collating sequence
- `l1c01_native_ordinal_positions` (85): FUNCTION CHAR: collating sequence; FUNCTION ORD: collating sequence
- `l1c05_coded_character_values` (85): FUNCTION ORD: collating sequence
- `l1c10_figurative_space_quote_zero_chars` (85): FUNCTION ORD: collating sequence
- `l1c20_occurs_usage_per_occurrence` (2002, 2014, 2023, 85): X: holds implementor bytes
- `pb1542_code_set_unrepresentable_85` (85): FUNCTION ORD: collating sequence
- `pb190_reverse_argument_shapes` (2002, 85): W-IMG: holds implementor bytes. It does not print the same everywhere
  (review R3-4): its group G2 is X(3) and S9(4) COMP-5, five positions only when the binary item takes 2 bytes, which
  is the implementor's; with 4 bytes G2 is 7 positions and REVERSE(G2)'s first position is G2's seventh, not the fifth
  W-IMG keeps, so it prints GRP=R1-FAILS. COMP-5 is no 1985 usage either (§1985:VI.5.14.2 names BINARY, COMPUTATIONAL,
  DISPLAY, INDEX and PACKED-DECIMAL; PB6852), so its 85 row RV-15.78.4-1 rests on an extension.
- `pb3587_content_group_formal_usage_values` (2002, 2014, 2023): LB: value read from bytes written another way; LM: value read from bytes written another way
- `pb430_gr4_no_conversion` (85): WS-GA: holds implementor bytes; WS-GB: holds implementor bytes; WS-IMG1: holds implementor bytes; WS-IMG2A: holds implementor bytes; WS-RA: holds implementor bytes; WS-RB: holds implementor bytes
- `pb4978_debug_all_subscript_85` (85): FUNCTION MAX: collating sequence
- `pb5162_ord_numeric_edited_85` (85): FUNCTION ORD: collating sequence
- `pb5209_all_subscript_reference_modified_85` (85): FUNCTION MAX: collating sequence; FUNCTION MIN: collating sequence
- `pb5833-all-refmod-alphanumeric-max-min-85` (85): FUNCTION MAX: collating sequence; FUNCTION MIN: collating sequence
- `pb5886_integer_term_shapes` (2002, 2014, 2023, 85): FUNCTION MAX: collating sequence; FUNCTION ORD: collating sequence
- `pb5889_run_time_check_85` (85): FUNCTION ORD: collating sequence
- `pb5891_polynomial_integer_arguments` (2014, 2023, 85): FUNCTION CHAR: collating sequence
- `pb5915_line_delimited_rewrite_medium_85` (85): HE: holds implementor bytes; HL: holds implementor bytes
- `pb690_file_character_set_85` (85): FUNCTION ORD: collating sequence
- `pb690_report_line_byte_image_85` (2002, 85): FUNCTION ORD: collating sequence
- `g85_bf03_03` (85): FUNCTION ORD: collating sequence
- `g85_bf03_08` (85): FUNCTION ORD: collating sequence
- `g85_f06_09` (85): FUNCTION CHAR: collating sequence; FUNCTION ORD: collating sequence
- `g85_f34_02` (85): FUNCTION CHAR: collating sequence
- `pb1557_full_alphabet_ordinals_85` (85): FUNCTION CHAR: collating sequence; FUNCTION ORD: collating sequence

suite_status --edition 85: before (3cca270c88) `rows 744 · points 1006 · NIST 6651 · second compiler 0 · transcription 0`;
after `=== SUITE 85: INCOMPLETE — rows 791 · points 1006 · NIST 6651 · second compiler 0 · transcription 0 ===` (0 of 1961
unrecorded). The rows term rose by the rows only the withdrawn tests witnessed.

## Review round 3 (finisher round 3 of the R3 findings)

- **R3-1:** `collating_issues` passes a result no collating sequence changes: ORD of CHAR and CHAR of ORD, the inner the
  outer's whole argument (inverses, §1989:A.2.9.1 p1, §1989:A.2.31.4 RV1; the pair cancels, the inner one's own
  argument is judged by itself, so ORD(CHAR(ORD("A"))) is still refused); a comparing function of one argument (no ALL
  subscript), or of arguments equal once the shorter is extended with spaces (§1985:VI.6.3.1.1.2 GRL2.2; a tie returns
  the leftmost, §1989:A.2.32.4 RV3), each an alphanumeric literal or a level-1/77 elementary WORKING-STORAGE item that
  only its VALUE clause sets (`_constant_values`: named nowhere in a procedure division but inside a function's
  argument list, not REDEFINES, RENAMES, OCCURS, EXTERNAL or GLOBAL, declared once); and a comparing function whose
  arguments are all numeric, a nested numeric function's result now numeric in `_argument_classes`
  (`_NUMERIC_FUNCTIONS`, §1989:A.2.3 GR2, GR3). Self-test `case_collating_functions_pass_results_no_sequence_changes`:
  must-accept ORD(CHAR(34)), ORD(CHAR(66 / 2 + 1)), CHAR(ORD("A")), CHAR(ORD(C)), one-argument ORD-MAX, MAX, MIN,
  ORD-MIN(TE(2)), ties X "AB" and X Y "AB ", MAX(MAX(1 9) 4), MIN(ORD-MAX(3 1) R), ORD-MAX(LENGTH(X) 2); must-refuse
  ORD("A"), CHAR(66) displayed, MAX("A" "B"), ORD-MAX(X Z), ORD of a reference-modified CHAR, ORD(CHAR(ORD("A")))'s
  inner ORD, ORD-MAX(TE(ALL)), a tie with an item a MOVE writes, MAX("A" CHAR(66)).
  Re-admitted (the `portable: unverified` marker removed, their 85 GnuCOBOL baseline entries restored as main held
  them): `g85_bf42_01`, `g85_bf42_02`, `func_expr_arg` (85 and 2014), `1985-GR-III_2-p143`. Wise Owl (`run.py --compiler
  wiseowl`, this tree's Debug build, every edition each accepts): PASS 5 of 5. GnuCOBOL 3.2 `-std=cobol85` (WSL):
  p143 PASS; g85_bf42_01, g85_bf42_02 and func_expr_arg FAIL, "syntax error, unexpected ALL" at the ALL subscript
  (§1985:IV.4.3.8.2.3 SR7, GnuCOBOL's; the bf42 pair's measurement already carries that cause), the verdicts main's
  baseline held.
  The lint over all of `cases/` against e40cbdf5a9 (collating_issues per file): no file gained a refusal; 28 files
  lost every collating refusal and 17 lost some. Of the 28, the four above are the only tests this branch had
  withdrawn; the other 24 carried `portable: unverified` before this branch and stay so (pb60_numvalf_native_channels,
  pb617-integer-expr-literal-sum, pb251_implementor_defined_argument, pb251_numval_native_value_fixed,
  pb3514_function_result_device_form_abs, pb3514_function_result_device_form_folded_wide,
  pb60_numval_standard_decimal, pb3951_length_of_numeric_function_result, pb4622_selection_lands_the_selected_argument_kind
  and its _below_2002, pb4753_negation_and_even_median_beside_a_float_item_land_by_the_binary64, pb4924 and its
  _below_2002, pb6749_wide_nested_call_past_the_wide_form, message-tag-refused-ord-max-argument,
  message-tag-refused-ord-min-argument, pb248 x3, r03_hexadecimal_national_and_boolean_literals,
  w73a-hex-national-literal-non-hex-digit, g2fni01_paren_after_function_is_its_argument_list,
  pb1-integer-arg-numeric-edited, pb3268_function_value_lane_matrix). Of the 70 tests the branch withdrew, the four are
  the only ones the whole lint (display, storage, collating) now clears, beside pb6019_argument_breach_85, withdrawn in
  round 1 for its GnuCOBOL cause, not the lint. `generate.py --check` GREEN, so no suite test changed state silently.
- **R3-2:** filed as PB6853 (a nonnumeric ordering relation, a SORT or MERGE key and an alphanumeric THRU range under the
  native sequence; read-only estimate 157 of the 2261 85-suite tests, an upper bound).
- **R3-3:** the comparing-function comment and the design doc cite §1989:A.2.23.4 RV1 (cite.py OK).
- **R3-4:** pb190's reason above.

suite_status --edition 85: before (e40cbdf5a9) `rows 791 · points 1006 · NIST 6651 · second compiler 0 · transcription
0`; after `=== SUITE 85: INCOMPLETE — rows 788 · points 1006 · NIST 6651 · second compiler 0 · transcription 0 ===`
(the rows 1989-FMT-A.2.32.2, 1989-FMT-A.2.33.2 and 1985-GR-III.2-p143 have their witness back).
