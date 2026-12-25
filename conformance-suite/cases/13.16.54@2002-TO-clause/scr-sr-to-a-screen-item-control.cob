*>--- conformance-case
*> id: scr-sr-to-a-screen-item-control
*> rules: [2002-SR-13.16.54.2-2, 2014-SR-13.18.56.2-2, SR-13.18.56.3-2, 2002-GR-8.4.2.1-p1, 2014-GR-8.4.2.1-p1,
*>    GR-8.4.3.1.1-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-to-a-screen-item: the same program with the TO clause naming WS-A, an item of the
*> working-storage section, in place of the screen item SCR-A.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC035.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
SCREEN SECTION.
01  SCR.
    05  SCR-A LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
