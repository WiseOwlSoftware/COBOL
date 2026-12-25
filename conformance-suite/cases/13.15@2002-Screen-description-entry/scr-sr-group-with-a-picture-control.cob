*>--- conformance-case
*> id: scr-sr-group-with-a-picture-control
*> rules: [2002-SR-13.15.2-6, 2014-SR-13.17.2-6, SR-13.17.3-6, 2002-SR-13.16.38.2-1, 2014-SR-13.18.40.2-1,
*>    SR-13.18.40.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-group-with-a-picture: the same program without the violation;
*> the group SCR-G has neither the PICTURE clause nor the FROM
*> clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC007.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-G.
        10  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
