*>--- conformance-case
*> id: scr-sr-display-at-column-signed-control
*> rules: [2002-SR-14.8.10.2-3, 2014-SR-14.9.10.2-3, SR-14.9.11.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-display-at-column-signed: the same program with the COLUMN phrase of the DISPLAY naming WS-U,
*> an unsigned integer item with the value 1. The control executes the statement and then prints its result line.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC058.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC S99 VALUE 1.
01  WS-U PIC 99 VALUE 1.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY SCR AT COLUMN WS-U
    DISPLAY RESULT-GAP
    DISPLAY "OK"
    STOP RUN.
