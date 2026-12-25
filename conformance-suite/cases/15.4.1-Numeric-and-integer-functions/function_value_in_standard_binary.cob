*>--- conformance-case
*> id: function_value_in_standard_binary
*> rules: [RV-15.4.1-p3, 2014-RV-15.4.1-p3]
*> accept: {from: 2014}
*> requires: [A.3-2]
*> source-format: free
*>---
*> §2023:15.4.1 (§2014:15.4.1): with standard-binary arithmetic "the returned
*> value for numeric and integer functions is contained in a temporary standard
*> data item in the intermediate form defined for the arithmetic mode in
*> effect". That form has 113 binary digits, so 0.1, 0.2 and 0.3 are rounded in
*> it (§2023:8.8.1.4.2 rule 1), and a comparison converts each operand that is
*> not in the form already (§2023:8.8.4.2.4).
*>   0.25 and 0.5 are exact: their sum is 0.75.
*>   Without an INTERMEDIATE ROUNDING clause the rounding is to the nearest
*>   value (§2023:11.9.11.3). The sum of the rounded 0.1 and 0.2, rounded
*>   again, is then not the rounded 0.3, so SUM(0.1 0.2) is not 0.3. The
*>   expression 0.1 + 0.2 is evaluated in the same way, so it is equal.
*>   The square of SQRT(2) is rounded in the form too, and the difference from
*>   2 is less than 10 to the power -30.
*> A compiler that holds the value in a decimal form says that SUM(0.1 0.2)
*> is 0.3; one that holds it in a binary form of 53 digits shows the last line
*> as INEXACT.
IDENTIFICATION DIVISION.
PROGRAM-ID. FNSTBIN.
OPTIONS.
    ARITHMETIC IS STANDARD-BINARY.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION SUM(0.25 0.5) = 0.75
        DISPLAY "0.25 0.5 EQUAL" ELSE DISPLAY "0.25 0.5 DIFFERENT" END-IF
    IF FUNCTION SUM(0.1 0.2) = 0.3
        DISPLAY "0.1 0.2 EQUAL" ELSE DISPLAY "0.1 0.2 DIFFERENT" END-IF
    IF FUNCTION SUM(0.1 0.2) = 0.1 + 0.2
        DISPLAY "EXPRESSION EQUAL" ELSE DISPLAY "EXPRESSION DIFFERENT"
    END-IF
    IF FUNCTION ABS(FUNCTION SQRT(2) * FUNCTION SQRT(2) - 2) < 1.0E-30
        DISPLAY "SQUARE ROOT 113 DIGITS"
    ELSE DISPLAY "SQUARE ROOT INEXACT" END-IF
    STOP RUN.
