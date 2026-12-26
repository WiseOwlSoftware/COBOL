*>--- conformance-case
*> id: 2002-GR-13_16_54_3-2
*> rules: [2002-GR-13.16.54.3-2, 2014-GR-13.18.56.3-2, GR-13.18.56.4-2]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: 2002-GR-13_16_54_3-2.in
*> source-format: free
*>---
*> §2002:13.16.54.3 GR2: "The TO clause has an effect only during execution of an ACCEPT screen statement referencing
*> the screen item." A DISPLAY references the FROM, USING and VALUE items only (§2002:14.8.10.3 GR12), so a TO item on
*> the columns of a VALUE item is no overlap; a second VALUE item in its place is one, and the DISPLAY is unsuccessful.
*> The field of the TO item is not changed. A compiler that takes the TO item as an item of the DISPLAY prints DISPLAY,
*> TO ITEM OVERLAPS EXC.
*> S3 has two items with TO. A DISPLAY of it stores nothing. ACCEPT F2 references the second alone: the keys XYZ go to
*> WS-B, the effect of its TO clause, and WS-A keeps AAA, since the TO clause of F1 has none. Then ACCEPT F1 gives UVW
*> to WS-A, and WS-B keeps XYZ. A compiler that transfers every item of the record puts spaces in the item that is not
*> referenced. The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.18.56.3 GR2, §2023:13.18.56.4 GR2.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. TOONLYAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-IN PIC X(3) VALUE "KEP".
01  WS-A PIC X(3) VALUE "AAA".
01  WS-B PIC X(3) VALUE "BBB".
01  A-1 PIC X(3) VALUE "???".
01  B-1 PIC X(3) VALUE "???".
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "   ".
    05  LINE 1 COLUMN 2 PIC X(3) TO WS-IN.
01  S2.
    05  LINE 1 COLUMN 1 VALUE "   ".
    05  LINE 1 COLUMN 2 VALUE "   ".
01  S3.
    05  F1 LINE 1 COLUMN 1 PIC X(3) TO WS-A.
    05  F2 LINE 2 COLUMN 1 PIC X(3) TO WS-B.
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
    DISPLAY S3 END-DISPLAY
    ACCEPT F2 END-ACCEPT
    MOVE WS-A TO A-1
    MOVE WS-B TO B-1
    ACCEPT F1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY, TO ITEM OVERLAPS " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY, VALUE ITEM OVERLAPS " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-IN DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT OF THE SECOND ITEM=" A-1 " " B-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT OF THE FIRST ITEM=" WS-A " " WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
