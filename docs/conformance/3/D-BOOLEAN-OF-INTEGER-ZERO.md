- **D-BOOLEAN-OF-INTEGER-ZERO — FUNCTION BOOLEAN-OF-INTEGER accepts an argument-1 of zero.** The function has two argument rules,
  the same in the three editions that have it: "Argument-1 shall be a positive integer" (§2002:15.11.2 AR1, §2014:15.12.2 AR1,
  §2023:15.13.3 AR1) and "Argument-2 shall be a positive nonzero integer" (§2002:15.11.2 AR2, §2014:15.12.2 AR2,
  §2023:15.13.3 AR2). The text bears two readings of the first.
  *Zero is excluded:* a positive number is greater than zero (the sign condition's POSITIVE is false for zero,
  §2014:8.8.4.1.6.3 GR1a), the standard writes "zero or a positive integer" or "zero or positive" where it admits zero
  (RANDOM, §2014:15.70.2 AR2; SQRT, §2014:15.78.2 AR2), and "nonzero" in the second rule is a repetition. Zero then sets
  EC-ARGUMENT-FUNCTION.
  *Zero is admitted:* the two rules stand side by side and differ in one word, so the word "nonzero" of the second is what excludes
  zero there, and the first, which lacks it, does not. Zero has a binary representation, all zero bits, which is all the
  returned-value rule asks of argument-1 (§2002:15.11.3 RV1, §2014:15.12.3 RV1, §2023:15.13.4 RV1), and it is the value
  FUNCTION INTEGER-OF-BOOLEAN returns for a boolean item of zeros, which the inverse function would otherwise refuse.
  **Determination:** the second reading, at `--std 2002`, `2014` and `2023`. A zero argument-1 returns argument-2 zero boolean
  positions and sets no exception condition; a negative argument-1 sets EC-ARGUMENT-FUNCTION, and so does an argument-2 that is zero or
  negative. The choice shows only while checking for EC-ARGUMENT-FUNCTION is enabled: with checking off, a rejected argument-1 has the same result
  (A.1 item 90). It is a reading of these two rules and extends to no other function. Where "a positive integer" stands without that
  contrast, zero is refused: ANNUITY argument-2 (§2014:15.9.2 AR3).
  <!-- maintainers: The one place is `ConversionFunctions.BooleanOfInteger`; witnessed at the three editions by
  `conformance:wiseowl/cases/15.13.3-Arguments-rules/pb8171_boolean_of_integer_zero`. -->
