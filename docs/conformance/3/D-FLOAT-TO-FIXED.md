- **D-FLOAT-TO-FIXED — Floating-point value → fixed-point receiver: the conversion manner (§2023:14.6.8.2 GR1/GR2/GR4).** §2023:14.6.8.2 GR2 leaves "the manner in which the value is converted to a fixed-point value" to the
  implementor for a FLOAT-SHORT, FLOAT-LONG or FLOAT-EXTENDED sending item (§2014:14.6.8.1 GR2, §2002:14.5.8 GR1 the same latitude). For an intermediate or a
  standard floating-point sender GR1 has the value "treated as if it had been converted to a fixed-point value" and gives no such latitude. Wise Owl COBOL has two manners:
  - **FLOAT-SHORT, FLOAT-LONG, FLOAT-EXTENDED, COMP-1, COMP-2, and a native arithmetic expression formed in binary64 from them.** A whole number is taken exactly, so its high-order truncation leaves
    its own low-order digits. Any other value is **the shortest decimal that reads back to the same value in the format that holds it**. The value so chosen is aligned by decimal point and truncated, or
    rounded under a ROUNDED phrase, by the receiver's rules. It does not depend on the receiver: one with more places holds the same decimal with zeros after it. The shortest decimal is the one DISPLAY
    shows for the item; it has at most 17 digits for a binary64 value and at most 9 for a binary32 one.
  - **FLOAT-BINARY-32, FLOAT-BINARY-64, and a native expression with such an operand.** The exact algebraic value is converted, whatever the receiver. The binary64 nearest 0.29 is 0.28999999999999998001598555674718…, so a FLOAT-BINARY-64 item that holds it stores
    .28 into PIC V99 by MOVE, COMPUTE and ADD alike (§2023:14.9.2.4 GR4 asks the exact sum of ADD).

  A COMP-2 holding 8.2 moves 8.2 into PIC 9V9, one holding 1.15 moves 1.15 into PIC 9V99, one holding 0.1 moves .1000000000000000000 into PIC V9(19), and one
  holding 2 to the power 60 moves 1152921504606846976 into PIC 9(19). A FLOAT-SHORT 0.1 moves .1 and twenty-six zeros into PIC V9(27).
  **Why.** A decimal of at most 15 digits put in a FLOAT-LONG item, or of at most 6 in a FLOAT-SHORT one, comes back whole when that item is moved, or is the whole expression of a COMPUTE. The binary expansion does not have that property: a truncating receiver of two
  places would store 0.28 from the binary64 nearest 0.29, and one hundredth less than the amount for almost half of the amounts from 0.00 to 9.99. The rule asks nothing about the receiver, because an amount can pass through more than one: a FLOAT-LONG
  1234567890123.45 moved to PIC 9(13)V9(12) is stored as 1234567890123.450000000000, and that item moved on to PIC 9(13)V99 still holds .45, where the exact value ends in .449951171875 and would lose a hundredth.
  The shortest decimal of a large whole number is not that number (1152921504606847000 for 2 to the power 60), so a whole number is taken exactly.
  Storing without ROUNDED still truncates (§2023:14.7.4.3 GR2), so 2 / 3 into PIC V99 is .66. IBM Enterprise COBOL rounds there, which ISO does not allow.
  **What does not come back whole.** The conversion repairs no error that is already in the value:
  - *Errors of the calculation.* The arithmetic is binary64 (A.1 item 123, §7), and its result is converted as it is: 0.7 + 0.1 of two FLOAT-LONG items is 0.7999999999999999, which stores .79 into PIC V99 without ROUNDED and .80 with it.
  - *A decimal that a COMPUTE stored in the item.* A MOVE to a floating-point item stores the nearest value. A COMPUTE whose whole expression is one fixed-point literal or item has the exact value of it as its result, which is truncated to the format
    without ROUNDED (§2023:14.7.4.3 GR2 and GR10). `COMPUTE L = 0.1` stores the binary64 below 0.1, 0.09999999999999999, and `MOVE L TO R` then stores .0 into PIC V9 and .09 into PIC V99. `COMPUTE L ROUNDED = 0.1` and `MOVE 0.1 TO L` store the
    nearest value, which comes back as .1. An operation whose resultant is a FLOAT-LONG item is evaluated in binary64, which rounds to the nearest value, so `COMPUTE L = 0.1 + 0`, `COMPUTE L = 1 / 10`, `ADD 0.1 0 GIVING L` and
    `DIVIDE 1 BY 10 GIVING L` store the binary64 nearest 0.1 with and without ROUNDED. A FLOAT-SHORT resultant takes that binary64 truncated, or rounded, to its own format. An ADD or SUBTRACT of fixed-point operands forms
    the sum exactly for a FLOAT-BINARY resultant, and then truncates it (§2023:14.9.2.4 GR4).
  - *A FLOAT-SHORT item inside a larger expression.* The format that holds the value decides its decimal. A FLOAT-SHORT or COMP-1 item holding 0.29 stores .29 by MOVE, by `COMPUTE R = S`, and as the value of ABS, MAX, MIN, an odd-count MEDIAN
    and a change of sign over such items, which return an item's content. As an operand of a larger expression it is widened to binary64 exactly, and the binary64
    result is converted: `COMPUTE R = S + 0` is the decimal of 0.28999999165534973 and stores .28, and so do `ADD S TO R`, `FUNCTION SUM (S)`, `DIVIDE S BY 1 GIVING R` and a report's SUM counter over S. Widening is exact because a MOVE of a
    FLOAT-SHORT item to a FLOAT-LONG one stores the algebraic value (§2023:14.6.8.3 GR1), so `S = L` sees the value that MOVE stores. The mean of the middle two that MEDIAN returns for an even count is a new value, formed in binary64.
  - *A FLOAT-BINARY item*, as above. An expression with one is exact as a whole: with B the FLOAT-BINARY-64 0.29 and Z a FLOAT-LONG 0, `COMPUTE R = B + Z`, `ADD B Z GIVING R` and `SUBTRACT Z FROM B GIVING R` store .28.
  - *Standard-decimal arithmetic.* A floating-point operand enters it by its exact value (§2023:8.8.1.5.2 GR1, D-FLOAT-TO-SDIDI), so under ARITHMETIC IS STANDARD-DECIMAL `COMPUTE R = L` of a FLOAT-LONG 0.29 stores .28 where `MOVE L TO R` stores .29.

  **Every path is this one path:** MOVE, the result of every native arithmetic statement in every ROUNDED mode, with and without SIZE ERROR, a fixed-point, packed, native binary or
  fixed-point numeric-edited receiver, a function whose value is a binary floating-point one, the arguments of CALL, INVOKE and a function call, a report's SUM counter, CONTINUE AFTER. So `MOVE F TO R` and
  the native `COMPUTE R = F` agree for every F. A floating-point numeric-edited receiver takes the exact value of every sender (§2023:14.6.8.4 GR1; D-FLOAT-EDITED-RECEIVER).
  A selection among arguments of several of these usages (MAX, MIN, MEDIAN) returns the content of one of them, and that argument's own usage decides: `FUNCTION MAX (L B)` is the shortest decimal when the FLOAT-LONG item is
  selected and the exact value when the FLOAT-BINARY one is. **Under native arithmetic the other resultants of a statement do not change what one resultant takes**: ADD, SUBTRACT and COMPUTE form the value for the
  fixed-point, the floating-point edited and the binary floating-point resultants they have, each from operands evaluated once (§2023:14.7.7 GR4; A.1 item 123).
  Under the 2002 and 2014 ARITHMETIC IS STANDARD they can: a resultant of a floating-point usage or of BINARY-CHAR, BINARY-SHORT, BINARY-LONG or BINARY-DOUBLE is an operand (§2002:14.5.7 p1) that puts the
  whole statement under native arithmetic (§2002:8.8.1.3 p1; §2014:8.8.1.3 p1), so a fixed-point resultant beside it takes the native value <!-- maintainers: `2002|2014|conformance:wiseowl/cases/8.8.1.3@2002-Standard-arithmetic/native_resultant_puts_statement_under_native_arithmetic` -->.
  An approximation (the value of SIN, SQRT, EXP10 and the other functions that have no exact value) is converted by its shortest decimal in every receiver (D-FLOAT-TO-SDIDI).
  **ROUNDED MODE IS PROHIBITED** (§2023:14.7.4.3 GR7) asks whether the receiver holds the chosen value exactly: a COMP-2 0.1 is stored into PIC 9V9, a FLOAT-BINARY-64 0.1 and 0.1 + 0.2 =
  0.30000000000000004 are EC-SIZE-TRUNCATION with the receiver unchanged.
  **Large values.** 1.0E+40 in a COMP-2 item is exactly 10000000000000000303786028427003666890752 and moves 90752 into PIC 9(5); a MOVE keeps the low-order digits of the value itself also when
  the value is past the range of the 128-bit native intermediate data item (A.1 item 123), never those of the largest value that item holds. A value that is not finite and reaches a fixed-point receiver with checking off (NaN, an infinity; EC-DATA-NOT-FINITE at
  the sending read under checking, §2023:14.6.13.2 GR3) stores zero. The checked store (ON SIZE ERROR or EC-SIZE checking) raises EC-SIZE-TRUNCATION for a value past the receiver's
  capacity: 2^127 for a signed 16-byte COMP-5 receiver and 2^128 for an unsigned one, so 2.0E+38 fits a PIC 9(31) COMP-5.
  <!-- maintainers: Code: `FloatKind`; `FixedPointStore.StoreReal` and its checked forms; `CobolFloat.ToScaled`, `ToScaledUnchecked`, `ToScaledIntermediate`; `CobolBig.LowOrderDigitsOfBinary64`.
  Pinned by `conformance:wiseowl/cases/14.6.8.2-Fixed-point-numeric-and-fixed-point/float_amounts_come_back_whole`, `conformance:wiseowl/cases/14.7.4-ROUNDED/rounded_modes_round_the_decimal_of_a_float`,
  `conformance:wiseowl/cases/14.6.8.2-Fixed-point-numeric-and-fixed-point/float_through_a_wide_item_keeps_the_amount`, `conformance:wiseowl/cases/14.9.2-ADD/add_float_binary_to_float_long_exact`,
  `conformance:wiseowl/cases/14.9.2-ADD/sum_result_does_not_depend_on_other_resultants`,
  `conformance:wiseowl/cases/14.7.7-Arithmetic-statements/compute_result_does_not_depend_on_other_resultants`, `conformance:wiseowl/cases/15.59.4-Returned-value-rules/selection_lands_by_the_kind_of_the_selected_item`,
  `2002|2014|conformance:cases/_unassigned/pb623_float_landing_exact_2023`, `conformance:cases/12.3.6-OBJECT-COMPUTER/pb77_move_past_the_carrier` and `CarrierLandingFormTests`. -->
