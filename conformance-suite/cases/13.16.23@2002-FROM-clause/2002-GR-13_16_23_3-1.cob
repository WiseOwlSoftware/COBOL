*>--- conformance-case
*> id: 2002-GR-13_16_23_3-1
*> rules: [2002-GR-13.16.23.3-1, 2014-GR-13.18.25.3-1, GR-13.18.25.4-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.23.3 GR1: "The subject of the entry is an output screen item." Output: the DISPLAY references the FROM
*> item, so the item that overlaps it makes the DISPLAY unsuccessful (§2002:14.8.10.3 GR12 and GR18). Output only: the
*> ACCEPT has the FROM item on line 1 and one TO item on line 0, where it takes no part (§2002:13.16.33.3 GR14).
*> §2002:9.2.3 L2.3: "CRT status = 8000. The ACCEPT screen statement was unsuccessful because no input screen item was
*> located at a valid screen position." A compiler that takes the FROM item as an input item waits for the operator or
*> gives another status. The test 2002-GR-13_16_23_3-1-2 holds the refusal of an ACCEPT that has FROM items alone.
*> The later texts have the same rule: §2014:13.18.25.3 GR1, §2023:13.18.25.4 GR1.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. FROMOUT.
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
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-OUT.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-IN.
01  S2.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-OUT.
    05  LINE 1 COLUMN 3 VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT, FROM ON LINE 1 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY, OVERLAPPED " R2 DELIMITED BY SIZE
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
