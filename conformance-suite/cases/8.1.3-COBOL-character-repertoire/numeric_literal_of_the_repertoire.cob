*>--- conformance-case
*> id: numeric_literal_of_the_repertoire
*> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of 2014-SR-8_1_2-p1-numeric-literal: the literal is of the digits 1 and 2 of the COBOL character repertoire.
IDENTIFICATION DIVISION.
PROGRAM-ID. NUMFWC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 99 VALUE 30.
PROCEDURE DIVISION.
    ADD 12 TO N.
    IF N = 42 DISPLAY "42".
    STOP RUN.
