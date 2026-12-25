*>--- conformance-case
*> id: scr-show-screen-conditions-not-checked
*> rules: [2002-GR-14.8.10.3-18, 2014-GR-14.9.10.3-19, GR-14.9.11.4-19, 2002-GR-14.8.1.3-25, 2014-GR-14.9.1.3-25,
*>    GR-14.9.1.4-25]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.10.3 GR18: "If one or more of the exception conditions EC-SCREEN-FIELD-OVERLAP, EC-SCREEN-ITEM-TRUNCATED,
*> EC-SCREEN-LINE-NUMBER, or EC-SCREEN-STARTING-COLUMN exists during the execution of the DISPLAY statement, the
*> execution of the DISPLAY statement continues as described for that exception condition and upon completion, the
*> execution of the DISPLAY statement is considered unsuccessful." The other side of the rule: the checking of the
*> EC-SCREEN conditions is off, so none of them exists, and the three DISPLAY statements that would raise one (two
*> items that overlap, an item on line 0, an item in column 0) are successful and execute NOT ON EXCEPTION. A compiler
*> that takes the DISPLAY as unsuccessful whether or not the condition is checked prints EXC.
*> §2002:14.8.1.3 GR25: "If the execution of the ACCEPT statement results in an unsuccessful completion, is terminated
*> by a function key stroke, or causes an EC-SCREEN exception condition to exist, then:" a) control goes to the ON
*> EXCEPTION phrase. The first of the three cases does not depend on checking: the only input item of S4 is on line 0
*> and does not take part (§2002:13.16.33.3 GR14), so the ACCEPT is unsuccessful with CRT status 8000 (§2002:9.2.3) and
*> executes ON EXCEPTION with checking off; the operator is not waited for and WS-A keeps KEP. A compiler that binds
*> the phrase to the exception condition alone executes NOT ON EXCEPTION.
*> The later texts have the same rules: §2014:14.9.10.3 GR19, §2023:14.9.11.4 GR19, §2014:14.9.1.3 GR25, §2023:14.9.1.4
*> GR25.
>>TURN EC-SCREEN CHECKING OFF
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWNOCHK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-Z PIC 9 VALUE 0.
01  WS-A PIC X(3) VALUE "KEP".
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "  ".
    05  LINE 1 COLUMN 2 VALUE " ".
01  S2.
    05  LINE WS-Z COLUMN 1 VALUE " ".
01  S3.
    05  LINE 1 COLUMN WS-Z VALUE " ".
01  S4.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S3
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    ACCEPT S4
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "OVERLAP NOT CHECKED " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 0 NOT CHECKED " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 0 NOT CHECKED " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT WITH NO INPUT ITEM " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CRT " WS-CRT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
