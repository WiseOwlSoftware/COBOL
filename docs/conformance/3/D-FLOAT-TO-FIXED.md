- **D-FLOAT-TO-FIXED — Floating-point value → fixed-point receiver: the conversion manner (§2023:14.6.8.2 GR1/GR2/GR4).** §2023:14.6.8.2 GR2 leaves "the manner in which the value is converted to a fixed-point value" to the
  implementor for a FLOAT-SHORT, FLOAT-LONG or FLOAT-EXTENDED sending item (§2014:14.6.8.1 GR2, §2002:14.5.8 GR1 the same latitude), and GR1 has an intermediate or a
  standard floating-point sender "treated as if it had been converted to a fixed-point value" and names no manner for that conversion either. WiseOwl COBOL has one
  conversion for all of them: **a binary floating-point value is converted to the shortest decimal that reads back to the same value in the format that holds it, and that
  decimal is aligned by decimal point and truncated, or rounded under a ROUNDED phrase, by the receiver's rules** (`CobolFloat.ToScaled`, `ToScaledUnchecked`,
  `ToScaledIntermediate`; `CobolDec.FromBinary64`). It is the decimal DISPLAY shows for the item. A binary64 value has at most 17 digits in that form and a binary32 value at most 9.
  A COMP-2 holding 8.2 moves 8.2 into PIC 9V9, one holding 1.15 moves 1.15 into PIC 9V99, one holding 0.1 moves .1000000000000000000 into PIC V9(19).
  **Why.** A decimal of at most 15 digits put in a FLOAT-LONG item, or of at most 6 in a FLOAT-SHORT one, comes back whole from every MOVE and every COMPUTE of it. The binary expansion does not
  have that property: the binary64 nearest 0.29 is 0.28999999999999998001598555674718…, so a truncating receiver of two places would store 0.28, and that for
  almost half of the amounts from 0.00 to 9.99. Storing without ROUNDED still truncates (§2023:14.7.4.3 GR2), so 2 / 3 into PIC V99 is .66: IBM Enterprise COBOL rounds there instead, and
  ISO does not allow it.
  **Errors of the calculation stay.** The arithmetic is binary64 (A.1 item 123, §7), and its result is converted as it is: 0.7 + 0.1 of two FLOAT-LONG items is 0.7999999999999999, which
  stores .79 into PIC V99 without ROUNDED and .80 with it.
  **Every path is this one path:** MOVE, the result of every arithmetic statement in every ROUNDED mode, with and without SIZE ERROR, a fixed-point, packed, native binary or
  fixed-point numeric-edited receiver, a function whose value is a binary floating-point one, the arguments of CALL, INVOKE and a function call, a report's SUM counter, CONTINUE AFTER. So `MOVE F TO R` and
  `COMPUTE R = F` agree for every F, which §2023:15.4.1 ("the returned value is the same for all instances of a given function within a single
  execution of the runtime element") asks of a function's value. A floating-point numeric-edited receiver takes the same decimal (D-FLOAT-EDITED-RECEIVER), and standard-decimal arithmetic too
  (D-FLOAT-TO-SDIDI).
  **FLOAT-SHORT.** The format that holds the value decides its decimal. A FLOAT-SHORT, COMP-1 or FLOAT-BINARY-32 item holding 0.29 stores .29 by MOVE, by `COMPUTE R = S`, and as the value of ABS, MAX, MIN, an odd-count MEDIAN
  and a change of sign over such items, which return an item's content. As an operand of a larger expression it is widened to binary64 exactly, and the binary64
  result is converted: `COMPUTE R = S + 0` is the decimal of 0.28999999165534973 and stores .28 without ROUNDED, and so do `ADD S TO R`, `FUNCTION SUM (S)` and `DIVIDE S BY 1 GIVING R`. Widening is exact because a MOVE of a
  FLOAT-SHORT item to a FLOAT-LONG one stores the algebraic value (§2023:14.6.8.3 GR1), so `S - L` and `S = L` see the value that MOVE stores, and a whole number up to 2^128 keeps its value.
  A selection over FLOAT-SHORT and FLOAT-LONG arguments together returns its value in binary64.
  **FLOAT-BINARY-32 and FLOAT-BINARY-64** are the same formats as FLOAT-SHORT and FLOAT-LONG and convert by the same rule, so one value has one image whatever usage holds it. Where a rule asks for the exact value of such an item it
  is kept: standard-decimal arithmetic (§2023:8.8.1.5.2 GR1) and the exact sum of ADD and SUBTRACT (§2023:14.9.2.4 GR4).
  **ROUNDED MODE IS PROHIBITED** (§2023:14.7.4.3 GR7) asks whether the receiver holds the converted decimal exactly: a COMP-2 0.1 is stored into PIC 9V9 and 0.1 + 0.2 =
  0.30000000000000004 is EC-SIZE-TRUNCATION with the receiver unchanged.
  **Large values.** The digits past the 17th are zeros at every magnitude: 1.0E+40 moves 00000 into PIC 9(5), and 2 to the power 60, 1152921504606846976, is 1.152921504606847E+18 and
  moves 1152921504606847000. A MOVE keeps the low-order digits past the carrier too, never those of a saturation value. A value that is not finite and reaches a fixed-point receiver with checking off (NaN, an infinity; EC-DATA-NOT-FINITE at
  the sending read under checking, §2023:14.6.13.2 GR3) stores zero. The checked store (ON SIZE ERROR or EC-SIZE checking) raises EC-SIZE-TRUNCATION past the carrier (A.1 item 179), so
  a 16-byte COMP-5 receiver, whose capacity is the whole carrier, takes the size error too.
  Pinned by `conformance:wiseowl/cases/14.6.8.2-Fixed-point-numeric-and-fixed-point/float_amounts_come_back_whole`, `conformance:wiseowl/cases/14.7.4-ROUNDED/rounded_modes_round_the_decimal_of_a_float`,
  `2002|2014|conformance:cases/_unassigned/pb623_float_landing_exact_2023`, `conformance:cases/12.3.6-OBJECT-COMPUTER/pb77_move_past_the_carrier` and `CarrierLandingFormTests`.
