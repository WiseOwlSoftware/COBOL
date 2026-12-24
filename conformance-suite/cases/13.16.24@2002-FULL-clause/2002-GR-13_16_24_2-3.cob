*>--- conformance-case
*> id: 2002-GR-13_16_24_2-3
*> rules: [2002-GR-13.16.24.2-3, 2014-GR-13.18.26.2-3, GR-13.18.26.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_24_2-3.in
*> source-format: free
*>---
*> §2002:13.16.24.2 GR3: "The effect of the FULL clause is to reject the normal termination key unless that clause is
*> satisfied." An alphanumeric item satisfies the clause when "either the entire item shall contain spaces, or both
*> the first and last character positions shall contain non-space characters" (§2002:13.16.24.2 GR3a). The enter key
*> ends the ACCEPT of an empty item. In the second ACCEPT it is rejected after AB, and CCC and the enter key follow.
*> A compiler that ignores the clause ends the second ACCEPT at AB; one that asks for data in an empty item puts AB
*> into the first one. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.18.26.2 GR3, §2023:13.18.26.3 GR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. FULLREJ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE SPACES.
01  WS-C PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  F1 LINE 1 COLUMN 1 PIC X(3) USING WS-A FULL.
    05  F2 LINE 2 COLUMN 1 PIC X(3) USING WS-B FULL.
    05  F3 LINE 3 COLUMN 1 PIC X(3) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F1 END-ACCEPT
    ACCEPT F2 END-ACCEPT
    ACCEPT F3 END-ACCEPT
    IF WS-B (1:1) NOT = SPACE AND WS-B (3:1) NOT = SPACE
        MOVE "FULL" TO R1
    ELSE
        MOVE "PART" TO R1
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "LEFT EMPTY=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ENTER REJECTED, THEN " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACCEPT=" WS-C DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
