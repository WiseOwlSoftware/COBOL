*>--- conformance-case
*> id: scr-sr-from-subscripted-below-occurs-control
*> rules: [2002-SR-13.16.23.2-3, 2014-SR-13.18.25.2-3, SR-13.18.25.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-from-subscripted-below-occurs: the same program without the violation; the clause names the
*> table element without a subscript.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC038.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-E PIC X(3) OCCURS 3 TIMES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  OCCURS 3 TIMES LINE PLUS 1.
        10  COLUMN 1 PIC X(3) FROM WS-E.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
