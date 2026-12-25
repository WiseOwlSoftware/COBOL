*>--- conformance-case
*> id: scr-sr-usage-packed-decimal-on-a-group-control
*> rules: [2002-SR-13.16.58.2-16, 2014-SR-13.18.60.2-17, SR-13.18.60.3-17]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-usage-packed-decimal-on-a-group: the same program with USAGE DISPLAY on the group screen item
*> SCR-G.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC064.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3) VALUE 7.
SCREEN SECTION.
01  SCR.
    05  SCR-G USAGE DISPLAY.
        10  LINE 1 COLUMN 1 PIC 9(3) USING WS-N.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
