*>--- conformance-case
*> id: 2002-GR-13_16_24_2-1
*> rules: [2002-GR-13.16.24.2-1, 2014-GR-13.18.26.2-1, GR-13.18.26.3-1, DOC-A.4.2-15, 2014-DOC-A.4.1-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_24_2-1.in
*> source-format: free
*>---
*> §2002:13.16.24.2 GR1: "If a FULL clause is specified at the group level, it applies to each elementary input screen
*> item in that group that does not have the JUSTIFIED clause specified." An alphanumeric item satisfies the clause
*> when "either the entire item shall contain spaces, or both the first and last character positions shall contain
*> non-space characters" (§2002:13.16.24.2 GR3a). The first item of the group gets AB and the enter key, which is
*> rejected; CCC and the enter key follow. The JUSTIFIED item starts as spaces and gets XY and the enter key, which
*> ends its ACCEPT. The last item of the group gets DE and the enter key, rejected as in the first, then FFF and the
*> enter key; QQQ goes to the last ACCEPT. A compiler that does not apply the clause of the group ends the first ACCEPT
*> with a part of the item empty, and one that applies it to the first item alone does so in the last item of the
*> group; one that applies it to the JUSTIFIED item too rejects the enter key after XY and gives that item keys of a
*> later line, D and E of the next one first. The standard input holds the keys of the operator; a line end is the
*> enter key.
*> The later texts have the same rule: §2014:13.18.26.2 GR1, §2023:13.18.26.3 GR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. FULLGRP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-C PIC X(3) VALUE SPACES.
01  WS-J PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  N PIC 9 VALUE 0.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  G1 FULL.
        10  F1 LINE 1 COLUMN 1 PIC X(3) USING WS-A.
        10  F2 LINE 2 COLUMN 1 PIC X(3) USING WS-J JUSTIFIED RIGHT.
        10  F4 LINE 4 COLUMN 1 PIC X(3) USING WS-C.
    05  F3 LINE 3 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F1 END-ACCEPT
    ACCEPT F2 END-ACCEPT
    ACCEPT F4 END-ACCEPT
    ACCEPT F3 END-ACCEPT
    IF WS-A (1:1) NOT = SPACE AND WS-A (3:1) NOT = SPACE
        MOVE "FULL" TO R1
    ELSE
        MOVE "PART" TO R1
    END-IF
    IF WS-C (1:1) NOT = SPACE AND WS-C (3:1) NOT = SPACE
        MOVE "FULL" TO R3
    ELSE
        MOVE "PART" TO R3
    END-IF
    INSPECT WS-J TALLYING N FOR ALL "D" ALL "E" ALL "F" ALL "Q"
    IF N = 0
        MOVE "NO" TO R2
    ELSE
        MOVE "YES" TO R2
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM OF THE FULL GROUP " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "JUSTIFIED ITEM, KEYS OF A LATER LINE " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LAST ITEM OF THE FULL GROUP " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACCEPT=" WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
