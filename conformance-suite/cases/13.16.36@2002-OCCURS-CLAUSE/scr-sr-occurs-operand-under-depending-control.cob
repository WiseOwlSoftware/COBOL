*>--- conformance-case
*> id: scr-sr-occurs-operand-under-depending-control
*> rules: [2002-SR-13.16.36.2-12, 2014-SR-13.18.38.2-13, SR-13.18.38.3-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-occurs-operand-under-depending: the same program with the table of WS-E described with OCCURS
*> 3 TIMES, without the DEPENDING phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC032.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9 VALUE 3.
01  WS-T.
    05  WS-G OCCURS 3 TIMES.
        10  WS-E PIC X(3).
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 PIC X(3) OCCURS 3 TIMES FROM WS-E.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
