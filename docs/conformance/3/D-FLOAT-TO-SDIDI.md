- **D-FLOAT-TO-SDIDI — Floating-point data item → standard-decimal intermediate data item: the conversion mechanism (§2023:8.8.1.5.1).** §2023:8.8.1.5.1 leaves "the mechanisms for conversion of data items described with a usage
  of float-short, float-long, or float-extended into standard-decimal intermediate data items" to the implementor (§2014:8.8.1.5 p2 the same), and
  §2023:8.8.1.5.2 GR1 says an operand that "cannot be expressed exactly in an SDIDI" is "rounded according to the rules in
  11.9.11"; NOTE 3 of that clause names the binary value as the case. Wise Owl COBOL, under ARITHMETIC IS
  STANDARD-DECIMAL (and STANDARD, which converts the same way, wherever the operation stays standard: under the 2002 and 2014
  ARITHMETIC IS STANDARD an operation with a float-short, float-long or float-extended operand is NATIVE, §2002:8.8.1.3): **a floating-point data item enters the SDIDI as its
  binary64's EXACT algebraic value — a double is always a terminating decimal, so "the operand value" is never in doubt —
  rounded ONCE to the SDIDI's 34 significant digits under the program's INTERMEDIATE ROUNDING mode**
  (NEAREST-AWAY-FROM-ZERO by default): a COMP-2 holding 0.1 enters as
  0.1000000000000000055511151231257827, a value of 34 digits or fewer (0.5, every integer below 10^34) enters
  unchanged, and under INTERMEDIATE ROUNDING IS PROHIBITED an inexact one is EC-SIZE-TRUNCATION (§2023:11.9.11.2 GR3d).
  The same ONE conversion serves every position: an operand beside an operator, a **float item that is the whole
  expression** (`COMPUTE R = F`, `ADD F GIVING R`: `COMPUTE D = F` and `COMPUTE D = F + 0` both store
  `.1000000000000000055` into PIC V9(19)), an argument passed by content or by value to a numeric formal parameter (§2023:14.2.3 GR9 and GR10
  make it the sending operand of a COMPUTE), a relation operand (§2023:8.8.4.2.4)
  and an intrinsic function's argument. `IF S = L` is true after `MOVE S TO L`. A MOVE is no arithmetic: a FLOAT-SHORT or FLOAT-LONG item moves by D-FLOAT-TO-FIXED,
  the shortest decimal unless the value is a whole number, so `MOVE F TO D` stores `.1000000000000000000`; a FLOAT-BINARY item moves by its exact value, as it enters here. The choice follows the order of precedence:
  the standard leaves the mechanism open, GnuCOBOL 3.2.0 has no standard-decimal mode and no precedent to follow
  (measured: it stores a COMP-2 0.1 as 0.099999999999999991673327315311 by `COMPUTE D = F`, `COMPUTE D = F + 0`
  and `MOVE F TO D` alike, and says `F = 0.1` is true), so the choice is the implementor's, made for
  the exact value §2023:8.8.1.5.2 GR1 speaks of. **Consequences, stated so they are not found by surprise:** (a) a
  float item holding a decimal fraction is not equal to that decimal under standard-decimal arithmetic — `IF F = 0.1`
  with F = 0.1 (COMP-2) is false and `IF F > 0.1` true (native arithmetic compares both as binary64 and says equal);
  (b) a store into a binary float receiver follows the implied TRUNCATION (§2023:14.7.4.3 GR2 and GR10): the SDIDI
  0.1000000000000000055511151231257827 is below the double 0.1, so `COMPUTE F2 = F1` and `COMPUTE F2 = F1 + 0` both
  store the double below it, 0.09999999999999999 (the same with ROUNDED, where the nearest double is chosen and
  F2 is 0.1); (c) a COMP-2 holding 1.0E+30 is 1000000000000000019884624838656, and that is what standard-decimal
  arithmetic divides; (d) a function whose argument is a float item and whose value is the SDIDI shows the SDIDI's digits
  (`DISPLAY FUNCTION ABS (F)` with F = 0.1 is `0.1000000000000000055511151231257827`, with F = 0.5 it is `0.5` — a value
  of 34 digits or fewer is held at the fewest places that carry it). **An implementor-defined APPROXIMATION is not a data item** — a floating-math function's returned
  value (SIN, SQRT, a non-integer power), or a function of approximations only (`ABS (FUNCTION EXP10 (-6))`), has no content beyond its 17th digit that means
  anything — and enters as its shortest round-trip decimal, so `FUNCTION SIN (1)`
  is 0.8414709848078965 and not the 34 digits of the double's binary expansion. **That decimal is the value at EVERY
  store into a fixed-point receiver** (§2023:15.4: a function's evaluation produces ONE returned value): a bare `COMPUTE`,
  a `MOVE`, an alignment and a numeric-edited receiver round it once, in the receiver's mode, so `COMPUTE R = FUNCTION EXP10 (-6)`
  into `PIC S9(9)V9(6)` stores 0.000001 exactly as `COMPUTE R = 0 + FUNCTION EXP10 (-6)` does, and `ROUNDED MODE IS PROHIBITED`
  accepts it (the double beneath one millionth, 9.99999999999999954748E-7, is not representable at six places). A
  floating-point DATA ITEM is stored by D-FLOAT-TO-FIXED, and so does a value
  a function derives from a float ITEM's content: MAX, MIN and an odd MEDIAN return "the content of the argument"
  (§2023:15.59.4 RV1, §2023:15.63.4 RV1, §2023:15.61.1), INTEGER the greatest integer not above it (§2023:15.44.4 RV1), and ABS, INTEGER-PART, FRACTION-PART, REM, SUM,
  MEAN, RANGE and MIDRANGE have equivalent arithmetic expressions that the item's binary64 evaluates exactly or as the written-out expression
  does, so `MOVE FUNCTION ABS (DN) TO X5` stores 73792 where `MOVE DN TO X5` does, and `COMPUTE R ROUNDED MODE IS PROHIBITED = FUNCTION
  ABS (A1)` stores or raises the size error as `= A1` does <!-- maintainers: `IntrinsicCarrierRules.Binary64ResultIsApproximation`; witnesses
  `conformance:cases/15.4.1-Numeric-and-integer-functions/pb4622_float_item_function_value_exact`, `…_prohibited`, `…_standard_decimal` -->. An
  approximation that is an infinity has no decimal and is treated as the binary64 infinity it is. <!-- maintainers: Code: `CobolDec.FromApproximation`, `FixedPointStore.StoreReal`, the landings of `CobolFloat` with
  `FloatKind.Approximation` (the decimal lane's `ToUnscaledChecked`, `ToUnscaled` and `ToUnscaledIntermediate`). Witnesses:
  `conformance:cases/15.35.4-Returned-value-rule/pb4516_function_value_lands_one_way`,
  `conformance:cases/15.35.4-Returned-value-rule/pb4516_function_value_prohibited`,
  `CarrierLandingFormTests.ApproximationLanding_IsTheShortestDecimal_NotTheBinaryExpansion`. --> The floating-point numeric-edited
  receiver reads a binary64 sender the same exact way, and the only rounding is the receiver's own, to the digits of its PICTURE; the value enters no SDIDI
  (D-FLOAT-EDITED-RECEIVER) <!-- maintainers: `CobolDec.FromBinary64ToOdd`, a 38-digit round-to-odd significand -->: `COMPUTE FE ROUNDED MODE IS PROHIBITED = F` with F =
  0.1 is the size error (the value is not representable in the digits of the PICTURE). That exact reading is for a floating-point DATA ITEM alone: a fixed-point sender (a BY CONTENT argument at
  §2023:14.2.3 GR9's activation boundary) is edited by its own decimal digits, and an
  approximation (a function's returned value) by its shortest round-trip decimal <!-- maintainers: `MoveSending.ExactValue`, `CobolDec.FromNativeApproximation` -->, so
  neither shows the binary noise of a double (0.3 is `+3.0000000000000000E-01`, never `+2.9999999999999998E-01`).
  The value a multi-receiver MOVE holds for its receivers (§2023:14.9.25.4 GR1's "temp", "an intermediate
  result item provided by the implementor") is held as the approximation it is <!-- maintainers: `BoundHeldValue` -->, so
  `MOVE FUNCTION PI TO W1 W2` edits what `MOVE FUNCTION PI TO W3` does.
  **An infinity.** An item in decimal128 format contains the two infinities, so the conversion of one is exact and is no size error
  (§2023:8.8.1.5.2 GR2, §2014:8.8.1.5.1 GR2 ask whether the value can "be contained in an item in decimal128 format"), and the
  operations over it are those of ISO/IEC 60559 (§2023:8.8.1.5.3, §2014:8.8.1.5.2): infinity + 1 is infinity, 1 / infinity is zero, and a
  power is its equivalent expression (§2023:8.8.1.5.4). Infinity - infinity, infinity * 0 and infinity / infinity signal the 'invalid
  operation' state, for which §2023:8.8.1.5.1 (§2014:8.8.1.5) sets EC-DATA-INCOMPATIBLE, in every
  operation, function and comparison alike <!-- maintainers: `CobolDec.InvalidOperation` -->; that condition is fatal and is not a size error, so neither SIZE ERROR phrase runs, and with checking
  for it off the operation gives a quiet NaN. An infinity over zero is a division by zero. A floating-point receiver holds an infinite result;
  a fixed-point or numeric-edited one has too few integer digits for it, the size error condition with EC-SIZE-TRUNCATION, and with neither
  that checking nor a phrase it stores zero (A.1 item 70, §7) or, floating-point numeric-edited, the image farthest from zero
  (D-FLOAT-EDITED-RECEIVER). SIN, COS, TAN and INTEGER have no value for an infinity, nor for a NaN: no sine lies in −1 to +1 (§2023:15.82.4 RV1), and
  no integer is the greatest one not above it (§2023:15.44.4 RV1). INTEGER-PART, FRACTION-PART and REM name INTEGER in their equivalent expressions;
  ATAN, ABS and SIGN have a value for an infinity and none for a NaN. At COBOL-2023 "an incorrect value for that argument or for the returned value"
  is EC-ARGUMENT-FUNCTION (§2023:15.3), in every arithmetic mode, and the unchecked result is 0 (A.1 item 90, §7). At COBOL-2002 and COBOL-2014 the rule
  speaks of the argument alone (§2002:15.2, §2014:15.3), and no argument rule is broken: INTEGER and INTEGER-PART return the infinity or the NaN, SIN, COS
  and TAN a quiet NaN with no condition (they are operations of Clause 9 of ISO/IEC 60559, which §2014:8.8.1.5 does not name), and FRACTION-PART and REM
  the value of their expressions <!-- maintainers: `NumericResults.NoReturnedValue` -->. An infinity of native arithmetic <!-- maintainers: `CobolDec.OfNative` -->
  has the same results, and an invalid operation over it sets no condition, because §2023:8.8.1.5.1 is a rule of standard-decimal arithmetic. The
  standard intermediate data item of COBOL 2002 and 2014 (ARITHMETIC IS STANDARD) is no decimal128 item and holds no infinity: a standard
  floating-point item's is EC-SIZE-OVERFLOW there (§2014:8.8.1.3.1 GR2). <!-- maintainers: Code: `CobolDec.ToSidi`. Witnesses:
  `conformance:cases/8.8.1.5.1-General/combination_of_infinities_in_sign_condition`,
  `conformance:cases/8.8.1.5.3-Standard-decimal-arithmetic/infinite_operands_in_sign_conditions`,
  `conformance:cases/8.8.1.5.4-Exponentiation-in-standard-decimal-arithmetic/infinite_base_of_a_power`,
  `conformance:wiseowl/cases/A@2014-Rules/infinite_operands_of_arithmetic_statements`,
  `conformance:wiseowl/cases/A@2014-Rules/infinite_arguments_under_standard_decimal`,
  `conformance:wiseowl/cases/15.3-Arguments/function_without_a_value_for_its_argument`,
  `conformance:wiseowl/cases/A@2014-Rules/2014-DOC-A_1-63-unchecked-infinite-operand`. -->
  **A NaN.** A quiet NaN enters as decimal128's quiet NaN: each operation over it gives
  a quiet NaN and no exception, a floating-point resultant stores a NaN, a fixed-point or numeric-edited one stores zero
  (A.1 item 70, §7), and an equality with it is false. A signaling NaN is the 'invalid operation' state of ISO/IEC 60559, for which
  §2023:8.8.1.5.1 (§2014:8.8.1.5) sets EC-DATA-INCOMPATIBLE where the operand is converted, and so is
  a quiet NaN in one of the relations <, <=, > and >=. That condition is fatal and is not a size error, so
  neither SIZE ERROR phrase runs; with checking for it off the statement goes on with the quiet NaN, and the ordering relation is
  false. A standard floating-point item's NaN or infinity meets EC-DATA-NOT-FINITE first when that is checked (D-FLOAT-EC-DATA).
  <!-- maintainers: Code: `CobolDec.FromBinary64`, `CobolDec.NaN`, `CobolFloat.SignalInvalid`, `CobolDec.CompareOrder`.
  Witnesses: `conformance:cases/8.8.1.5.2-Standard-decimal-intermediate-data-item/pb7742_signaling_nan_is_data_incompatible`,
  `pb7742_quiet_nan_operand_signals_nothing` (same directory), `conformance:cases/14.6.13.2-Incompatible-data/pb7742_standard_usage_nan_is_not_finite`,
  `conformance:cases/14.6.8.4-Floating-point-numeric-edited-receiving-data/pb1606_fixed_sender_float_edited_formal`, `conformance:cases/14.9.25-MOVE/pb370_move_function_value_digits`, `conformance:cases/8.8.1.5.2-Standard-decimal-intermediate-data-item/pb1606_float_item_conversion`
  (every position, the rounding modes, the negative and the huge),
  `_unassigned/pb3017_sdidi_divide_remainder_beyond_the_int128_carrier`, `CobolDecBinary64ConversionTests`. -->
