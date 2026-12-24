*>--- conformance-case
*> id: 2002-GR-13_16_24_2-7
*> rules: [2002-GR-13.16.24.2-7, 2002-GR-13.16.3.2-2, 2014-GR-13.18.26.2-7, GR-13.18.26.3-7, 2014-GR-13.18.3.2-2,
*>    GR-13.18.3.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.24.2 GR7: "The FULL clause is ignored for a field that is not an input field." §2002:13.16.3.2 GR2: "The
*> AUTO clause is ignored for a field that is not an input field." The FROM item has both clauses and stands on line 1;
*> the only input item is on line 0, where it takes no part (§2002:13.16.33.3 GR14). §2002:9.2.3 L2.3: "CRT status =
*> 8000. The ACCEPT screen statement was unsuccessful because no input screen item was located at a valid screen
*> position." A compiler that lets FULL hold the ACCEPT for the output item, or lets AUTO end it, or that makes the item
*> an input item by either clause, waits for the operator or gives another status.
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
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-OUT AUTO FULL.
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
