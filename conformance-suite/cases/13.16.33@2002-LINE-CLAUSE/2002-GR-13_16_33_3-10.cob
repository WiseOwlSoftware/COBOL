*>--- conformance-case
*> id: 2002-GR-13_16_33_3-10
*> rules: [2002-GR-13.16.33.3-10, 2014-GR-13.18.35.3-10, GR-13.18.35.4-10]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.33.3 GR10: "Positioning of the screen record and within the screen record appears the same on the
*> terminal display regardless of whether the whole screen record or just a portion of it is referenced in an ACCEPT
*> screen or a DISPLAY screen statement." A group whose item has LINE MINUS 2 after an item on line 2 is on line 0,
*> which is not on the screen, also when the DISPLAY names the group alone; with LINE MINUS 1 it is on line 1. The
*> DISPLAY of an item on line 0 is unsuccessful (§2002:13.16.33.3 GR14, 14.8.10.3 GR18). A compiler that places the
*> group as if it were a record of its own prints PORTION, LINE 0 OK.
*> The later texts have the same rule: §2014:13.18.35.3 GR10, §2023:13.18.35.4 GR10.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PORTION.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 1 VALUE " ".
    05  G1.
        10  LINE MINUS 2 COLUMN 1 VALUE " ".
01  S2.
    05  LINE 2 COLUMN 1 VALUE " ".
    05  G2.
        10  LINE MINUS 1 COLUMN 1 VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY G1
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    DISPLAY G2
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "WHOLE, LINE 0 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "PORTION, LINE 0 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "WHOLE, LINE 1 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "PORTION, LINE 1 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
