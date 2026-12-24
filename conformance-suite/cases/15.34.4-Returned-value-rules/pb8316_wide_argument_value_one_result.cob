*>--- conformance-case
*> id: pb8316_wide_argument_value_one_result
*> rules: [RV-15.34.4-1, RV-15.35.4-1, RV-15.59.4-1]
*> accept: {from: 2002}
*> requires: [A.3-22]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8316 - the returned value is a function of argument-1's VALUE:
*>   §2023:15.34.1, "The EXP function returns an approximation of the
*>   value of e raised to the power of the argument", and so for EXP10. A
*>   and B are multiples of powers of 1/2 whose product has at most 53
*>   significant bits and more than 34 decimal digits, so the FLOAT-LONG
*>   item F holds the product exactly. The argument is given as F, as the
*>   product, and as the value MAX selects from the product and a smaller
*>   item. WiseOwl COBOL gives one value one approximation, so the results
*>   are equal.
*> NOT PORTABLE: under native arithmetic "the characteristics and
*>   representation of the returned value are defined by the implementor"
*>   (§2023:15.4.1), who may give one value two.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8316B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A  PIC 9V9(21) VALUE 2.157718658447265625.
01 B  PIC 9V9(20) VALUE 1.00023937225341796875.
01 W  PIC S9 VALUE -1.
01 F  USAGE FLOAT-LONG.
01 R1 USAGE FLOAT-LONG.
01 R2 USAGE FLOAT-LONG.
01 R3 USAGE FLOAT-LONG.
01 N  PIC X(5).
PROCEDURE DIVISION.
MAIN.
    MOVE "EXP" TO N
    COMPUTE F = A * B
    IF F = A * B DISPLAY "ONE ARGUMENT" ELSE DISPLAY "TWO ARGUMENTS" END-IF
    COMPUTE R1 = FUNCTION EXP (F)
    COMPUTE R2 = FUNCTION EXP (A * B)
    COMPUTE R3 = FUNCTION EXP (FUNCTION MAX (A * B W))
    PERFORM SHOW
    MOVE "EXP10" TO N
    MOVE 4.004381656646728515625 TO A
    MOVE 1.00070667266845703125 TO B
    COMPUTE F = A * B
    IF F = A * B DISPLAY "ONE ARGUMENT" ELSE DISPLAY "TWO ARGUMENTS" END-IF
    COMPUTE R1 = FUNCTION EXP10 (F)
    COMPUTE R2 = FUNCTION EXP10 (A * B)
    COMPUTE R3 = FUNCTION EXP10 (FUNCTION MAX (A * B W))
    PERFORM SHOW
    STOP RUN.
SHOW.
    IF R1 = R2 AND R1 = R3
        DISPLAY N " ONE RESULT"
    ELSE
        DISPLAY N " NOT ONE: " R1 " " R2 " " R3
    END-IF.
