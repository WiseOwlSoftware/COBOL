## Entry 4464 — 2026-12-06 19:15 PST — PB6844: the 28 tests of the 85 residue with a non-portable text, each decided

Measured at 2e21b8ada5: `suite_status.py --edition 85` read `rows 782 · points 1006 · NIST 6660 · second compiler 0 · transcription 0`
(accepted-uncleared 85). After: `rows 763` (accepted-uncleared 66), the other terms unchanged. Seven of the 28 tests are cleared and
21 stay `portable: unverified` on purpose; `kb/Work/PB6844/2026-12-06-decision-per-test.md` records each test's decision and the row ids
owed to Stage 3 (PB4697).

**Re-probe.** Each of the 28 was read against its header and rules to see what it observes. Ten observe the right margin itself (text
past column 72 is the point, so a re-flow would delete the observation), six more observe a DISPLAY UPON device, four a symbolic
character's or ALL form's native representation, one DEBUG-LINE's content. These 21 are decision (3). The other seven cleared:

- Three lint mismodels, all 2002 readings applied to 85 text. `PIC N99` under `CURRENCY SIGN IS "N"` was read as national
  (§1985:VI.4.5.4 GR11 lets the currency sign be any character but the listed ones): `picture_class` now removes the unit's currency
  symbols (`currency_symbols`) and a picture holding one is numeric-edited. `INDEXED BY OBJECT` made the table item an object reference:
  `_usage_class` read every word of the entry, and `_is_clause_word` held OBJECT as a clause word whatever followed; the names a
  REDEFINES, RENAMES or INDEXED BY clause takes are now excluded and OBJECT is a clause word only before REFERENCE. `X(L1G2N)` in a
  library text was one PICTURE token, so `COPY ... REPLACING ==L1G2N== BY ==3==` never reached the word; parentheses are always text
  words (§1985:III.2 GRL4.1), and `replace_text` now replaces a matching one-word pair inside a picture's parentheses.
- Four tests turned portable. `pb3390_integer_lists_beside_the_residue` compares each symbolic character with its literal and
  DISPLAYs `BCD`; `1985-GR-IV_4_2_2_1_1-1` moves its symbolic character to an item and compares (`.out` line 3 is `SYM-3`);
  `1985-GR-IV_6_2_1-p1` and `1985-GR-IV_4_2_2_1_2-1` drop an incidental UPON (the mnemonic-names stay declared); `gl2m2_copy_resultant_spacing_85`
  shows its numeric item through a numeric-edited one (its header said `B=123456`, its `.out` `B=123.456`).
- GnuCOBOL at `-std=cobol85` (WSL, cobc 3.2.0) found one test defect on the way: `1985-GR-IV_4_2_2_1_1-1` displayed a group with no VALUE
  (` X ` against NUL-X-NUL), so `MOVE SPACES TO TAB-9` now precedes its SET. `pb5173_currency_sign_n_at_85` FAILs there
  (`invalid character 'N' in currency symbol`), the recorded `gnucobol-nonconformance` (§1985:VI.4.5.4 GR11).

**Tests.** `run.py --compiler wiseowl` over the seven at 85: PASS 7. `run.py --compiler gnucobol --editions 85`: PASS 6, FAIL 1 (above);
`measurements.py record` for the four in the catalog population; `coverage.py --record --edition 85`; `generate.py --check` GREEN.
Self-tests added in `selftests/cobol_source/test_cobol_source.py`: a currency symbol is no national picture symbol, an index-name
spelled OBJECT is no object reference, COPY REPLACING reaches a word inside picture parentheses; `self_tests.py` for that file GREEN.

**Self-review.** Architecture: the lint fixes sit in `cobol_source.py` beside the rules they read, no second copy; the design doc's
§3.3 bullet states them. Full code: a REPLACING operand of more than one token still cannot match inside a picture (a one-word pair is
the only form the 1985 text-word rule reaches there); a `CURRENCY SIGN ... WITH PICTURE SYMBOL` clause (2002) takes its last literal.
Duplication: none. Performance: `_replace_in_picture` runs only on PICTURE tokens holding a parenthesis.

**Review round 1.** `pb3390`'s first rewrite compared each symbolic character, a figurative constant (§1985:III.2), with a literal,
so no relation referenced a variable against §1985:VI.6.3.1.1 p3 (WiseOwl warned COBOL7609). It now moves SC-B, SC-C and SC-D into the
group `W-BCD` and compares the group with `"BCD"`; dropping `IN AL-LIT` still prints `NOT BCD` (run_probe.py). The sweep of every cleared
85 test for a relation of two constants (a scan, then each hit compiled for COBOL7609) found three more incidental ones, rewritten the
same way: `pb793_code_name_alphabets_85` (four), `l1c11_key_native_collating_default` and `nested_special_names_inheritance`, each now
compiling with no COBOL7609. The lint's name reading is now general: a word in any name slot of a data description clause
(`_NAME_SLOTS`: OCCURS DEPENDING ON, ASCENDING/DESCENDING KEY IS, INDEXED BY, REDEFINES, RENAMES ... THRU and the report and later
clauses) is a user word, and a contained unit reads its containers' Configuration Section (§1985:VI.4.2, §1985:VI.4.5.4 GR1):
`source_units` records each unit's container, and `configuration_environment` gives the CURRENCY SIGN, symbolic characters, collating
sequence and the mnemonic-names `device_accepts` reads. No more tests clear by it (`clear.py` over the 53 folders: 0 of 79).

