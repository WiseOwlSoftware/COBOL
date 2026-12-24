*>--- conformance-case
*> id: 2002-GR-13_16_33_3-12
*> rules: [2002-GR-13.16.33.3-12, 2014-GR-13.18.35.3-12, GR-13.18.35.4-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.33.3 GR12: "If the PLUS or MINUS phrase is specified in the LINE clause, the line number is relative to
*> the end of the preceding screen item in the same screen record." The preceding item is on line 4, so PLUS 1 gives
*> line 5, PLUS 2 line 6 and MINUS 2 line 2; the 2 of PLUS is an identifier. A second item is put beside the first or on
*> it. §2002:14.8.10.3 GR12: "If two or more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP
*> exception condition is set to exist." The DISPLAY is then unsuccessful (GR18) and executes its ON EXCEPTION phrase,
*> so the result tells which positions the item takes. A compiler that reverses the sign, is off by one, takes the
*> number as a line of the record or does not read the identifier prints another line.
*> The later texts have the same rule: §2014:13.18.35.3 GR12, §2023:13.18.35.4 GR12.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. LINREL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  W-TWO PIC 9 VALUE 2.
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
    05  LINE 4 COLUMN 3 VALUE " ".
    05  LINE PLUS 1 COLUMN 3 VALUE " ".
    05  LINE 5 COLUMN 3 VALUE " ".
01  S2.
    05  LINE 4 COLUMN 3 VALUE " ".
    05  LINE PLUS 1 COLUMN 3 VALUE " ".
    05  LINE 6 COLUMN 3 VALUE " ".
01  S3.
    05  LINE 4 COLUMN 3 VALUE " ".
    05  LINE PLUS W-TWO COLUMN 3 VALUE " ".
    05  LINE 6 COLUMN 3 VALUE " ".
01  S4.
    05  LINE 4 COLUMN 3 VALUE " ".
    05  LINE PLUS W-TWO COLUMN 3 VALUE " ".
    05  LINE 5 COLUMN 3 VALUE " ".
01  S5.
    05  LINE 4 COLUMN 3 VALUE " ".
    05  LINE MINUS 2 COLUMN 3 VALUE " ".
    05  LINE 2 COLUMN 3 VALUE " ".
01  S6.
    05  LINE 4 COLUMN 3 VALUE " ".
    05  LINE MINUS 2 COLUMN 3 VALUE " ".
    05  LINE 3 COLUMN 3 VALUE " ".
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
    STRING "PLUS 1 AND 5 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "PLUS 1 AND 6 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "PLUS 2 AND 6 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "PLUS 2 AND 5 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "MINUS 2 AND 2 " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "MINUS 2 AND 3 " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
