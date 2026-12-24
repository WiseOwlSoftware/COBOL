*>--- conformance-case
*> id: pb7932_mod_rem_standard_decimal_expression
*> rules: [RV-15.4.1-1, RV-15.64.4-1, RV-15.77.4-1,
*>    2014-RV-15.60.3-1]
*> accept: {from: 2014}
*> requires: [A.3-3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7932 - MOD and REM under STANDARD-DECIMAL arithmetic are
*> their equivalent arithmetic expressions, each operation rounded to 34
*> digits. 15.4.1 RV1: under a standard mode the returned value equals the
*> equivalent arithmetic expression's; 15.64.4 RV1 and 15.77.4 RV1:
*>   a - (b * FUNCTION INTEGER (a / b)), and INTEGER-PART for REM.
*>
*> With a = X * Y = 10**37 and b = 7:
*>   a / b = 1428571428571428571428571428571428571.43 rounds to the
*>     34 digits 1428571428571428571428571428571429 * 10**3, an integer.
*>   b * that = 10000000000000000000000000000000003 * 10**3, 35 digits,
*>     rounds to 10**37.
*>   a - that = 0.
*> The integer remainder of 10**37 by 7 is 3, and by 11 it is 10: a
*> processor that keeps every digit of a gives those. REL compares each
*> function with its expression written out, a second way to see it.
*> C is a 31-digit integer: its quotient by 7 rounds to no other integer,
*> so C and -C give the exact remainders 2, 5 and -2.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7932.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9(19) VALUE 1000000000000000000.
01 Y PIC 9(20) VALUE 10000000000000000000.
01 C PIC S9(31) VALUE 9999999999999999999999999999999.
01 E PIC -99.
PROCEDURE DIVISION.
MAIN.
    COMPUTE E = FUNCTION MOD(X * Y 7)
    DISPLAY "MOD " E
    COMPUTE E = FUNCTION REM(X * Y 7)
    DISPLAY "REM " E
    COMPUTE E = FUNCTION MOD(X * Y 11)
    DISPLAY "MOD " E
    COMPUTE E = FUNCTION REM(- X * Y 11)
    DISPLAY "REM " E
    IF FUNCTION MOD(X * Y 7)
        = X * Y - (7 * FUNCTION INTEGER(X * Y / 7))
        DISPLAY "MOD REL EQ"
    ELSE
        DISPLAY "MOD REL NE"
    END-IF
    IF FUNCTION REM(X * Y 7)
        = X * Y - (7 * FUNCTION INTEGER-PART(X * Y / 7))
        DISPLAY "REM REL EQ"
    ELSE
        DISPLAY "REM REL NE"
    END-IF
    MOVE FUNCTION MOD(C 7) TO E
    DISPLAY "C MOD " E
    MOVE FUNCTION MOD(- C 7) TO E
    DISPLAY "C MOD " E
    MOVE FUNCTION REM(- C 7) TO E
    DISPLAY "C REM " E
    STOP RUN.
