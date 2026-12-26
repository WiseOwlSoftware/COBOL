*>--- conformance-case
*> id: scr-sr-usage-object-reference-control
*> rules: [2002-SR-13.16.58.2-16, 2014-SR-13.18.60.2-17, SR-13.18.60.3-17]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-usage-object-reference: the same program without the violation; the item has no USAGE
*> clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC051.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  BELL.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
