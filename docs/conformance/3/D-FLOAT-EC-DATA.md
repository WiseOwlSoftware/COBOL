- **D-FLOAT-EC-DATA — which floating-point usages EC-DATA-NOT-FINITE and EC-DATA-OVERFLOW apply to (§2023:14.6.13.2 GR3 / §2023:14.9.25.4
  GR6 d)4.a)**: the standard floating-point usages are the ISO/IEC 60559 forms FLOAT-BINARY-32/64/128 and FLOAT-DECIMAL-16/34
  (§2023:13.18.60 item 19); FLOAT-SHORT, FLOAT-LONG and FLOAT-EXTENDED have an implementor-defined representation
  (§2023:13.18.60 item 21), and so have COMP-1 and COMP-2. **EC-DATA-NOT-FINITE is for the standard usages alone**:
  §2023:14.6.13.2 GR3 (§2014:14.6.12.2 GR3) is written for "a sending operand" that is "described with a standard floating-point usage",
  so a FLOAT-LONG or COMP-2 item holding a NaN or an infinity is sent without it (`SendingRefRules.FloatChecked`) <!-- maintainers: case
  `pb1684_implementor_float_is_not_checked_for_nonfinite` -->. It is fatal and fires when such an operand holding a NaN or ±Infinity is
  referenced (both the numeric-value and the string-image read paths) except in a class condition, a sign condition, a same-usage MOVE, or
  VALIDATE. What the implementor usages' non-finite contents do in standard-decimal arithmetic is D-FLOAT-TO-SDIDI.
  **EC-DATA-OVERFLOW is raised for every floating-point receiver**: §2023:14.9.25.4 GR6 d)4.a, whose text names no usage, is
  mandatory for the standard ones (Table 13's description), and for the others the conversion's exception conditions are the
  implementor's (§2023:14.6.8.3 GR1), which are the same one here. It is fatal and fires when a MOVE's algebraic value is farther from zero than the receiver's usage
  permits — §2023:14.9.25.4 GR6d.4.a verbatim: "If the algebraic value of the sending operand is farther from zero
  than is permitted by the usage specifications of the receiving data item, the EC-DATA-OVERFLOW exception
  condition is set to exist, and the content of the receiving data item is undefined." Both default OFF.
  <!-- maintainers: Goldens `conformance:cases/14.6.13.1.3-Fatal-exception-conditions/ec_data_not_finite`, `conformance:cases/14.9.25-MOVE/ec_data_overflow`,
  `conformance:cases/_unassigned/pb271_float_receiver_overflow`. -->
  ⛔ **THAT TEST IS ON THE ALGEBRAIC VALUE, WHICH MEANS IT MUST HOLD THE DECIMAL SENDER**. It
  is not inferred from an IEEE cast: a single-precision receiver asking whether a FINITE double had become
  ±Infinity, or a double receiver as a bare cast on the premise that "a double receiver cannot overflow from
  a finite double", both assume the sender reaching them is a finite double. A STANDARD-DECIMAL
  intermediate reaches ±9.999…E+6144 and collapses to ±Infinity in the conversion, so `MOVE 1.0E+400 TO` a
  FLOAT-BINARY-64 (or -32, or FLOAT-LONG) would store +Infinity and raise NOTHING, at every checking level — and that literal is legal (A.1 item 82) in the DEFAULT arithmetic mode, so the shape reaches ordinary
  programs. The screen is on the `CobolDec` itself, before the conversion.
  ⚠ **What a DEFAULT build does is unchanged and is its own determination:** checking is off by default
  (§2023:14.6.13.1.1) and GR6 d)4.a makes the receiver's content undefined in the overflow case, so WiseOwl COBOL
  performs the ISO/IEC 60559 conversion and keeps its result — ±Infinity for an over-range value, zero for an
  under-range one, which is not this EC in either direction. <!-- maintainers: `conformance:cases/_unassigned/pb271_float_receiver_overflow` pins that
  half; `conformance:cases/14.9.25-MOVE/ec_data_overflow` pins the checking-ON half. -->
  A floating-point NUMERIC-EDITED receiver raises the same condition, for an infinite sender too, and its unchecked content is the
  saturated image (D-FLOAT-EDITED-RECEIVER).
  **Documented gap:** a
  multi-receiver `ADD/SUBTRACT … TO/FROM` with several float receivers under EC-DATA-NOT-FINITE checking can
  half-commit earlier receivers before a later non-finite receiver's read raises — only observable under USE-F3 +
  RESUME NEXT STATEMENT, where a fatal-EC-interrupted statement already leaves undefined results (§2023:14.6.13.1.3), a
  precise follow-on.
