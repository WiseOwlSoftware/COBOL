*>--- conformance-case
*> id: scr-show-minus-an-identifier
*> rules: [2002-GR-13.16.14.3-15, 2014-GR-13.18.14.3-15, GR-13.18.14.4-15, 2002-GR-13.16.33.3-12,
*>    2014-GR-13.18.35.3-12, GR-13.18.35.4-12]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:13.16.14.3 GR15: "MINUS denotes a column position that is decreased by the value of identifier-1 or
*> integer-3." §2002:13.16.33.3 GR12: "MINUS denotes a line position that is decreased by the value of identifier-1 or
*> integer-3." The tests 2002-GR-13_16_14_3-15 and 2002-GR-13_16_33_3-12 show MINUS with an integer; this one shows it
*> with an identifier.
*> Each record has three items: one to count from, one with MINUS WS-BACK, and one that stands where the second is or
*> beside it. Two items that overlap make the DISPLAY unsuccessful (§2002:14.8.10.3 GR12 and GR18), so the ON EXCEPTION
*> phrase tells the position of the second.
*> COLUMN: the first item ends in column 5. With 2 in WS-BACK the second is in column 3: it overlaps an item in column
*> 3 and not one in column 2. With 3 it is in column 2: the other way round.
*> LINE: the first item is on line 4. With 2 the second is on line 2: it overlaps an item on line 2 and not one on line
*> 1. With 3 it is on line 1: the other way round.
*> A compiler that adds the value, ignores it, counts from the start of the first item or keeps the first value prints
*> another line.
*> The later texts have the same rules: §2014:13.18.14.3 GR15, §2023:13.18.14.4 GR15, §2014:13.18.35.3 GR12,
*> §2023:13.18.35.4 GR12.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPMINID.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-BACK PIC 9 VALUE 2.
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
    05  LINE 1 COLUMN 4 VALUE "  ".
    05  COLUMN MINUS WS-BACK VALUE " ".
    05  LINE 1 COLUMN 3 VALUE " ".
01  S2.
    05  LINE 1 COLUMN 4 VALUE "  ".
    05  COLUMN MINUS WS-BACK VALUE " ".
    05  LINE 1 COLUMN 2 VALUE " ".
01  S3.
    05  LINE 4 COLUMN 3 VALUE " ".
    05  LINE MINUS WS-BACK COLUMN 3 VALUE " ".
    05  LINE 2 COLUMN 3 VALUE " ".
01  S4.
    05  LINE 4 COLUMN 3 VALUE " ".
    05  LINE MINUS WS-BACK COLUMN 3 VALUE " ".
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
    MOVE 3 TO WS-BACK
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R5
        NOT ON EXCEPTION MOVE "OK" TO R5
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R6
        NOT ON EXCEPTION MOVE "OK" TO R6
    END-DISPLAY
    DISPLAY S3
        ON EXCEPTION MOVE "EXC" TO R7
        NOT ON EXCEPTION MOVE "OK" TO R7
    END-DISPLAY
    DISPLAY S4
        ON EXCEPTION MOVE "EXC" TO R8
        NOT ON EXCEPTION MOVE "OK" TO R8
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN MINUS 2 AND COLUMN 3 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN MINUS 2 AND COLUMN 2 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE MINUS 2 AND LINE 2 " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE MINUS 2 AND LINE 1 " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN MINUS 3 AND COLUMN 3 " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN MINUS 3 AND COLUMN 2 " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE MINUS 3 AND LINE 2 " R7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE MINUS 3 AND LINE 1 " R8 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
