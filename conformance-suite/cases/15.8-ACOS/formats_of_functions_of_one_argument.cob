*>--- conformance-case
*> id: formats_of_functions_of_one_argument
*> rules: [FMT-15.8.2, FMT-15.10.2, FMT-15.11.2, FMT-15.20.2,
*>    RV-15.89.4-1, FMT-15.36.2, FMT-15.24.2, AR-15.24.3-1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> Each function with the one argument its general format has: a
*> literal, an item or an arithmetic expression. The value tells the
*> function: acos 0.5 = 1.0472, asin 0.5 = 0.5236, atan 1 = 0.7854, cos
*> 1 = 0.5403, tan 1 = 1.5574 and tan -0.5 = -0.5463, 5 factorial =
*> 120. DAY-OF-INTEGER of integer date 1 (1601-01-01, §2023:15.5.2) is
*> 1601001, of 3067671 (9999-12-31) 9999365.
*> Fails if one function gives the value of another.
IDENTIFICATION DIVISION.
PROGRAM-ID. ONEARG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 HALF PIC 9V9 VALUE 0.5.
01 ONE PIC 9 VALUE 1.
01 LAST-DAY PIC 9(7) VALUE 3067671.
01 R PIC -9.99.
01 I PIC Z(6)9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE R ROUNDED = FUNCTION ACOS(HALF)
    DISPLAY "ACOS " R
    COMPUTE R ROUNDED = FUNCTION ASIN(0.5)
    DISPLAY "ASIN " R
    COMPUTE R ROUNDED = FUNCTION ATAN(HALF + 0.5)
    DISPLAY "ATAN " R
    COMPUTE R ROUNDED = FUNCTION COS(ONE)
    DISPLAY "COS " R
    COMPUTE R ROUNDED = FUNCTION TAN(ONE)
    DISPLAY "TAN " R
    COMPUTE R ROUNDED = FUNCTION TAN(- HALF)
    DISPLAY "TAN " R
    COMPUTE I = FUNCTION FACTORIAL(5)
    DISPLAY "FACTORIAL " I
    COMPUTE I = FUNCTION FACTORIAL(ONE + 2)
    DISPLAY "FACTORIAL " I
    COMPUTE I = FUNCTION DAY-OF-INTEGER(ONE)
    DISPLAY "DAY " I
    COMPUTE I = FUNCTION DAY-OF-INTEGER(LAST-DAY)
    DISPLAY "DAY " I
    STOP RUN.
