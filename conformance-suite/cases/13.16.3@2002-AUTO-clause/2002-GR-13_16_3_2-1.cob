*>--- conformance-case
*> id: 2002-GR-13_16_3_2-1
*> rules: [2002-GR-13.16.3.2-1, 2014-GR-13.18.3.2-1, GR-13.18.3.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_3_2-1.in
*> source-format: free
*>---
*> §2002:13.16.3.2 GR1: "An AUTO clause specified at the group level applies to each input screen item in that
*> group." The group has the AUTO clause and two items without one. An ACCEPT of each item alone ends when its third
*> character is keyed (§2002:13.16.3.2 GR5), so ABC and DEF need no enter key and GHI goes to the third ACCEPT. A
*> compiler that does not apply the clause of the group to an item waits there for the enter key, and that item takes
*> the last characters. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.18.3.2 GR1, §2023:13.18.3.3 GR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. AUTOGRP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  WS-C PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  G1 AUTO.
        10  F1 LINE 1 COLUMN 1 PIC X(3) TO WS-A.
        10  F2 LINE 2 COLUMN 1 PIC X(3) TO WS-B.
    05  F3 LINE 3 COLUMN 1 PIC X(3) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F1 END-ACCEPT
    ACCEPT F2 END-ACCEPT
    ACCEPT F3 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST OF THE GROUP=" WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND OF THE GROUP=" WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACCEPT=" WS-C DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
