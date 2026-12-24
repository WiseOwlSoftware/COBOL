*>--- conformance-case
*> id: suite23_compile_time_result_as_a_size
*> rules: [GR-7.3.6.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.6.3 GR1: "The order of precedence and the rules for evaluation of compile-time arithmetic expressions are shown in
*> 8.8.1, Arithmetic expressions." The product comes before the sum: 4 * 4 + 5 is 21, the number of digit positions of X.
*> The control of suite23-compile-time-intermediate-out-of-range.
*> Fails if the expression is refused, or if the sum is formed first (36, which is refused).
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CTSZ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 4 * 4 + 5. 01 X PIC 9(K).
PROCEDURE DIVISION.
MAIN-P.
    MOVE ZERO TO X
    IF FUNCTION LENGTH (X) = 21
        DISPLAY "SIZE AS WRITTEN"
    ELSE
        DISPLAY "ANOTHER SIZE"
    END-IF
    STOP RUN.
