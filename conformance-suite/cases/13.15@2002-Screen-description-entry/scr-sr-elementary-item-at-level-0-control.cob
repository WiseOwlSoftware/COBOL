*>--- conformance-case
*> id: scr-sr-elementary-item-at-level-0-control
*> rules: [2002-SR-13.15.2-5, 2014-SR-13.17.2-5, SR-13.17.3-5, 2002-SR-13.16.31.2-6, 2014-SR-13.18.33.2-6,
*>    SR-13.18.33.3-6]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-elementary-item-at-level-0: the same program without the violation; the item has the
*> level-number 05.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC011.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 2 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
