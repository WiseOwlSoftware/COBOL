*>--- conformance-case
*> id: pb9200_operation_outside_binary64_by_name
*> rules: [GR-14.7.5-5, GR-14.7.5-L3.3, GR-14.7.5-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The conditions of an operation whose own value is outside the range of
*> WiseOwl COBOL's binary64 intermediate (docs/CONFORMANCE.md DOC-A.1-179 (5)),
*> by name. R ** N is 1.0E-400 and T ** N is 1.0E+400, exact values binary64 does
*> not hold. A product or quotient of two nonzero values is nonzero, so one that
*> is nearer to zero is EC-SIZE-UNDERFLOW and one that is farther is
*> EC-SIZE-OVERFLOW. H / R ** N is no division by zero: 1.0E-400 is not zero.
*> A sum with a value past the range is past it too, in a function as well.
*> The last two lines are divisions by zero. D keeps its content throughout.
>>TURN EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9200C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 H USAGE FLOAT-LONG VALUE 2.
01 ZERO-F USAGE FLOAT-LONG VALUE 0.
01 S USAGE FLOAT-LONG VALUE 1.0E-200.
01 B USAGE FLOAT-LONG VALUE 1.0E+200.
01 R PIC 9V99 VALUE 0.01.
01 T PIC 9(3) VALUE 100.
01 N PIC 9(3) VALUE 200.
01 D PIC 9 VALUE 7.
01 EN PIC X(20).
PROCEDURE DIVISION.
DECLARATIVES.
SZ SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
SZ-1.
    MOVE FUNCTION EXCEPTION-STATUS TO EN
    DISPLAY EN "|".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-1.
    DISPLAY "1"
    COMPUTE D = H * R ** N
    DISPLAY "2"
    COMPUTE D = R ** N / H
    DISPLAY "3"
    COMPUTE D = H / R ** N
    DISPLAY "4"
    COMPUTE D = H / T ** N
    DISPLAY "5"
    COMPUTE D = H * T ** N
    DISPLAY "6"
    COMPUTE D = H + T ** N
    DISPLAY "7"
    COMPUTE D = FUNCTION SUM (H T ** N)
    DISPLAY "8"
    COMPUTE D = H / ZERO-F
    DISPLAY "9"
    COMPUTE D = H / (R ** N * ZERO-F)
    DISPLAY "D " D
    STOP RUN.
