*>--- conformance-case
*> id: scr-sr-to-a-communication-section-item-control
*> rules: [2002-SR-13.16.54.2-2]
*> accept: [2002]
*> requires: [A.4.2, communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-to-a-communication-section-item: the same program with the TO clause naming WS-A, an item of
*> the working-storage section, in place of the item CD-X of the communication section.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC110.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
COMMUNICATION SECTION.
CD  CD-O FOR OUTPUT.
01  CD-R.
    05  CD-X PIC X(3).
    05  FILLER PIC X(20).
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
