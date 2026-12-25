*>--- conformance-case
*> id: scr-sr-occurs-second-dimension-differs-control
*> rules: [2002-SR-13.16.36.2-12, 2014-SR-13.18.38.2-13, SR-13.18.38.3-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-occurs-second-dimension-differs: the same program with the screen item occurring 4 times in
*> its second dimension, as the table of its FROM clause does.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC065.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-R OCCURS 2 TIMES.
        10  WS-E PIC X(3) OCCURS 4 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  OCCURS 2 TIMES.
        10  LINE PLUS 1 COLUMN PLUS 1 PIC X(3) OCCURS 4 TIMES FROM WS-E.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
