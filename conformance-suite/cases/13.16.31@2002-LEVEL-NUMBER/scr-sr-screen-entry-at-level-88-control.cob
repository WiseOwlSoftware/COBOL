*>--- conformance-case
*> id: scr-sr-screen-entry-at-level-88-control
*> rules: [2002-SR-13.16.31.2-6, 2014-SR-13.18.33.2-6, SR-13.18.33.3-6]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> The control of scr-sr-screen-entry-at-level-88: the same program without the violation; the entry has the
*> level-number 05.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC014.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  LINE 2 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
