*>--- conformance-case
*> id: 2002-GR-13_16_54_3-1
*> rules: [2002-GR-13.16.54.3-1, 2014-GR-13.18.56.3-1, GR-13.18.56.4-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.54.3 GR1: "The subject of the entry is an input screen item." The TO item is the only input item of the
*> screen; without one the ACCEPT is refused (§2002:14.8.1.2 SR4). It is on line 0, where it takes no part
*> (§2002:13.16.33.3 GR14). §2002:9.2.3 L2.3: "CRT status = 8000. The ACCEPT screen statement was unsuccessful because
*> no input screen item was located at a valid screen position." A compiler that does not take the TO item as input
*> refuses the program or gives another status.
*> The later texts have the same rule: §2014:13.18.56.3 GR1, §2023:13.18.56.4 GR1.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. TOINPUT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-IN PIC X(3) VALUE "KEP".
01  WS-OUT PIC X(3) VALUE SPACES.
01  WS-Z PIC 9 VALUE 0.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-OUT.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-IN.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CRT " WS-CRT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-IN DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
