*>--- conformance-case
*> id: 2002-GR-13_16_14_3-17
*> rules: [2002-GR-13.16.14.3-17, 2014-GR-13.18.14.3-17, GR-13.18.14.4-17]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.14.3 GR17: "If both the LINE clause and the COLUMN clause are omitted, the following apply: a) if no
*> previous screen item has been defined, LINE 1 COLUMN 1 of the screen is assumed. b) if a previous screen item has
*> been defined, the line of that previous item and COLUMN PLUS 1 is assumed." An item with neither clause is the first
*> of its record, where it takes columns 1 and 2 of line 1, or follows an item in columns 4 and 5 of line 2, where it
*> takes column 6 of line 2. A second item is put beside the first or on it. §2002:14.8.10.3 GR12: "If two or more of
*> these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The DISPLAY
*> is then unsuccessful (GR18) and executes its ON EXCEPTION phrase, so the result tells which positions the item takes.
*> A compiler that starts the first item elsewhere, or puts the next one on another line, prints another result.
*> In S6 and S7 the item is the third: the previous item is the second one, in columns 4 and 5 of line 2, and not the
*> first, in line 1 column 1. It takes column 6 of line 2, and a compiler that goes on from the first item puts it in
*> line 1 column 2.
*> The later texts have the same rule: §2014:13.18.14.3 GR17, §2023:13.18.14.4 GR17.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. NOLINCOL.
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
    05  VALUE "  ".
    05  LINE 1 COLUMN 2 VALUE " ".
01  S2.
    05  VALUE "  ".
    05  LINE 1 COLUMN 3 VALUE " ".
01  S3.
    05  LINE 2 COLUMN 4 VALUE "  ".
    05  VALUE " ".
    05  LINE 2 COLUMN 6 VALUE " ".
01  S4.
    05  LINE 2 COLUMN 4 VALUE "  ".
    05  VALUE " ".
    05  LINE 2 COLUMN 7 VALUE " ".
01  S5.
    05  LINE 2 COLUMN 4 VALUE "  ".
    05  VALUE " ".
    05  LINE 1 COLUMN 6 VALUE " ".
01  S6.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 2 COLUMN 4 VALUE "  ".
    05  VALUE " ".
    05  LINE 2 COLUMN 6 VALUE " ".
01  S7.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 2 COLUMN 4 VALUE "  ".
    05  VALUE " ".
    05  LINE 1 COLUMN 2 VALUE " ".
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
    STRING "FIRST AND 1,2 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST AND 1,3 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT AND 2,6 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT AND 2,7 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT AND 1,6 " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THIRD AND 2,6 " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "THIRD AND 1,2 " R7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
