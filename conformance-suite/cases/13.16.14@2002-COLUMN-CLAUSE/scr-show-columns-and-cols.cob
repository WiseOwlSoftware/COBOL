*>--- conformance-case
*> id: scr-show-columns-and-cols
*> rules: [2002-SR-13.16.14.2-1, 2014-SR-13.18.14.2-1, SR-13.18.14.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.14.2 SR1: "COLUMN, COL, COLUMNS, and COLS are synonyms." The rule stands under ALL FORMATS, so it holds
*> in a screen description entry, though that general format prints COLUMN and COL alone. The test
*> 2002-GR-13_16_14_3-18 shows COL.
*> Each record has an item at line 1, column 1, a second one with COLUMNS or COLS, and a third, with COLUMN, on the
*> position of the second or beside it. §2002:14.8.10.3 GR12: "If two or more of these elementary screen items overlap,
*> the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist." The DISPLAY then executes its ON EXCEPTION phrase
*> (GR18), so the result tells which position the item takes. COLUMNS 5 and COLS 5 are column 5, and COLS PLUS 3 is
*> three columns after column 1.
*> A compiler that knows the words in the report section only refuses the program or gives the item another position.
*> The later texts have the same rule: §2014:13.18.14.2 SR1, §2023:13.18.14.3 SR1.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. COLSYN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
    05  R5 PIC X(4) VALUE "NONE".
    05  R6 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 1 COLUMNS 5 VALUE " ".
    05  LINE 1 COLUMN 5 VALUE " ".
01  S2.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 1 COLUMNS 5 VALUE " ".
    05  LINE 1 COLUMN 6 VALUE " ".
01  S3.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 1 COLS 5 VALUE " ".
    05  LINE 1 COLUMN 5 VALUE " ".
01  S4.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  LINE 1 COLS 5 VALUE " ".
    05  LINE 1 COLUMN 6 VALUE " ".
01  S5.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  COLS PLUS 3 VALUE " ".
    05  LINE 1 COLUMN 4 VALUE " ".
01  S6.
    05  LINE 1 COLUMN 1 VALUE " ".
    05  COLS PLUS 3 VALUE " ".
    05  LINE 1 COLUMN 3 VALUE " ".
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
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMNS 5 AND COLUMN 5 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMNS 5 AND COLUMN 6 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLS 5 AND COLUMN 5 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLS 5 AND COLUMN 6 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLS PLUS 3 AND COLUMN 4 " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLS PLUS 3 AND COLUMN 3 " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
