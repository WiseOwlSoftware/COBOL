*>--- conformance-case
*> id: 2002-GR-13_16_23_3-1-2-control
*> rules: [2002-GR-13.16.23.3-1, 2014-GR-13.18.25.3-1, GR-13.18.25.4-1, 2002-SR-14.8.1.2-4, 2014-SR-14.9.1.2-4,
*>    SR-14.9.1.3-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_23_3-1-2-control.in
*> source-format: free
*>---
*> The control of 2002-GR-13_16_23_3-1-2: the same program without the violation; the item has a TO clause too. The
*> control executes the statement: the operator keys ABC into the field, which holds spaces, and the enter key, and
*> WS-A receives ABC (§2002:14.8.1.3 GR22).
IDENTIFICATION DIVISION.
PROGRAM-ID. RBC064.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-A TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SCR
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
