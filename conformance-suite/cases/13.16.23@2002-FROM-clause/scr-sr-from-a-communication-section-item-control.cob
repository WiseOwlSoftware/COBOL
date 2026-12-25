*>--- conformance-case
*> id: scr-sr-from-a-communication-section-item-control
*> rules: [2002-SR-13.16.23.2-1]
*> accept: [2002]
*> requires: [A.4.2, communication-facility-removed-2014]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-from-a-communication-section-item: the same program without the violation;
*> the FROM clause names WS-A, an item of the working-storage
*> section, in place of the item CD-X of the communication section.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC107.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "ABC".
COMMUNICATION SECTION.
CD  CD-O FOR OUTPUT.
01  CD-R.
    05  CD-X PIC X(3).
    05  FILLER PIC X(20).
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
