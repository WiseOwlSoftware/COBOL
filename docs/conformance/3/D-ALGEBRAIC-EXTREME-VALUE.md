- **D-ALGEBRAIC-EXTREME-VALUE — HIGHEST-ALGEBRAIC and LOWEST-ALGEBRAIC of a floating-point item: the exact number, and the carrier that holds it.** §2023:15.43.4 RV2 and
  §2023:15.58.4 RV2 (§2014:15.39.3 RV2 and §2014:15.54.3 RV2, §2002:15.33.3 RV1 and §2002:15.46.3 RV1) return the greatest (lowest) finite algebraic value the argument can represent. For a binary32
  item (COMP-1, FLOAT-SHORT, FLOAT-BINARY-32) that is ±(2^24 − 1) × 2^104 = ±340282346638528859811704183484516925440, for a binary64 one
  (COMP-2, FLOAT-LONG, FLOAT-EXTENDED, FLOAT-BINARY-64) ±(2^53 − 1) × 2^971, an integer of 309 digits. **The function's value is that number, held in binary64, which holds both
  exactly**, in every position: a relation, a MOVE, an operand of arithmetic, an argument, a CALL or function argument. The shortest decimal image (3.4028235E+38) is only how DISPLAY writes a
  floating-point value.
  **Under ARITHMETIC IS STANDARD-DECIMAL** the returned value "is contained in a temporary standard data item" in the intermediate form (§2014:15.4.1), an SDIDI of 34 digits: the value is the
  extreme rounded once under the INTERMEDIATE ROUNDING mode (340282346638528859811704183484516900000 for binary32), as the item itself is wherever standard-decimal arithmetic or a comparison
  reads it (D-FLOAT-TO-SDIDI). So an item that holds its extreme equals the function, a MOVE of the function to a floating-point item stores the extreme (the nearest value), and a MOVE to a
  fixed-point item sends the 34 digits. `COMPUTE F = FUNCTION HIGHEST-ALGEBRAIC (F)` with F binary32 lands by the implied TRUNCATION, and the 34 digits are below the extreme, so F takes the binary32
  value beneath it (D-FLOAT-TO-SDIDI consequence (b)); with ROUNDED it takes the extreme. The NOTE of the function's argument rules says why this is no contradiction: the extreme can always
  be set exactly by the SET statement (§2023:14.9.39.2 Format 15, numeric-content), "regardless of the mode of arithmetic that is in effect", which Wise Owl COBOL stores from the exact number.
  Under plain ARITHMETIC IS STANDARD an operation with a float-short, float-long or float-extended operand is native (§2002:8.8.1.3), and the value is the native one.
  <!-- maintainers: Witnesses: `conformance:cases/15.43.4-Returned-value-rules/pb8200_float_extreme_is_the_value`, `pb8200_standard_float_extreme_is_the_value` and `pb8200_float_extreme_standard_decimal`
  (same directory), `conformance:cases/15.33@2002-HIGHEST-ALGEBRAIC-FUNCTION/pb8200_float_extreme_is_the_value_2002` and `pb8200_float_extreme_standard_2002`. -->
