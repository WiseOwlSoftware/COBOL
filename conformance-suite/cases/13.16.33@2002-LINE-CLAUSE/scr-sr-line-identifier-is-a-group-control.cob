*>--- conformance-case
*> id: scr-sr-line-identifier-is-a-group-control
*> rules: [2002-SR-13.16.33.2-12, 2014-SR-13.18.35.2-12, SR-13.18.35.3-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-line-identifier-is-a-group: the same program without the violation;
*> the LINE clause names the elementary unsigned integer WS-D in
*> place of the group WS-G.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC060.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-G.
    05  WS-D PIC 9(2) VALUE 5.
SCREEN SECTION.
01  SCR.
    05  LINE WS-D COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
