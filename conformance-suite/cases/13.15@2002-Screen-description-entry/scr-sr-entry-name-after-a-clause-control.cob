*>--- conformance-case
*> id: scr-sr-entry-name-after-a-clause-control
*> rules: [2002-SR-13.15.2-1, 2014-SR-13.17.2-1, SR-13.17.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-entry-name-after-a-clause: the same program without the violation;
*> the name SCR-A follows the level-number, before the LINE clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC003.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  SCR-A LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
