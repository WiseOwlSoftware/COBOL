*>--- conformance-case
*> id: scr-sr-to-subscripted-under-occurs-control
*> rules: [2002-SR-13.16.54.2-3, 2014-SR-13.18.56.2-3, SR-13.18.56.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-to-subscripted-under-occurs: the same program with the TO clause naming the table element
*> WS-E without a subscript.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC023.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-E PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 PIC X(3) OCCURS 3 TIMES TO WS-E.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
