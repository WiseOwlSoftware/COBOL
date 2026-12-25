*>--- conformance-case
*> id: scr-sr-foreground-color-a-communication-section-item-control
*> rules: [2002-SR-13.16.21.2-1]
*> accept: [2002]
*> requires: [A.4.2, communication-facility-removed-2014]
*> source-format: free
*>---
*> The control of scr-sr-foreground-color-a-communication-section-item: the same program without the violation; the
*> clause names WS-N, an unsigned integer of the working-storage section.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC024.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC 9 VALUE 1.
COMMUNICATION SECTION.
CD  CD-O FOR OUTPUT.
01  CD-R.
    05  CD-X PIC 9.
    05  FILLER PIC X(22).
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 FOREGROUND-COLOR WS-N VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
