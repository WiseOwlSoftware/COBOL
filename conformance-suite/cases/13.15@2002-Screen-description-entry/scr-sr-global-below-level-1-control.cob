*>--- conformance-case
*> id: scr-sr-global-below-level-1-control
*> rules: [2002-SR-13.15.2-2, 2014-SR-13.17.2-2, SR-13.17.3-2, 2002-SR-13.16.25.2-1, 2014-SR-13.18.27.2-1,
*>    SR-13.18.27.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-global-below-level-1: the same program without the violation;
*> the item of level 5 has no GLOBAL clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC005.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  SCR-A LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
