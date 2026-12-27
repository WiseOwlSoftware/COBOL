- **D-FLOAT-TO-SDIDI — Floating-point data item → standard-decimal intermediate data item: the conversion mechanism (§2023:8.8.1.5.1).** §2023:8.8.1.5.1 leaves "the mechanisms for conversion of data items described with a usage
  of float-short, float-long, or float-extended into standard-decimal intermediate data items" to the implementor (§2014:8.8.1.5 p2 the same), and
  §2023:8.8.1.5.2 GR1 says an operand that "cannot be expressed exactly in an SDIDI" is "rounded according to the rules in
  11.9.11"; NOTE 3 of that clause names the binary value as the case. WiseOwl COBOL, under ARITHMETIC IS
  STANDARD-DECIMAL (and STANDARD, which shares the engine, wherever the operation stays standard: under the 2002 and 2014
  ARITHMETIC IS STANDARD an operation with a float-short, float-long or float-extended operand is NATIVE, §2002:8.8.1.3): **a FLOAT-SHORT, FLOAT-LONG, FLOAT-EXTENDED, COMP-1 or COMP-2 item enters the SDIDI as the shortest decimal that
  reads back to its value in its own format** (`CobolDec.FromBinary64`, `CobolFloat.DecimalOfSingle`), the one conversion of D-FLOAT-TO-FIXED. It has at most 17 digits, so it is exact in an SDIDI and the INTERMEDIATE ROUNDING mode has nothing to round: a COMP-2 or a
  COMP-1 holding 0.1 enters as 0.1. The conversion serves every position: an operand beside an operator, a floating-point item that is the whole expression, a relation operand (§2023:8.8.4.2.4)
  and the argument of a function, so `COMPUTE D = F`, `COMPUTE D = F + 0` and `MOVE F TO D` agree. The standard leaves the mechanism open, and GnuCOBOL 3.2.0 has no standard-decimal mode to follow.
  **A FLOAT-BINARY-32 or FLOAT-BINARY-64 item is not among those usages**, and §2023:8.8.1.5.2 GR1 fixes its conversion: "If the operand value cannot be expressed exactly in an SDIDI, the value is rounded according to the rules in
  11.9.11, INTERMEDIATE ROUNDING clause." It enters as its exact value rounded once to 34 digits under the program's mode (`CobolDec.FromStandardFloat`; default NEAREST-AWAY-FROM-ZERO): 0.1 is
  0.1000000000000000055511151231257827, and under INTERMEDIATE ROUNDING IS PROHIBITED it is EC-SIZE-TRUNCATION (§2023:11.9.11.2 GR3d).
  **Consequences:** (a) `IF F = 0.1` with F a COMP-2 item given 0.1 is true, as it is in native arithmetic, and it is false for a FLOAT-BINARY-64 one, whose value is another number;
  (b) a store into a binary floating-point receiver follows the implied TRUNCATION (§2023:14.7.4.3 GR2 and GR10): the decimal 0.1 is below the double 0.1, so `COMPUTE F2 = F1` and `COMPUTE F2 = F1 + 0` both
  store the double below it, 0.09999999999999999, and ROUNDED stores 0.1; a MOVE of a FLOAT-LONG item to another keeps the value; (c) a function whose argument is a floating-point item has the value of its equivalent
  expression over those decimals (`DISPLAY FUNCTION ABS (F)` with F = 0.1 is `0.1`); (d) HIGHEST-, LOWEST- and SMALLEST-ALGEBRAIC of a floating-point item return a value of the item's format, which enters as the item does (D-ALGEBRAIC-EXTREME-VALUE).
  **A binary64 value that no item holds**, the returned value of a floating-math function (SIN, SQRT, a non-integer power), enters by the same conversion: `FUNCTION SIN (1)` is 0.8414709848078965.
  The value a multi-receiver MOVE holds for its receivers (§2023:14.9.25.4 GR1's "temp", "an intermediate result item provided by the implementor") is the value itself (`BoundHeldValue`), so
  `MOVE FUNCTION PI TO W1 W2` stores what `MOVE FUNCTION PI TO W3` does. A fixed-point sender is edited by its own decimal digits (`MoveSending.ExactValue`).
  Witnesses: `conformance:cases/15.4.1-Numeric-and-integer-functions/pb4622_float_item_function_value_exact`, `…_prohibited`, `…_standard_decimal`,
  `conformance:cases/15.35.4-Returned-value-rule/pb4516_function_value_lands_one_way`, `conformance:cases/15.35.4-Returned-value-rule/pb4516_function_value_prohibited`,
  `CarrierLandingFormTests.TheLanding_IsTheShortestDecimal_NotTheBinaryExpansion`.
  **An infinity.** An item in decimal128 format contains the two infinities, so the conversion of one is exact and is no size error
  (§2023:8.8.1.5.2 GR2, §2014:8.8.1.5.1 GR2 ask whether the value can "be contained in an item in decimal128 format"), and the
  operations over it are those of ISO/IEC 60559 (§2023:8.8.1.5.3, §2014:8.8.1.5.2): infinity + 1 is infinity, 1 / infinity is zero, and a
  power is its equivalent expression (§2023:8.8.1.5.4). Infinity - infinity, infinity * 0 and infinity / infinity signal the 'invalid
  operation' state, for which §2023:8.8.1.5.1 (§2014:8.8.1.5) sets EC-DATA-INCOMPATIBLE (`CobolDec.InvalidOperation`, the one place of every
  operation, function and comparison); that condition is fatal and is not a size error, so neither SIZE ERROR phrase runs, and with checking
  for it off the operation gives a quiet NaN. An infinity over zero is a division by zero. A floating-point receiver holds an infinite result;
  a fixed-point or numeric-edited one has too few integer digits for it, the size error condition with EC-SIZE-TRUNCATION, and with neither
  that checking nor a phrase it stores zero (A.1 item 70, §7) or, floating-point numeric-edited, the image farthest from zero
  (D-FLOAT-EDITED-RECEIVER). SIN, COS, TAN and INTEGER have no value for an infinity, nor for a NaN: no sine lies in −1 to +1 (§2023:15.82.4 RV1), and
  no integer is the greatest one not above it (§2023:15.44.4 RV1). INTEGER-PART, FRACTION-PART and REM name INTEGER in their equivalent expressions;
  ATAN, ABS and SIGN have a value for an infinity and none for a NaN. At COBOL-2023 "an incorrect value for that argument or for the returned value"
  is EC-ARGUMENT-FUNCTION (§2023:15.3), in every arithmetic mode, and the unchecked result is 0 (A.1 item 90, §7). At COBOL-2002 and COBOL-2014 the rule
  speaks of the argument alone (§2002:15.2, §2014:15.3), and no argument rule is broken: INTEGER and INTEGER-PART return the infinity or the NaN, SIN, COS
  and TAN a quiet NaN with no condition (they are operations of Clause 9 of ISO/IEC 60559, which §2014:8.8.1.5 does not name), and FRACTION-PART and REM
  the value of their expressions (`NumericResults.NoReturnedValue`, the one place). An infinity of native arithmetic (`CobolDec.FromNativeBinary64`)
  has the same results, and an invalid operation over it sets no condition, because §2023:8.8.1.5.1 is a rule of standard-decimal arithmetic. The
  standard intermediate data item of COBOL 2002 and 2014 (ARITHMETIC IS STANDARD) is no decimal128 item and holds no infinity: a standard
  floating-point item's is EC-SIZE-OVERFLOW there (§2014:8.8.1.3.1 GR2, `CobolDec.ToSidi`). Witnesses:
  `conformance:cases/8.8.1.5.1-General/combination_of_infinities_in_sign_condition`,
  `conformance:cases/8.8.1.5.3-Standard-decimal-arithmetic/infinite_operands_in_sign_conditions`,
  `conformance:cases/8.8.1.5.4-Exponentiation-in-standard-decimal-arithmetic/infinite_base_of_a_power`,
  `conformance:wiseowl/cases/A@2014-Rules/infinite_operands_of_arithmetic_statements`,
  `conformance:wiseowl/cases/A@2014-Rules/infinite_arguments_under_standard_decimal`,
  `conformance:wiseowl/cases/15.3-Arguments/function_without_a_value_for_its_argument`,
  `conformance:wiseowl/cases/A@2014-Rules/2014-DOC-A_1-63-unchecked-infinite-operand`.
  **A NaN.** A quiet NaN enters as decimal128's quiet NaN (`CobolDec.NaN`): each operation over it gives
  a quiet NaN and no exception, a floating-point resultant stores a NaN, a fixed-point or numeric-edited one stores zero
  (A.1 item 70, §7), and an equality with it is false. A signaling NaN is the 'invalid operation' state of ISO/IEC 60559, for which
  §2023:8.8.1.5.1 (§2014:8.8.1.5) sets EC-DATA-INCOMPATIBLE (`CobolFloat.SignalInvalid`, asked where the operand is converted), and so is
  a quiet NaN in one of the relations <, <=, > and >= (`CobolDec.CompareOrder`). That condition is fatal and is not a size error, so
  neither SIZE ERROR phrase runs; with checking for it off the statement goes on with the quiet NaN, and the ordering relation is
  false. A standard floating-point item's NaN or infinity meets EC-DATA-NOT-FINITE first when that is checked (D-FLOAT-EC-DATA).
  Witnesses: `conformance:cases/8.8.1.5.2-Standard-decimal-intermediate-data-item/pb7742_signaling_nan_is_data_incompatible`,
  `pb7742_quiet_nan_operand_signals_nothing` (same directory), `conformance:cases/14.6.13.2-Incompatible-data/pb7742_standard_usage_nan_is_not_finite`,
  `conformance:cases/14.6.8.4-Floating-point-numeric-edited-receiving-data/pb1606_fixed_sender_float_edited_formal`, `conformance:cases/14.9.25-MOVE/pb370_move_function_value_digits`, `conformance:cases/8.8.1.5.2-Standard-decimal-intermediate-data-item/pb1606_float_item_conversion`
  (every position, the rounding modes, the negative and the huge),
  `_unassigned/pb3017_sdidi_divide_remainder_beyond_the_int128_carrier`, `CobolDecBinary64ConversionTests`.
