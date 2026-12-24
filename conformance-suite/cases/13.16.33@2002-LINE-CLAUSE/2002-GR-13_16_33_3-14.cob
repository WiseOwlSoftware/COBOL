*>--- conformance-case
*> id: 2002-GR-13_16_33_3-14
*> rules: [2002-GR-13.16.33.3-14, 2014-GR-13.18.35.3-14, GR-13.18.35.4-14]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.33.3 GR14: "If the explicit or implicit line number of a screen item is zero or exceeds the number of
*> lines available for a terminal, the EC-SCREEN-LINE-NUMBER exception condition is set to exist and that screen item
*> does not take part in the execution of the ACCEPT screen or DISPLAY screen statement." The line number is an
*> identifier with the value 0. The checking of the exception is on, so the DISPLAY is unsuccessful and FUNCTION
*> EXCEPTION-STATUS returns the name of the condition. The ACCEPT is left without an input item. §2002:9.2.3 L2.3: "CRT
*> status = 8000. The ACCEPT screen statement was unsuccessful because no input screen item was located at a valid
*> screen position." Its field keeps its value. A compiler that takes line 0 as line 1 waits for the operator, or
*> displays the item with no exception condition.
*> The later texts have the same rule: §2014:13.18.35.3 GR14, §2023:13.18.35.4 GR14.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. LINZERO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-IN PIC X(3) VALUE "KEP".
01  WS-L PIC 9 VALUE 0.
01  EC-NAME PIC X(31) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-L COLUMN 1 VALUE " ".
01  S2.
    05  LINE WS-L COLUMN 1 PIC X(3) TO WS-IN.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-NAME
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    ACCEPT S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY LINE 0 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT LINE 0 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-NAME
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
