*>--- conformance-case
*> id: scr-sr-display-at-column-no-integer-control
*> rules: [2002-SR-14.8.10.2-3, 2014-SR-14.9.10.2-3, SR-14.9.11.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-display-at-column-no-integer: the same program without the violation; the item WS-N is an
*> unsigned integer.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC059.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 99 VALUE 1.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY SCR AT COLUMN WS-N
    DISPLAY RESULT-GAP
    DISPLAY "OK"
    STOP RUN.
