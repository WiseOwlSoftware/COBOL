# PB6843 addendum 2026-12-07: the lint judges where a value's bytes came from; the 1989 rows join the 85 population

Finisher round 2 of branch `worktree-wf_730b9d1b-fff-1` (review round 1 FINDINGS, after merging origin/main f5da88ada3).

## R1-1: a computational value read from another description's bytes is not portable

Routing a COMPUTATIONAL, BINARY or PACKED-DECIMAL item (or a signed one whose sign is not separate) through an edited item
shows its VALUE, which is portable only while its own description writes it: its representation is the implementor's
(§1985:VI.5.14.4 GR3, GR4; §2023:13.18.60.4 GR4, GR6). `cobol_source._StorageFlow` (one reader, used by the lint
`storage_issues` and by `data_items`, so `rewrite.py` no longer offers such an item for routing) marks an item whose bytes
may be written another way: another entry describes its storage (REDEFINES either way, a file's records, SAME RECORD AREA),
a 66-level entry renames a span or group holding it, or a statement writes it as characters (MOVE to a group holding it or
from a group to it, §1985:VI.6.19.4 GR5; READ/RETURN INTO; ACCEPT; INSPECT REPLACING/CONVERTING; WRITE/REWRITE/RELEASE FROM).
INITIALIZE and MOVE CORRESPONDING write by the item's own description (§1985:VI.6.17.4 GR2) and are not such writes. Any
reference to a marked item is refused. A MOVE whose operands may share storage and are not one entry is refused as well:
its result is undefined (§1985:VI.6.4.5; §2023:14.6.10 GR1). Self-tests: `selftests/cobol_source` six `storage_` cases,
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

- before (dc56cc9d5d): `=== SUITE 85: INCOMPLETE — rows 735 · points 1006 · NIST 6649 · second compiler 0 · transcription 0 ===` (0 of 1778 unrecorded)
- after: `=== SUITE 85: INCOMPLETE — rows 744 · points 1006 · NIST 6651 · second compiler 0 · transcription 0 ===` (0 of 1961 unrecorded)

The rows and NIST terms rose because 20 tests left the portable suite (18 swept, pb6019 x2).
