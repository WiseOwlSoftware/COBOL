*>--- conformance-case
*> id: 2002-DOC-B_1-62
*> rules: [2002-DOC-B.1-62]
*> accept: [2002]
*> source-format: free
*>---
*> ISO/IEC 1989:2002 8.3.1.2.2.2 item 3: the exponent has at most three digits; its permitted
*> value range is implementor-defined (docs/conformance/7/DOC-A.1-82.md: the decimal128 range,
*> so every three-digit exponent is permitted at 2002). Both extremes compile and keep their value:
*> a compiler with a binary64 range would refuse both, turn 1.0E+999 into an infinity (the quotient
*> is then not 10) or underflow 1.0E-999 to zero.
IDENTIFICATION DIVISION.
PROGRAM-ID. D2002B162.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 Q PIC 99V9.
01 Z PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN.
    COMPUTE Q = 1.0E+999 / 1.0E+998
    IF Q = 10 DISPLAY "MAX HELD" ELSE DISPLAY "MAX LOST " Q END-IF
    IF 1.0E-999 > Z DISPLAY "MIN HELD" ELSE DISPLAY "MIN LOST" END-IF
    STOP RUN.
