*>--- conformance-case
*> id: scr-occurs-group-with-minus-below-it
*> rules: [2002-GR-13.16.36.3-6, 2014-GR-13.18.38.3-6, GR-13.18.38.4-6]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.36.3 GR6 (§2014:13.18.38.3 GR6, §2023:13.18.38.4 GR6): "the positioning within the screen record of each
*> occurrence of that screen item is as follows:" b) and d) say that each occurrence of a group behaves as though it had
*> the same subordinate entries with the same relative COLUMN or LINE clauses. MINUS makes a clause relative as PLUS does.
*> S1 and S2: after column 10 a group of two occurrences with an item at COLUMN MINUS 2 takes columns 8 and 6.
*> S3 and S4: after line 8 a group of two occurrences with an item at LINE MINUS 2 takes lines 6 and 4.
*> One more item stands on the last of them, then on the free place between the two. §2002:14.8.10.3 GR12: "If two or
*> more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The
*> DISPLAY is then unsuccessful and executes its ON EXCEPTION phrase, so the result tells which positions the group takes.
*> Fails if the second occurrence falls on the first one (S2 and S4 have an overlap), is left out (S1 and S3 have none)
*> or goes the other way (S1 and S3 have none). The terminal has 8 lines or more.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. OCCMINUS.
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
    05  LINE 3.
        10  COLUMN 10 VALUE " ".
        10  OCCURS 2 TIMES.
            15  COLUMN MINUS 2 VALUE " ".
    05  LINE 3 COLUMN 6 VALUE " ".
01  S2.
    05  LINE 3.
        10  COLUMN 10 VALUE " ".
        10  OCCURS 2 TIMES.
            15  COLUMN MINUS 2 VALUE " ".
    05  LINE 3 COLUMN 7 VALUE " ".
01  S3.
    05  LINE 8 COLUMN 1 VALUE " ".
    05  OCCURS 2 TIMES.
        10  LINE MINUS 2 COLUMN 1 VALUE " ".
    05  LINE 4 COLUMN 1 VALUE " ".
01  S4.
    05  LINE 8 COLUMN 1 VALUE " ".
    05  OCCURS 2 TIMES.
        10  LINE MINUS 2 COLUMN 1 VALUE " ".
    05  LINE 5 COLUMN 1 VALUE " ".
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
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMNS 8,6 AND 6 " R1 DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMNS 8,6 AND 7 " R2 DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINES 6,4 AND 4 " R3 DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINES 6,4 AND 5 " R4 DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
