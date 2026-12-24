*>--- conformance-case
*> id: suite23-compile-time-intermediate-out-of-range
*> rules: [SR-7.3.6.2-2]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: suite23_compile_time_result_as_a_size
*> source-format: free
*>---
*> §2023:7.3.6.2 SR2: "The implementor shall define and document any rules restricting the precision and/or magnitude and/or range
*> of permissible values for the intermediate results needed to evaluate the arithmetic expression."
*> The product is 2 to the power 128. If the implementor's rules exclude it, the expression violates them, and the mechanism of
*> §2023:4.2.2 has to say so. If they permit it, K is far above 31 under every precision and rounding, and PIC 9(K) violates
*> §2023:13.18.40.3 SR14, which allows 1 through 31 digit positions. Both are reported at the marked line; only silence is wrong.
*> Fails if the product wraps around in 32, 64 or 128 bits: K is then 5, and the line is accepted without a word.
*> Which values are excluded, and the intermediate rounding, are the implementor's (implementor-only.json).
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CTSZ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 18446744073709551616 * 18446744073709551616 + 5. 01 X PIC 9(K). *> <<
PROCEDURE DIVISION.
MAIN-P.
    MOVE ZERO TO X
    IF FUNCTION LENGTH (X) = 21
        DISPLAY "SIZE AS WRITTEN"
    ELSE
        DISPLAY "ANOTHER SIZE"
    END-IF
    STOP RUN.
