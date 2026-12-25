*>--- conformance-case
*> id: scr-sr-group-with-erase-control
*> rules: [2002-SR-13.15.2-6, 2014-SR-13.17.2-6, SR-13.17.3-6]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-group-with-erase: the same program without the violation;
*> the group SCR-G has no ERASE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC008.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  SCR-G.
        10  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
