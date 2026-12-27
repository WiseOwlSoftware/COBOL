- **D-NUMVAL-F-CAPACITY — NUMVAL-F — a value the intermediate data item cannot contain is a size error, not an argument error
  (§2014:8.8.1.3.1 GR2; §2023:15.95.4 RV1b 6).** This entry speaks for COBOL-2014 and COBOL-2023. `NUMVAL-F ("7E+7000")` under
  standard-decimal arithmetic, or `NUMVAL-F ("7E+1000")` under the standard arithmetic of 2014, has the form the argument rules ask for,
  and its value is outside the intermediate data item. The argument rules of NUMVAL-F state no magnitude.
  **2014:** the item of TEST-NUMVAL-F about the capacity is part of a NOTE, and the rule of the intermediate item names the conditions: a size
  exception exists "if the value is too large or too small, respectively, to be contained in a standard intermediate data item"
  (`§2014:8.8.1.3.1 GR2`). **2023:** `§2023:15.95.4 RV1b` 6 is numbered text, by which TEST-NUMVAL-F reports a
  value that "exceeds the capacity of the standard intermediate data item used for that mode of arithmetic", and `§2023:15.3 p5` sets
  EC-ARGUMENT-FUNCTION for an incorrect value of an argument "or for the returned value according to the rules specified in the function
  definition". EC-ARGUMENT-FUNCTION can be read from them. But RV1b 6 defines the value of TEST-NUMVAL-F, and no rule of
  NUMVAL-F's own definition limits the magnitude. **Determination:** at both editions the condition is EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW, the
  condition the same value has as a literal or as the result of an operation. A portable program does not depend on which it is at 2023.
  <!-- maintainers: Code: `NumvalFunctions.cs`. Witness: `conformance:wiseowl/cases/15.69.4-Returned-values-rules/pb9204_numval_f_beyond_the_intermediate_item`. -->
