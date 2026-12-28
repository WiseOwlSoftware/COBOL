**2026-12-10 (second pass): R4-2, PB6904's three gaps and START on an indexed key are landed in `cobol_source.py`; each has a
self-test case and a sweep (`generate.py --check` over every test, GREEN at the end).**

- **R4-2 decided.** The standard bounds CHAR's argument: "The value of argument-1 must be greater than zero and less than or equal
  to the number of positions in the collating sequence" (§1989:A.2.9.3 AR2); under the native sequence that number, and CHAR's value
  ("the implementor determines the value", §1989:A.2.9.4 RV2), are the implementor's, and a shared position returns "the first
  literal specified for that character position in the ALPHABET clause" (§1989:A.2.9.4 RV1). So `_round_trip_holds` admits
  ORD (CHAR (n)) only for a literal n from 1 to the places the program fixes (at least 1), and CHAR (ORD (c)) only under an
  alphabet of literals with no ALSO phrase. Sweep: 2 tests refused (`func_expr_arg`, `1985-GR-III_2-p143`: an expression n and a
  CHAR (ORD) pair under the native sequence); both now declare `ALPHABET ISO-SEQ IS STANDARD-1`, Wise Owl PASS, GnuCOBOL verdicts
  unchanged. Self-test `case_collating_round_trips_hold_under_a_sequence_that_fixes_their_places` and the edited
  `case_collating_functions_pass_results_no_sequence_changes`.
- **A symbolic character through a MOVE** (`_symbolic_holders`, shared by every lookup): the receiver of a MOVE, STRING, INSPECT
  REPLACING or INITIALIZE REPLACING that puts a symbolic character in is judged as the symbolic character itself. A symbolic
  character defined IN an alphabet of literals that lists its place, or in STANDARD-1/2, is no longer the native set's
  (§1985:VI.4.5.4 GR8). Sweep: 2 tests refused; `1985-SR-VI_1_3_3-p1` now tests `IF B1 = BANG` and `IF B2 = ALL BANG` (Wise Owl and
  GnuCOBOL PASS), `g85_f06_04` is portable by the IN phrase.
- **A CLASS clause's THRU range** (`_class_ranges_of_characters`): the range is "the contiguous characters in the native character
  set" (§1985:VI.4.5.4 GR10), and no program collating sequence changes that, so it is refused unless both bounds lie in one run
  ASCII and EBCDIC keep side by side (the numerals; A-I, J-R, S-Z; a-i, j-r, s-z). Section 3.3 of the design doc states the
  convention this rests on (the review-round-1 answer, `2026-12-11-review-round-1.md`). Sweep: 0 tests refused.
- **An item read and never written** (`initialization_issues`): an elementary WORKING-STORAGE item with no VALUE (and none above it)
  that only a DISPLAY or a MOVE sender mentions has an undefined initial value (§1985:VI.5.2.4 p1). FILE STATUS, RELATIVE KEY and
  DEPENDING items, REDEFINES, RENAMES, OCCURS, EXTERNAL items, condition-name SETs and function arguments are not judged. The
  statements are read in text order, so an item written only by a paragraph that runs before the read is counted as written when
  it is written anywhere, and one written textually first but run later is missed (stated in its docstring). Sweep: 0 tests
  refused after the exclusions above (8 refusals in 6 tests before them, all false: condition-name SETs, a function argument, a
  renamed span).
- **START on an indexed file** (`_start_reads`): an ordering relation on a nonnumeric key compares "according to the collating
  sequence of the file" (§1985:IX.4.7.4 GR4), which a PROGRAM COLLATING SEQUENCE does not change. Refused unless the values the
  program puts in the key's storage (`_key_values`, rebuilt in review round 1) sort alike in ASCII and EBCDIC
  (`_orders_alike_in_ascii_and_ebcdic`: a numeral against a numeral, a capital against a capital, a space against anything).
  Sweep: 21 refusals in 11 tests with the plain rule, 0 with the key-value rule (every one of those tests keeps like against like
  at each key position). An EQUAL START, a START with no KEY phrase and a relative file's START are by value.

R4-3 (SEARCH ALL) was landed in the first pass; the scan command is `python conformance-suite/harness/generate.py --check`, whose
refusals are the sweep. Status `landed`.
