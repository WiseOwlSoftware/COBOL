*>--- conformance-case
*> id: table-value-of-a-boolean-item-alphanumeric-ok
*> rules: [SR-13.18.63.3-16, SR-13.18.63.3-10, 2002-SR-13.16.61.2-6,
*>    2014-SR-13.18.63.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of table-value-of-a-boolean-item-alphanumeric: the same
*> program without the violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. TBVBC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  T.
    05  B PIC 1(2) OCCURS 3 VALUES B"01" B"10" FROM (1).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
