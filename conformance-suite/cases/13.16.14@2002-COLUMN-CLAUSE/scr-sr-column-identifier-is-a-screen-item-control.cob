*>--- conformance-case
*> id: scr-sr-column-identifier-is-a-screen-item-control
*> rules: [2002-SR-13.16.14.2-12, 2014-SR-13.18.14.2-12, SR-13.18.14.3-12, 2002-GR-8.4.2.1-p1, 2014-GR-8.4.2.1-p1,
*>    GR-8.4.3.1.1-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-column-identifier-is-a-screen-item: the same program without the violation;
*> the COLUMN clause names WS-N, an item of the working-storage
*> section, in place of the screen item SCR-N.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC102.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9(2) VALUE 5.
SCREEN SECTION.
01  SCR.
    05  SCR-N LINE 1 COLUMN 1 PIC 9(2) FROM WS-N.
    05  LINE 2 COLUMN WS-N VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
