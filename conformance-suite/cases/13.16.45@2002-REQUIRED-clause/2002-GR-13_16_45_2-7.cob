*>--- conformance-case
*> id: 2002-GR-13_16_45_2-7
*> rules: [2002-GR-13.16.45.2-7, 2014-GR-13.18.47.2-7, GR-13.18.47.3-7]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_45_2-7.in
*> source-format: free
*>---
*> §2002:13.16.45.2 GR7: "If a REQUIRED clause is specified in a group screen item, it applies to each elementary
*> input screen item in that group." An alphanumeric item satisfies the clause when it "contains at least one
*> non-space character" (§2002:13.16.45.2 GR3). The group has the clause and two items without one. In an ACCEPT of
*> each item alone the enter key is rejected while the item is empty, and Y, then Z, and the enter key follow. A
*> compiler that does not apply the clause of the group to an item ends its ACCEPT with an empty item. The standard
*> input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.18.47.2 GR7, §2023:13.18.47.3 GR7.
IDENTIFICATION DIVISION.
PROGRAM-ID. REQGRP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE SPACES.
01  WS-C PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  G1 REQUIRED.
        10  F1 LINE 1 COLUMN 1 PIC X(3) USING WS-A.
        10  F2 LINE 2 COLUMN 1 PIC X(3) USING WS-B.
    05  F3 LINE 3 COLUMN 1 PIC X(3) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F1 END-ACCEPT
    ACCEPT F2 END-ACCEPT
    ACCEPT F3 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST OF THE GROUP=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND OF THE GROUP=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACCEPT=" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
