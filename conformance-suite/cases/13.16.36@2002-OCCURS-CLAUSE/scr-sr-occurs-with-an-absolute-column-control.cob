*>--- conformance-case
*> id: scr-sr-occurs-with-an-absolute-column-control
*> rules: [2002-SR-13.16.36.2-13, 2014-SR-13.18.38.2-14, SR-13.18.38.3-14]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-occurs-with-an-absolute-column: the same program with the COLUMN clause of the entry with the
*> OCCURS clause written with the PLUS phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC033.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  COLUMN PLUS 5 VALUE "AB" OCCURS 3 TIMES.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
