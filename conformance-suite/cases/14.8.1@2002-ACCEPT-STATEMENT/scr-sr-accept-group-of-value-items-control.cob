*>--- conformance-case
*> id: scr-sr-accept-group-of-value-items-control
*> rules: [2002-SR-14.8.1.2-4, 2014-SR-14.9.1.2-4, SR-14.9.1.3-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-sr-accept-group-of-value-items-control.in
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-accept-group-of-value-items: the same program with a second screen item in the group, with
*> the USING clause. The control executes the statement: the operator keys XYZ into that field, which holds spaces,
*> and the enter key, and WS-A receives XYZ (§2002:14.8.1.3 GR22).
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC048.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "ABC".
    05  LINE 2 COLUMN 1 PIC X(3) USING WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SCR
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
