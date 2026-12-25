*>--- conformance-case
*> id: scr-sr-using-a-category-move-does-not-receive-control
*> rules: [2002-SR-13.16.59.2-1, 2014-SR-13.18.61.2-1, SR-13.18.61.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-using-a-category-move-does-not-receive: the same program with the USING clause naming WS-A,
*> an alphanumeric item, which a MOVE statement allows to send to and to receive from an alphanumeric-edited item.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC036.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3) VALUE 7.
01  WS-A PIC X(4) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(2)BX USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
