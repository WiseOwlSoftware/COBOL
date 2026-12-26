*>--- conformance-case
*> id: scr-show-display-overlap-of-each-clause
*> rules: [2002-GR-14.8.10.3-12, 2014-GR-14.9.10.3-13, GR-14.9.11.4-13, 2002-GR-14.8.10.3-18, 2014-GR-14.9.10.3-19,
*>    GR-14.9.11.4-19]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:14.8.10.3 GR12: "The DISPLAY statement causes the transfer of data in accordance with the MOVE statement rules
*> to each elementary screen item that is subordinate to screen-name-1 and is specified with the FROM, USING, or VALUE
*> clause, from the data item or literal referenced in the FROM, USING, or VALUE clause. For the purpose of these
*> specifications, all such screen items are considered to be referenced by the DISPLAY screen statement. If two or
*> more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist."
*> Each record has an item in columns 1 to 3 and one from column 3. An item with FROM, or with USING, under an item
*> with VALUE, and one with FROM under one with USING: the DISPLAY is unsuccessful, the ON EXCEPTION phrase is executed
*> and FUNCTION EXCEPTION-STATUS gives the name of the condition. An item with TO alone under an item with VALUE, and
*> under one with USING, is not referenced, so nothing overlaps and the DISPLAY is successful. With the second item in
*> column 4 the DISPLAY of FROM and USING is successful too.
*> A compiler that counts the items with VALUE alone prints OK for the first three, one that counts the item with TO
*> prints EXC for the next two, and one that raises another condition gives another name.
*> §2002:14.8.10.3 GR18: "If one or more of the exception conditions EC-SCREEN-FIELD-OVERLAP, EC-SCREEN-ITEM-TRUNCATED,
*> EC-SCREEN-LINE-NUMBER, or EC-SCREEN-STARTING-COLUMN exists during the execution of the DISPLAY statement, the
*> execution of the DISPLAY statement continues as described for that exception condition and upon completion, the
*> execution of the DISPLAY statement is considered unsuccessful." The last DISPLAY has one item of 999 characters in
*> column 1, longer than the line of any terminal: the field "would extend beyond the end of the terminal line"
*> (§2002:13.16.14.3 GR19), the condition is EC-SCREEN-ITEM-TRUNCATED and the ON EXCEPTION phrase is executed. A
*> compiler that truncates the item and takes the DISPLAY as successful prints OK.
*> The later texts have the same rules: §2014:14.9.10.3 GR13 and GR19, §2023:14.9.11.4 GR13 and GR19.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPOVLAP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "AAA".
01  WS-B PIC X(3) VALUE "BBB".
01  WS-LONG PIC X(999) VALUE ALL "L".
01  EC-1 PIC X(31) VALUE SPACES.
01  EC-2 PIC X(31) VALUE SPACES.
01  EC-3 PIC X(31) VALUE SPACES.
01  EC-7 PIC X(31) VALUE SPACES.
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
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
    05  LINE 1 COLUMN 3 VALUE "V".
01  S2.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
    05  LINE 1 COLUMN 3 VALUE "V".
01  S3.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
    05  LINE 1 COLUMN 3 PIC X(3) USING WS-B.
01  S4.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
    05  LINE 1 COLUMN 3 VALUE "V".
01  S5.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
    05  LINE 1 COLUMN 3 PIC X(3) TO WS-B.
01  S6.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-A.
    05  LINE 1 COLUMN 4 PIC X(3) USING WS-B.
01  S7.
    05  LINE 1 COLUMN 1 PIC X(999) FROM WS-LONG.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION
            MOVE "EXC" TO R2
            MOVE FUNCTION EXCEPTION-STATUS TO EC-2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S3
        ON EXCEPTION
            MOVE "EXC" TO R3
            MOVE FUNCTION EXCEPTION-STATUS TO EC-3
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
        ON EXCEPTION
            MOVE "EXC" TO R7
            MOVE FUNCTION EXCEPTION-STATUS TO EC-7
        NOT ON EXCEPTION MOVE "OK" TO R7
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "FROM AND VALUE " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "USING AND VALUE " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-2
    MOVE SPACES TO RESULT-LINE
    STRING "FROM AND USING " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-3
    MOVE SPACES TO RESULT-LINE
    STRING "TO AND VALUE " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "USING AND TO " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FROM BESIDE USING " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "999 CHARACTERS " R7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-7
    STOP RUN.
