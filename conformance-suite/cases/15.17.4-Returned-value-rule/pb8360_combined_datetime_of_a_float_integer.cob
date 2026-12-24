*>--- conformance-case
*> id: pb8360_combined_datetime_of_a_float_integer
*> rules: [RV-15.17.4-1, 2014-RV-15.16.3-1]
*> accept: {from: 2014}
*> requires: [A.3-22]
*> source-format: free
*>---
*> kb/Work PB8360 - the value of COMBINED-DATETIME is that of argument-1 + (argument-2 / 100000) (§2023:15.17.4
*> RV1). Argument-1 is the integer part of a floating-point item, F = 2.75, so it is 2; with 50000 seconds the
*> value is 2.5. Native arithmetic gives an approximation of it (§2023:15.4.1), so each leg rounds. Each leg uses the value inside an expression and fails when the compiler gives the
*> call one form and the expression around it another (the program does not compile), or when 2.75 or 3 is
*> taken for argument-1:
*>   A  1 + 2.5 * 0.1 = 1.25                     B  1 + 0.1 / 2.5 = 1.04
*>   C  INTEGER-PART in place of INTEGER: 1.25   D  -2.5 + 3 = 0.5
*>   E  a condition, 2.5 * 0.1 beside 0.25       F  a reference modifier, the integer of 5.5: the fifth character
*>   G  ABS (2.5 * 0.1) * 0.1 + 1 = 1.025        H  the control, argument-1 in a fixed-point item: 1.25
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8360CDT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-LONG.
01 A PIC 9V9 VALUE 0.1.
01 I PIC 9 VALUE 2.
01 S PIC 9(5) VALUE 50000.
01 R PIC 9.9(4).
01 X PIC X(8) VALUE "abcdefgh".
PROCEDURE DIVISION.
MAIN.
    MOVE 2.75 TO F
    COMPUTE R ROUNDED = 1 + FUNCTION COMBINED-DATETIME(FUNCTION INTEGER(F) S) * A
    DISPLAY "A " R
    COMPUTE R ROUNDED = 1 + A / FUNCTION COMBINED-DATETIME(FUNCTION INTEGER(F) S)
    DISPLAY "B " R
    COMPUTE R ROUNDED = 1 + FUNCTION COMBINED-DATETIME(FUNCTION INTEGER-PART(F) S) * A
    DISPLAY "C " R
    COMPUTE R ROUNDED = (- FUNCTION COMBINED-DATETIME(FUNCTION INTEGER(F) S)) + 3
    DISPLAY "D " R
    IF FUNCTION COMBINED-DATETIME(FUNCTION INTEGER(F) S) * A > 0.2499
        AND FUNCTION COMBINED-DATETIME(FUNCTION INTEGER(F) S) * A < 0.2501
        DISPLAY "E OK" ELSE DISPLAY "E NO" END-IF
    DISPLAY "F " X(FUNCTION INTEGER(FUNCTION COMBINED-DATETIME(FUNCTION INTEGER(F) S) * 2 + 0.5):1)
    COMPUTE R ROUNDED = 1 + FUNCTION ABS(FUNCTION COMBINED-DATETIME(FUNCTION INTEGER(F) S) * A) * A
    DISPLAY "G " R
    COMPUTE R ROUNDED = 1 + FUNCTION COMBINED-DATETIME(I S) * A
    DISPLAY "H " R
    STOP RUN.
