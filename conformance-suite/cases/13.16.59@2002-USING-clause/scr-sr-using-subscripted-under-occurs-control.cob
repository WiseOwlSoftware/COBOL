*>--- conformance-case
*> id: scr-sr-using-subscripted-under-occurs-control
*> rules: [2002-SR-13.16.59.2-4, 2014-SR-13.18.61.2-4, SR-13.18.61.3-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-using-subscripted-under-occurs: the same program with the USING clause naming the table
*> element WS-E without a subscript.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC024.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-E PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 PIC X(3) OCCURS 3 TIMES USING WS-E.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
