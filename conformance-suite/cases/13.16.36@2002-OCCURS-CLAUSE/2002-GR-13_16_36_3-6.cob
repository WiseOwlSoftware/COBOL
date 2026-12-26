*>--- conformance-case
*> id: 2002-GR-13_16_36_3-6
*> rules: [2002-GR-13.16.36.3-6, 2014-GR-13.18.38.3-6, GR-13.18.38.4-6, 2002-GR-13.16.33.3-12,
*>    2014-GR-13.18.35.3-12, GR-13.18.35.4-12, 2002-GR-13.16.14.3-15, 2014-GR-13.18.14.3-15, GR-13.18.14.4-15]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.36.3 GR6: "If the description of a screen item includes the OCCURS clause, the positioning within the
*> screen record of each occurrence of that screen item is as follows:" The four pairs of screens show the cases a) to
*> d), each with a second item on the position of the last occurrence and then one beside it. a) COLUMN PLUS 2 after
*> column 1 gives columns 3, 5 and 7. b) A group with COLUMN PLUS 1 (two characters) and PLUS 2 after column 1 gives
*> 2-3, 5, 6-7 and 9. c) LINE PLUS 2 after line 2 gives lines 4, 6 and 8. d) A group with LINE PLUS 1 and PLUS 2 after
*> line 1 gives lines 2, 4, 5 and 7. A second item is put beside the first or on it. §2002:14.8.10.3 GR12: "If two or
*> more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The
*> DISPLAY is then unsuccessful (GR18) and executes its ON EXCEPTION phrase, so the result tells which positions the
*> item takes. A compiler that puts the occurrences on top of each other, or applies a clause to the first one only,
*> prints another line. The terminal has 8 lines or more.
*> The later texts have the same rule: §2014:13.18.38.3 GR6, §2023:13.18.38.4 GR6.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. OCCPOS.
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
    05  R8 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 1 VALUE " ".
    05  OCCURS 3 TIMES COLUMN PLUS 2 VALUE " ".
    05  LINE 2 COLUMN 7 VALUE " ".
01  S2.
    05  LINE 2 COLUMN 1 VALUE " ".
    05  OCCURS 3 TIMES COLUMN PLUS 2 VALUE " ".
    05  LINE 2 COLUMN 6 VALUE " ".
01  S3.
    05  LINE 2 COLUMN 1 VALUE " ".
    05  OCCURS 3 TIMES LINE PLUS 2 COLUMN 1 VALUE " ".
    05  LINE 8 COLUMN 1 VALUE " ".
01  S4.
    05  LINE 2 COLUMN 1 VALUE " ".
    05  OCCURS 3 TIMES LINE PLUS 2 COLUMN 1 VALUE " ".
    05  LINE 7 COLUMN 1 VALUE " ".
01  S5.
    05  LINE 3.
        10  COLUMN 1 VALUE " ".
        10  OCCURS 2 TIMES.
            15  COLUMN PLUS 1 VALUE "  ".
            15  COLUMN PLUS 2 VALUE " ".
    05  LINE 3 COLUMN 9 VALUE " ".
01  S6.
    05  LINE 3.
        10  COLUMN 1 VALUE " ".
        10  OCCURS 2 TIMES.
            15  COLUMN PLUS 1 VALUE "  ".
            15  COLUMN PLUS 2 VALUE " ".
    05  LINE 3 COLUMN 8 VALUE " ".
01  S7.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  OCCURS 2 TIMES.
        10  LINE PLUS 1 COLUMN 1 VALUE " ".
        10  LINE PLUS 2 COLUMN 1 VALUE " ".
    05  LINE 7 COLUMN 1 VALUE " ".
01  S8.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  OCCURS 2 TIMES.
        10  LINE PLUS 1 COLUMN 1 VALUE " ".
        10  LINE PLUS 2 COLUMN 1 VALUE " ".
    05  LINE 6 COLUMN 1 VALUE " ".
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
    DISPLAY S8
        ON EXCEPTION MOVE "EXC" TO R8
        NOT ON EXCEPTION MOVE "OK" TO R8
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "A 3,5,7 AND 7 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "A 3,5,7 AND 6 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "C 4,6,8 AND 8 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "C 4,6,8 AND 7 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "B 2-3,5,6-7,9 AND 9 " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "B 2-3,5,6-7,9 AND 8 " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "D 2,4,5,7 AND 7 " R7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "D 2,4,5,7 AND 6 " R8 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
