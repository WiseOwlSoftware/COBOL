*>--- conformance-case
*> id: digits_in_a_boolean_literal
*> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of fullwidth-digit-in-a-boolean-literal: the literal holds the basic digits 1 and 0.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24BOOC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 1(2) USAGE DISPLAY.
PROCEDURE DIVISION.
MAIN-P.
    MOVE B"10" TO B
    IF B = B"10" DISPLAY "10" END-IF
    STOP RUN.
