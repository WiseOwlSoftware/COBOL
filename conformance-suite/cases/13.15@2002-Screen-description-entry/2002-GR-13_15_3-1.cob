*>--- conformance-case
*> id: 2002-GR-13_15_3-1
*> rules: [2002-GR-13.15.3-1, 2014-GR-13.17.3-1, GR-13.17.4-1, 2002-GR-13.16.61-p1, 2014-GR-13.18.63-p1,
*>    FMT-13.17.2]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.15.3 GR1: "If the same clause, other than an OCCURS clause, is specified at more than one level in the
*> hierarchy of a screen item, the clause that appears at the lowest level of the hierarchy is the one that takes
*> effect." A signed item of 3 digits takes 4 columns with the SIGN SEPARATE clause of its group and 3 columns with a
*> SIGN clause of its own without SEPARATE. A second item is put beside the first or on it. §2002:14.8.10.3 GR12: "If
*> two or more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to
*> exist." The DISPLAY is then unsuccessful (GR18) and executes its ON EXCEPTION phrase, so the result tells which
*> positions the item takes. A compiler where the clause of the group wins prints LOWEST SIGN, 3 COLUMNS EXC; one that
*> loses the clause of the group prints GROUP SIGN, 4 COLUMNS OK.
*> The LINE and the COLUMN clause: an item with LINE 2 COLUMN 3 in a group with LINE 3 COLUMN 5 is at 2, 3 and not at
*> 3, 5. A compiler where the clauses of the group win prints the two lines the other way round.
*> The OCCURS clause is the exception: at two levels, 2 and 3 times, both take effect, and the item with LINE PLUS 1
*> after line 1 occurs six times, on the lines 2 to 7 (§2002:13.16.36.3 GR6), so an item on line 7 overlaps the last
*> occurrence and one on line 8 overlaps none. A compiler that takes the lowest OCCURS clause alone has three
*> occurrences and prints LINE 7 OK. The terminal has 8 lines or more.
*> The later texts have the same rule: §2014:13.17.3 GR1, §2023:13.17.4 GR1.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. HIERSIGN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-N PIC S9(3) VALUE 0.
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
    05  SIGN TRAILING SEPARATE.
        10  LINE 1 COLUMN 1 PIC S9(3) FROM WS-N.
    05  LINE 1 COLUMN 4 VALUE " ".
01  S2.
    05  SIGN TRAILING SEPARATE.
        10  LINE 1 COLUMN 1 PIC S9(3) FROM WS-N
            SIGN TRAILING.
    05  LINE 1 COLUMN 4 VALUE " ".
01  S3.
    05  SIGN TRAILING SEPARATE.
        10  LINE 1 COLUMN 1 PIC S9(3) FROM WS-N
            SIGN TRAILING.
    05  LINE 1 COLUMN 3 VALUE " ".
01  S4.
    05  LINE 3 COLUMN 5.
        10  LINE 2 COLUMN 3 VALUE " ".
    05  LINE 2 COLUMN 3 VALUE " ".
01  S5.
    05  LINE 3 COLUMN 5.
        10  LINE 2 COLUMN 3 VALUE " ".
    05  LINE 3 COLUMN 5 VALUE " ".
01  S6.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  OCCURS 2 TIMES.
        10  OCCURS 3 TIMES LINE PLUS 1 COLUMN 1 VALUE " ".
    05  LINE 7 COLUMN 1 VALUE " ".
01  S7.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  OCCURS 2 TIMES.
        10  OCCURS 3 TIMES LINE PLUS 1 COLUMN 1 VALUE " ".
    05  LINE 8 COLUMN 1 VALUE " ".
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
    STRING "GROUP SIGN, 4 COLUMNS " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LOWEST SIGN, 3 COLUMNS " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LOWEST SIGN AND 3 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LOWEST LINE AND COLUMN, 2, 3 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LOWEST LINE AND COLUMN, 3, 5 " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "OCCURS 2 AND 3, LINE 7 " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "OCCURS 2 AND 3, LINE 8 " R7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
