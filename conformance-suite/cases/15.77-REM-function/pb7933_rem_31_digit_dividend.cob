*>--- conformance-case
*> id: pb7933_rem_31_digit_dividend
*> rules: [RV-15.77.4-1, 2002-RV-15.64.3-1,
*>    2014-RV-15.6-T22.66, RV-15.6-T21.71, 2014-RV-15.72.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> kb/Work PB7933 - REM of a 31-digit integer by a divisor with fraction
*> digits. 15.77.4 RV1 (2002: 15.64.3 RV1; 2014: 15.72.3 RV1):
*>   a - (b * FUNCTION INTEGER-PART (a / b)).
*> 15.77.3 lets both arguments be numeric, with no limit but a nonzero
*> argument-2.
*>
*> A = 9 * 10**30 + 1 and S = 1.00000001. With Q the integer part of A / S,
*> A - S * Q = 0.08999999 (exact rational arithmetic), a value the receiver
*> holds. At one scale A needs 39 digits; a processor that aligns the two
*> first ends the run or raises a size error.
*>   REV: S is below A, so the quotient's integer part is 0 and the
*>   remainder is S itself.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7933.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(31) VALUE 9000000000000000000000000000001.
01 N PIC S9(31) VALUE -9000000000000000000000000000001.
01 S PIC 9V9(8) VALUE 1.00000001.
01 E PIC -9.9(8).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION REM(A S) TO E
    DISPLAY "MOVE " E
    MOVE 0 TO E
    COMPUTE E = FUNCTION REM(A S)
        ON SIZE ERROR DISPLAY "SIZE ERROR"
        NOT ON SIZE ERROR DISPLAY "COMP " E
    END-COMPUTE
    IF FUNCTION REM(A S) = 0.08999999
        DISPLAY "REL EQ"
    ELSE
        DISPLAY "REL NE"
    END-IF
    MOVE FUNCTION REM(N S) TO E
    DISPLAY "NEG  " E
    MOVE FUNCTION REM(S A) TO E
    DISPLAY "REV  " E
    STOP RUN.
