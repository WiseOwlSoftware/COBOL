*>--- conformance-case
*> id: scr-sr-to-a-category-move-does-not-allow-control
*> rules: [2002-SR-13.16.54.2-1, 2014-SR-13.18.56.2-1, SR-13.18.56.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-to-a-category-move-does-not-allow: the same program with the TO clause naming WS-A, an
*> alphanumeric item, which a MOVE statement allows to receive from an alphanumeric-edited item.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC034.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(3) VALUE 7.
01  WS-A PIC X(4) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(2)BX TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
