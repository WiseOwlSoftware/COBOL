*>--- conformance-case
*> id: 2002-GR-13_16_24_2-7
*> rules: [2002-GR-13.16.24.2-7, 2002-GR-13.16.3.2-2, 2014-GR-13.18.26.2-7, GR-13.18.26.3-7, 2014-GR-13.18.3.2-2,
*>    GR-13.18.3.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: 2002-GR-13_16_24_2-7.in
*> source-format: free
*>---
*> §2002:13.16.24.2 GR7: "The FULL clause is ignored for a field that is not an input field." §2002:13.16.3.2 GR2: "The
*> AUTO clause is ignored for a field that is not an input field." The FROM item has both clauses and stands on line 1;
*> the only input item is on line 0, where it takes no part (§2002:13.16.33.3 GR14). §2002:9.2.3 L2.3: "CRT status =
*> 8000. The ACCEPT screen statement was unsuccessful because no input screen item was located at a valid screen
*> position." A compiler that makes the FROM item an input item by either clause waits for the operator or gives
*> another status.
*> In the second ACCEPT the FROM item holds P and two spaces, which does not satisfy FULL ("both the first and last
*> character positions shall contain non-space characters", §2002:13.16.24.2 GR3a), and stands beside a valid input
*> item. The operator keys ABC in that one and the enter key, which ends the ACCEPT normally. A compiler that lets FULL
*> hold the ACCEPT for the output item rejects the enter key and never ends it with the status 0000. The standard input
*> holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.18.26.2 GR7, §2023:13.18.26.3 GR7, §2014:13.18.3.2 GR2, §2023:13.18.3.3
*> GR2.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NOTINPUT.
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
01  WS-PART PIC X(3) VALUE "P".
01  WS-IN-2 PIC X(3) VALUE "???".
01  WS-CRT-1 PIC X(4) VALUE "????".
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-OUT AUTO FULL.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-IN.
01  S2.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-PART AUTO FULL.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-IN-2.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE WS-CRT TO WS-CRT-1
    MOVE "????" TO WS-CRT
    ACCEPT S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CRT " WS-CRT-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-IN DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BESIDE A VALID INPUT ITEM " R2 WS-CRT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INPUT ITEM=" WS-IN-2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
