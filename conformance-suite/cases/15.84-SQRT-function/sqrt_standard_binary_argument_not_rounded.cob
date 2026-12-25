*>--- conformance-case
*> id: sqrt_standard_binary_argument_not_rounded
*> rules: [RV-15.84.4-1, 2014-RV-15.78.3-1]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> "When standard-binary arithmetic, or standard-decimal arithmetic is in
*> effect, argument-1 is not rounded" (§2023:15.84.4 RV1). The phrase
*> STANDARD-BINARY is processor-dependent (§2023:A.3 item 2).
*> §2014:15.78.3 RV1 is the same rule for the three standard modes; there the
*> root is rounded to 113 significant bits (§2014:15.78.3 RV4).
*> A is 4 - 10**-30 and B is 4 + 10**-30, literals of 31 digits. A standard-
*> binary intermediate data item has 113 significant bits, so near 4 its
*> values stand less than 10**-33 apart, and the two square roots, within
*> 10**-33 of 2 - 2.5 * 10**-31 and of 2 + 2.5 * 10**-31, stand on either side
*> of 2. Fails if the argument is rounded to fewer digits, 4 then: both
*> roots are 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SQRTBIN.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION SQRT(3.999999999999999999999999999999) < 2
        DISPLAY "A BELOW 2"
    ELSE
        DISPLAY "A ROUNDED"
    END-IF
    IF FUNCTION SQRT(4.000000000000000000000000000001) > 2
        DISPLAY "B ABOVE 2"
    ELSE
        DISPLAY "B ROUNDED"
    END-IF
    STOP RUN.
