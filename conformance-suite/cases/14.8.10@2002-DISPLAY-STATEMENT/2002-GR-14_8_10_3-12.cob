*>--- conformance-case
*> id: 2002-GR-14_8_10_3-12
*> rules: [2002-GR-14.8.10.3-12, 2002-GR-14.8.10.3-18, 2014-GR-14.9.10.3-13, GR-14.9.11.4-13,
*>    2014-GR-14.9.10.3-19, GR-14.9.11.4-19]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.10.3 GR12: "If two or more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception
*> condition is set to exist." §2002:14.8.10.3 GR18: "If one or more of the exception conditions
*> EC-SCREEN-FIELD-OVERLAP, EC-SCREEN-ITEM-TRUNCATED, EC-SCREEN-LINE-NUMBER, or EC-SCREEN-STARTING-COLUMN exists during
*> the execution of the DISPLAY statement, the execution of the DISPLAY statement continues as described for that
*> exception condition and upon completion, the execution of the DISPLAY statement is considered unsuccessful." Four
*> screens: one with no condition, two items that overlap, line 0 and column 0. The last three execute the ON EXCEPTION
*> phrase. A compiler that takes one of them as successful fails. EC-SCREEN-ITEM-TRUNCATED depends on the width of the
*> terminal and is left out.
*> The later texts have the same rule: §2014:14.9.10.3 GR13, §2023:14.9.11.4 GR13, §2014:14.9.10.3 GR19, §2023:14.9.11.4
*> GR19.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. DSPUNSUC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-Z PIC 9 VALUE 0.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S0.
    05  LINE 1 COLUMN 1 VALUE "  ".
    05  LINE 1 COLUMN 3 VALUE " ".
01  S1.
    05  LINE 1 COLUMN 1 VALUE "  ".
    05  LINE 1 COLUMN 2 VALUE " ".
01  S2.
    05  LINE WS-Z COLUMN 1 VALUE " ".
01  S3.
    05  LINE 1 COLUMN WS-Z VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S0
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    DISPLAY S3
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "NO CONDITION " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "OVERLAP " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE NUMBER " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STARTING COLUMN " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
