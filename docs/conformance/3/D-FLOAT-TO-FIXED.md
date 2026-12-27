- **D-FLOAT-TO-FIXED — Floating-point value → fixed-point receiver: the conversion manner (§2023:14.6.8.2 GR1/GR2/GR4).** §2023:14.6.8.2 GR2 leaves "the manner in which the value is converted to a fixed-point value" to the
  implementor for a FLOAT-SHORT, FLOAT-LONG or FLOAT-EXTENDED sending item (§2014:14.6.8.1 GR2, §2002:14.5.8 GR1 the same latitude). For an intermediate or a
  standard floating-point sender GR1 has the value "treated as if it had been converted to a fixed-point value" and gives no such latitude. WiseOwl COBOL has two manners:
  - **FLOAT-SHORT, FLOAT-LONG, FLOAT-EXTENDED, COMP-1, COMP-2, and a native arithmetic expression formed in binary64 from them.** Where the receiver has a position for every digit of the fraction of the exact
    value, the exact value is stored. A whole number has no fraction, so it is always stored exactly, and its high-order truncation leaves its own low-order digits. Otherwise the value is **the shortest decimal
    that reads back to the same value in the format that holds it**. The value so chosen is aligned by decimal point and truncated, or rounded under a ROUNDED phrase, by the receiver's rules. The shortest decimal is the one DISPLAY
    shows for the item; it has at most 17 digits for a binary64 value and at most 9 for a binary32 one.
  - **FLOAT-BINARY-32, FLOAT-BINARY-64, and a native expression with such an operand.** The exact algebraic value is converted, whatever the receiver. The binary64 nearest 0.29 is 0.28999999999999998001598555674718…, so a FLOAT-BINARY-64 item that holds it stores
    .28 into PIC V99 by MOVE, COMPUTE and ADD alike (§2023:14.9.2.4 GR4 asks the exact sum of ADD).

  (`FloatKind`; `CobolFloat.ToScaled`, `ToScaledUnchecked`, `ToScaledIntermediate`, `ToScaledBits`.) A COMP-2 holding 8.2 moves 8.2 into PIC 9V9, one holding 1.15 moves 1.15 into PIC 9V99, one holding 0.1 moves .1000000000000000000 into PIC V9(19), and one
  holding 2 to the power 60 moves 1152921504606846976 into PIC 9(19). One holding 0.5 moves .5 into any receiver with a decimal place.
  **Why.** A decimal of at most 15 digits put in a FLOAT-LONG item, or of at most 6 in a FLOAT-SHORT one, comes back whole when that item is moved, or is the whole expression of a COMPUTE. The binary expansion does not have that property: a truncating receiver of two
  places would store 0.28 from the binary64 nearest 0.29, and one hundredth less than the amount for almost half of the amounts from 0.00 to 9.99. The shortest decimal of a large whole number is not that number (1152921504606847000 for 2 to the power 60), so the exact value is taken
  wherever the receiver can hold it.
  Storing without ROUNDED still truncates (§2023:14.7.4.3 GR2), so 2 / 3 into PIC V99 is .66. IBM Enterprise COBOL rounds there, which ISO does not allow.
  **What does not come back whole.** The conversion repairs no error that is already in the value:
  - *Errors of the calculation.* The arithmetic is binary64 (A.1 item 123, §7), and its result is converted as it is: 0.7 + 0.1 of two FLOAT-LONG items is 0.7999999999999999, which stores .79 into PIC V99 without ROUNDED and .80 with it.
  - *A decimal that a COMPUTE stored in the item.* A MOVE to a floating-point item stores the nearest value, but the result of an arithmetic statement without ROUNDED is truncated to the format (§2023:14.7.4.3 GR2 and GR10). `COMPUTE L = 0.1` stores the binary64 below 0.1,
    0.09999999999999999, and `MOVE L TO R` then stores .0 into PIC V9 and .09 into PIC V99. `COMPUTE L ROUNDED = 0.1` and `MOVE 0.1 TO L` store the nearest value, which comes back as .1.
  - *A FLOAT-SHORT item inside a larger expression.* The format that holds the value decides its decimal. A FLOAT-SHORT or COMP-1 item holding 0.29 stores .29 by MOVE, by `COMPUTE R = S`, and as the value of ABS, MAX, MIN, an odd-count MEDIAN
    and a change of sign over such items, which return an item's content. As an operand of a larger expression it is widened to binary64 exactly, and the binary64
    result is converted: `COMPUTE R = S + 0` is the decimal of 0.28999999165534973 and stores .28, and so do `ADD S TO R`, `FUNCTION SUM (S)` and `DIVIDE S BY 1 GIVING R`. Widening is exact because a MOVE of a
    FLOAT-SHORT item to a FLOAT-LONG one stores the algebraic value (§2023:14.6.8.3 GR1), so `S = L` sees the value that MOVE stores. A selection over FLOAT-SHORT and FLOAT-LONG arguments together returns its value in binary64.
  - *A FLOAT-BINARY item*, as above.
  - *Standard-decimal arithmetic.* A floating-point operand enters it by its exact value (§2023:8.8.1.5.2 GR1, D-FLOAT-TO-SDIDI), so under ARITHMETIC IS STANDARD-DECIMAL `COMPUTE R = L` of a FLOAT-LONG 0.29 stores .28 where `MOVE L TO R` stores .29.

  **Every path is this one path:** MOVE, the result of every native arithmetic statement in every ROUNDED mode, with and without SIZE ERROR, a fixed-point, packed, native binary or
  fixed-point numeric-edited receiver, a function whose value is a binary floating-point one, the arguments of CALL, INVOKE and a function call, a report's SUM counter, CONTINUE AFTER. So `MOVE F TO R` and
  the native `COMPUTE R = F` agree for every F. A floating-point numeric-edited receiver takes the exact value of every sender (§2023:14.6.8.4 GR1; D-FLOAT-EDITED-RECEIVER).
  An approximation (the value of SIN, SQRT, EXP10 and the other functions that have no exact value) is converted by its shortest decimal in every receiver (D-FLOAT-TO-SDIDI).
  **ROUNDED MODE IS PROHIBITED** (§2023:14.7.4.3 GR7) asks whether the receiver holds the chosen value exactly: a COMP-2 0.1 is stored into PIC 9V9, a FLOAT-BINARY-64 0.1 and 0.1 + 0.2 =
  0.30000000000000004 are EC-SIZE-TRUNCATION with the receiver unchanged.
  **Large values.** 1.0E+40 in a COMP-2 item is exactly 10000000000000000303786028427003666890752 and moves 90752 into PIC 9(5); a MOVE keeps the low-order digits past the carrier too, never those of a saturation value
  (`CobolBig.LowOrderDigitsOfBinary64`). A value that is not finite and reaches a fixed-point receiver with checking off (NaN, an infinity; EC-DATA-NOT-FINITE at
  the sending read under checking, §2023:14.6.13.2 GR3) stores zero. The checked store (ON SIZE ERROR or EC-SIZE checking) raises EC-SIZE-TRUNCATION past the carrier (A.1 item 179), so
  a 16-byte COMP-5 receiver, whose capacity is the whole carrier, takes the size error too.
  Pinned by `conformance:wiseowl/cases/14.6.8.2-Fixed-point-numeric-and-fixed-point/float_amounts_come_back_whole`, `conformance:wiseowl/cases/14.7.4-ROUNDED/rounded_modes_round_the_decimal_of_a_float`,
  `2002|2014|conformance:cases/_unassigned/pb623_float_landing_exact_2023`, `conformance:cases/12.3.6-OBJECT-COMPUTER/pb77_move_past_the_carrier` and `CarrierLandingFormTests`.
