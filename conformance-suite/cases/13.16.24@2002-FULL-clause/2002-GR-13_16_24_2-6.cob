*>--- conformance-case
*> id: 2002-GR-13_16_24_2-6
*> rules: [2002-GR-13.16.24.2-6, 2002-GR-13.16.45.2-6, 2014-GR-13.18.26.2-6, GR-13.18.26.3-6, 2014-GR-13.18.47.2-6,
*>     GR-13.18.47.3-6]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_24_2-6.in
*> source-format: free
*>---
*> §2002:13.16.24.2 GR6: "The specification of the FULL and REQUIRED clauses together requires that the field be
*> entirely filled before the normal termination key has any effect." §2002:13.16.45.2 GR6: "The specification of the
*> FULL and REQUIRED clauses together requires that the field be filled entirely before the normal termination key
*> has any effect." The enter key is rejected in the empty item, and again after AB; CCC and the enter key follow. A
*> compiler that applies FULL alone ends the ACCEPT with an empty item; one that applies REQUIRED alone ends it at
*> AB. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:13.18.26.2 GR6, §2023:13.18.26.3 GR6, §2014:13.18.47.2 GR6,
*> §2023:13.18.47.3 GR6.
IDENTIFICATION DIVISION.
PROGRAM-ID. FULLREQ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  F1 LINE 1 COLUMN 1 PIC X(3) USING WS-A FULL REQUIRED.
    05  F2 LINE 2 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT F1 END-ACCEPT
    ACCEPT F2 END-ACCEPT
    IF WS-A (1:1) NOT = SPACE AND WS-A (3:1) NOT = SPACE
        MOVE "FULL" TO R1
    ELSE
        MOVE "PART" TO R1
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "FULL AND REQUIRED " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACCEPT=" WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
