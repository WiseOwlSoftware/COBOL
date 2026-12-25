*>--- conformance-case
*> id: scr-sr-accept-at-column-signed-control
*> rules: [2002-SR-14.8.1.2-5, 2014-SR-14.9.1.2-5, SR-14.9.1.3-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-sr-accept-at-column-signed-control.in
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-accept-at-column-signed: the same program with the COLUMN phrase of the ACCEPT naming WS-U,
*> an unsigned integer item with the value 1. The control executes the statement: the operator keys ABC into the
*> field, which holds spaces, and the enter key, and WS-A receives ABC (§2002:14.8.1.3 GR22).
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC057.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC S99 VALUE 1.
01  WS-U PIC 99 VALUE 1.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SCR AT COLUMN WS-U
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
