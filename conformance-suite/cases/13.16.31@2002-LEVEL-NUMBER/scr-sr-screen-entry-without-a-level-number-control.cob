*>--- conformance-case
*> id: scr-sr-screen-entry-without-a-level-number-control
*> rules: [2002-SR-13.16.31.2-1, 2014-SR-13.18.33.2-1, SR-13.18.33.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-screen-entry-without-a-level-number: the same program without the violation;
*> the entry of SCR-B begins with the level-number 05.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC042.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
    05  SCR-B LINE 2 COLUMN 1 VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
