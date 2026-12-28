- **D-FLOAT-EDITED-RECEIVER — Floating-point numeric-edited receiver — the overflow, underflow, size-error and incompatible-content
  dispositions (§2023:14.9.25.4 GR6 item 4; §2023:14.7.5 items 3/4; §2023:14.6.13.2 GR4).**
  §2023:14.9.25.4 GR6 item 4a says a MOVE whose sending value is farther from zero than the picture permits sets
  EC-DATA-OVERFLOW "and the content of the receiving data item is undefined"; item 4b says a value nearer to zero
  than permitted "is treated as zero". Wise Owl COBOL: **under EC-DATA-OVERFLOW checking the exception is fatal at the
  store and the receiver is UNCHANGED** (a USE declarative may RESUME); **with checking off the receiver holds the SATURATED image** — the all-nines significand at the maximum exponent with the value's sign (`9.99E+9`
  for `PIC 9.99E+9`; `-9.99999E+99` for a negative value into `-9.9(5)E+99`) — never arbitrary content; underflow
  stores the §2023:13.18.40.5 rule-8 zero image (all digit positions zero, both signs positive; BLANK WHEN ZERO applies)
  with no exception. **An infinity is a value farther from zero than every picture permits**, and has the disposition of a finite
  one: a MOVE of it sets EC-DATA-OVERFLOW, and with checking off stores the saturated image with its sign (`+9.99E+99`, `-9.99E+99`),
  and an arithmetic statement whose result is one meets the size error condition of its resultant, in native and in standard-decimal
  arithmetic (D-FLOAT-TO-SDIDI). <!-- maintainers: `CobolDec.FromBinary64ToOdd`, `CobolDec.FromNativeApproximation` --> A NaN has no digits and stores the zero image, as a fixed-point receiver of it holds zero. With checking for
  EC-DATA-NOT-FINITE on, a standard floating-point sending item that holds either one meets that condition first (D-FLOAT-EC-DATA).
  <!-- maintainers: Pinned by `conformance:cases/14.9.25-MOVE/pb8250_infinity_overflows_float_edited` and
  `conformance:wiseowl/cases/A@2014-Rules/2014-DOC-A_1-63-unchecked-float-edited`. --> An ARITHMETIC statement's floating-point numeric-edited resultant takes the size error
  condition for a value farther from zero than the picture permits (§2023:14.7.5 item 3 — the receiver unchanged,
  EC-SIZE-TRUNCATION) under ON SIZE ERROR / EC-SIZE checking; without either, the MOVE disposition above. For a value nearer to zero
  the editions differ (D-FLOAT-UNDERFLOW). A rounding mode that takes a value below the smallest nonzero one to that one
  (NEAREST-* from half of it, AWAY-FROM-ZERO always) stores it: 6.00E-10 ROUNDED into `+9.99E+9` is `+1.00E-9`. The receiver's ROUNDED [MODE] rounds the
  SIGNIFICAND at its last digit (§2023:14.7.4.3 rules 3 to 10; a MOVE truncates, §2023:14.6.8.4 GR2): a carry out of
  the last digit renormalizes and the exponent is tested after it (`9.996` into `+9.99E+99` is `+1.00E+01`,
  §2023:14.7.5 item 3 "after … any applicable rounding specifications"), and ROUNDED MODE IS PROHIBITED with a
  significand that cannot be held exactly is the size error condition with the receiver unchanged (§2023:14.7.4.3
  rule 7), whether or not checking is enabled and with or without a SIZE ERROR phrase, like every other resultant (A.1 item 70, §7); a value too far from zero is one the item cannot represent either, so under PROHIBITED it keeps the receiver too, an infinity included <!-- maintainers: `14.7.4-ROUNDED/pb8252_prohibited_past_the_receiver` -->. <!-- maintainers: Pinned by
  `conformance:cases/14.6.8.4-Floating-point-numeric-edited-receiving-data/pb2638_float_edited_rounded_store`. --> A de-editing MOVE from content that is not a possible
  result of editing into the picture (§2023:14.6.13.2 GR4 — the result "is undefined") raises EC-DATA-INCOMPATIBLE
  (fatal) under checking with the receiver unchanged; with checking off the image is read digit-for-digit
  (a non-digit position contributes zero, a missing exponent sign reads positive). <!-- maintainers: Pinned by
  `conformance:cases/13.18.40-PICTURE/pb66_float_edited_picture` and `conformance:cases/14.6.13.2-Incompatible-data/pb66_float_edited_algebraic_and_checking`. --> The value of
  `HIGHEST-ALGEBRAIC` / `LOWEST-ALGEBRAIC` of such an item is that same saturated extreme (§2023:15.43.4 / §2023:15.58.4 RV2 —
  zero for LOWEST of an unsigned picture); an entry whose extreme would fail IN-ARITHMETIC-RANGE for the arithmetic
  mode in effect (binary64 natively — an exponent of three or four digits — or decimal128 under STANDARD-DECIMAL)
  is COBOL1660 at the function reference (§2023:15.43.4 RV1 / §2023:15.58.4 RV1).
