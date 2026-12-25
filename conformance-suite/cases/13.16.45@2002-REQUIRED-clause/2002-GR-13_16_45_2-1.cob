*>--- conformance-case
*> id: 2002-GR-13_16_45_2-1
*> rules: [2002-GR-13.16.45.2-1, 2002-GR-13.16.45.2-2, 2014-GR-13.18.47.2-1, GR-13.18.47.3-1, 2014-GR-13.18.47.2-2,
*>     GR-13.18.47.3-2, 2014-FMT-13.2.1, DOC-A.4.2-18, 2014-DOC-A.4.1-18]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.45.2 GR1: "The REQUIRED clause has an effect only during the execution of an ACCEPT statement referencing
*> the screen item." §2002:13.16.45.2 GR2: "The REQUIRED clause has no effect until the cursor enters a screen item
*> subject to the REQUIRED clause." An empty REQUIRED item is displayed successfully. A REQUIRED item on line 0 takes no
*> part in the ACCEPT (§2002:13.16.33.3 GR14), so the cursor never enters it. §2002:9.2.3 L2.3: "CRT status = 8000. The
*> ACCEPT screen statement was unsuccessful because no input screen item was located at a valid screen position." A
*> compiler that lets REQUIRED act in the DISPLAY takes the ON EXCEPTION phrase or waits; one that holds the ACCEPT
*> until the item has data waits.
*> The later texts have the same rule: §2014:13.18.47.2 GR1, §2023:13.18.47.3 GR1, §2014:13.18.47.2 GR2,
*> §2023:13.18.47.3 GR2.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. REQACC.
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
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-OUT REQUIRED.
01  S2.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-IN REQUIRED.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    ACCEPT S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY OF AN EMPTY FIELD " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT, NO CURSOR IN IT " R2 DELIMITED BY SIZE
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
