*>--- conformance-case
*> id: 2002-GR-13_16_33_3-13
*> rules: [2002-GR-13.16.33.3-13, 2014-GR-13.18.35.3-13, GR-13.18.35.4-13]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.33.3 GR13: "If the LINE clause is omitted, the following apply: a) if no previous screen item has been
*> defined, LINE 1 of the screen record is assumed. b) if a previous screen item has been defined, the line of that
*> previous item is assumed." An item without LINE is the first of its record, where it is on line 1, or follows an item
*> on line 3, where it is on line 3. A second item is put beside the first or on it. §2002:14.8.10.3 GR12: "If two or
*> more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The
*> DISPLAY is then unsuccessful (GR18) and executes its ON EXCEPTION phrase, so the result tells which positions the
*> item takes. A compiler that puts the next item on the following line, or on line 1, prints another result.
*> In S6 and S7 the item is the third: the previous item is the second one, on line 3, and not the first, on line 1. A
*> compiler that takes the line of the first item prints another result.
*> The later texts have the same rule: §2014:13.18.35.3 GR13, §2023:13.18.35.4 GR13.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. LINNONE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
    05  R5 PIC X(4) VALUE "NONE".
    05  R6 PIC X(4) VALUE "NONE".
    05  R7 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  COLUMN 3 VALUE " ".
    05  LINE 1 COLUMN 3 VALUE " ".
01  S2.
    05  COLUMN 3 VALUE " ".
    05  LINE 2 COLUMN 3 VALUE " ".
01  S3.
    05  LINE 3 COLUMN 1 VALUE " ".
    05  COLUMN 5 VALUE " ".
    05  LINE 3 COLUMN 5 VALUE " ".
01  S4.
    05  LINE 3 COLUMN 1 VALUE " ".
    05  COLUMN 5 VALUE " ".
    05  LINE 1 COLUMN 5 VALUE " ".
01  S5.
    05  LINE 3 COLUMN 1 VALUE " ".
    05  COLUMN 5 VALUE " ".
    05  LINE 4 COLUMN 5 VALUE " ".
01  S6.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 3 COLUMN 1 VALUE " ".
    05  COLUMN 5 VALUE " ".
    05  LINE 3 COLUMN 5 VALUE " ".
01  S7.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 3 COLUMN 1 VALUE " ".
    05  COLUMN 5 VALUE " ".
    05  LINE 1 COLUMN 5 VALUE " ".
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
    DISPLAY S4
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    DISPLAY S5
        ON EXCEPTION MOVE "EXC" TO R5
        NOT ON EXCEPTION MOVE "OK" TO R5
    END-DISPLAY
    DISPLAY S6
        ON EXCEPTION MOVE "EXC" TO R6
        NOT ON EXCEPTION MOVE "OK" TO R6
    END-DISPLAY
    DISPLAY S7
        ON EXCEPTION MOVE "EXC" TO R7
        NOT ON EXCEPTION MOVE "OK" TO R7
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST AND 1 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST AND 2 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT AND 3 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT AND 1 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT AND 4 " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THIRD AND 3 " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THIRD AND 1 " R7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
