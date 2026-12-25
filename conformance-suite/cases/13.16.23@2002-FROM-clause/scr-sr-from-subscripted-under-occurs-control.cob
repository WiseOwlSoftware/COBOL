*>--- conformance-case
*> id: scr-sr-from-subscripted-under-occurs-control
*> rules: [2002-SR-13.16.23.2-3, 2014-SR-13.18.25.2-3, SR-13.18.25.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-from-subscripted-under-occurs: the same program without the violation;
*> the FROM clause names the table element WS-E without a
*> subscript.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC022.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-E PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE PLUS 1 COLUMN 1 PIC X(3) OCCURS 3 TIMES FROM WS-E.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
