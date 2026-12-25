*>--- conformance-case
*> id: scr-sr-occurs-three-dimensions-control
*> rules: [2002-SR-13.16.36.2-11, 2014-SR-13.18.38.2-12, SR-13.18.38.3-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-occurs-three-dimensions: the same program with the last screen item without its OCCURS
*> clause, so that the table has two dimensions, the maximum.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC028.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  OCCURS 2 TIMES.
        10  OCCURS 2 TIMES.
            15  LINE PLUS 1 COLUMN PLUS 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
