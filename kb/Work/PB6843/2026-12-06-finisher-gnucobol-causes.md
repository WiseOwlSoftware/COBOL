# PB6843 addendum 2026-12-06: the GnuCOBOL failures of the cleared tests, each with its cause

The finisher of branch `worktree-wf_730b9d1b-fff-1` (after merging origin/main f701b19f55) re-ran each GnuCOBOL 3.2 FAIL
among the 39 cleared tests that had no cause, and the three whose recorded cause was `non-portable-test`, at
`-std=cobol85` (`run.py --compiler gnucobol --editions 85 --test ... --keep`, WSL), and read each diff against the rule the
test names. Of the 39, **34 stay cleared and 5 are restored to `portable: unverified`**; 24 of the 58 now stay, not 19.

| test | GnuCOBOL at 85 | cause | rule |
|---|---|---|---|
| pb158_arith_precedence_spine | `R4=+000000512`, expected `+000000064` | gnucobol-nonconformance: `2 ** 3 ** 2` folded right to left | §1985:VI.6.2.3 GR2 "When the sequence of execution is not specified by parentheses, the order of execution of consecutive operations of the same hierarchical level is from left to right." |
| 1989-AR-A_2_2-p4 | "syntax error, unexpected ALL" at `FUNCTION MAX (T OF G1 (ALL))` | gnucobol-nonconformance: no ALL subscript (as g85_bf05_01, pb5209 recorded) | §1985:IV.4.3.8.2.3 SR7 "The subscript ALL may be used only when the subscripted identifier is used as a function argument"; §1989:A.2.2 p5 |
| pb5245_terminate_saved_next_group | `PAGE 1 LINE 20`, expected `PAGE 2 LINE 11` | gnucobol-nonconformance: LINE-COUNTER after a GENERATE is the printed line (5), never the NEXT GROUP integer (10), and the second ITEM prints on line 10 (probe with a SHOW after each GENERATE: `G PAGE 1 LINE 5`, `G PAGE 1 LINE 10`) | §1985:XIII.3.10.8 GR6a "If the former is less than the latter, then the RWCS places the NEXT GROUP integer into LINE-COUNTER as the final LINE-COUNTER setting." |
| pb5823_saved_next_group_fit_test | `PC 1 LC 3`, expected `PC 1 LC 8` (first GENERATE) | gnucobol-nonconformance: the same final LINE-COUNTER setting; cobc also warns "LINE PLUS 0 is not implemented", which §1985:XIII.3.15.3 SR1 allows | §1985:XIII.3.10.8 GR6a (above) |
| pb5125_relative_write_key_range_declarative | `ABOVE=00 HIGH`, expected `USE 3 FS=24` | **non-portable-test**: the ABOVE leg writes record 2147483648, past Wise Owl's boundary (docs/CONFORMANCE.md DOC-A.1-107) and inside GnuCOBOL's; the boundary is the implementor's | §1985:VIII.1.3.4 GRL2.3c "An attempt is made to write beyond the externally defined boundaries of a relative file. The implementor specifies the manner in which these boundaries are defined." |
| pb560_condition_value_is_the_value_clause_85 | "syntax error, unexpected Identifier" at `PIC 9(4) COMP-3` | **non-portable-test**: COMP-3 is no 1985 usage (kb/Work PB6852) | §1985:VI.5.14.3 SR3 "a USAGE clause specifying BINARY, COMPUTATIONAL, or PACKED-DECIMAL must be declared with a PICTURE character-string that describes a numeric item" (the format, §1985:VI.5.14.2, names no other) |
| g85_pb5856 | the same at `C4 PIC 9(4) COMP` ... `K4 PIC 9(4) COMP-3` | **non-portable-test** (recorded so; the clearing was wrong): COMP-3 (PB6852) | as pb560 |
| pb5677_figurative_digit_to_noninteger_85 | the same at `NP PIC 9(3)V99 COMP-3` | **non-portable-test** (recorded so; the clearing was wrong): COMP-3 (PB6852) | as pb560 |
| pb1279_redefines_within_occurs | line L7 shows GA(1,1) as two NUL bytes, expected two spaces | **non-portable-test** (recorded so; the clearing was wrong): `U` has no VALUE clause, so GA(1,1) is undefined | §1985:VI.5.15.6 GR1c "If the VALUE clause is not associated with a data item, the initial value of that data item is undefined." |

Every citation above passed `python scripts/spec/cite.py --check`. The four gnucobol-nonconformance tests are outside
the measured population (`measurements.population`: a header naming a `1985-` rule), so `measurements/gnucobol.json` has
no slot for their cause and the baseline holds only their FAIL; this addendum is their record. The other FAILs of the 34
already carry a cause there (pb391 §1985:VI.6.4.3; pb5789 x2 §1985:XIII.4.4.4 GR1; pb5894, pb5895 §1985:XIII.3.19.4 GR9;
pb5910 §1985:XIII.3.19.1).

The five restored tests keep their rewrites (each still passes on Wise Owl); their baseline entries were dropped, since
the suites no longer hold them. Sweep: six more suite-85 tests on main fail GnuCOBOL only on an implementor USAGE, two of
them with a wrong recorded cause; filed as kb/Work PB6852 (the lint arm that refuses it).

`suite_status.py --edition 85` on the merged tree: before `rows 734 · points 1006 · NIST 6649 · second compiler 0 ·
transcription 0`; after `rows 735 · points 1006 · NIST 6649 · second compiler 0 · transcription 0` (0 of 1778 tests with
no gnucobol verdict, 0 recorded failures with no cause, both readings).
