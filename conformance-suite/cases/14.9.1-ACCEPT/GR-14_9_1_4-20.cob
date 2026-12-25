*>--- conformance-case
*> id: GR-14_9_1_4-20
*> rules: [GR-14.9.1.4-20, 2014-GR-14.9.1.3-20, FMT-12.3.7.2, 2014-FMT-12.3.6.1]
*> accept: {from: 2014}
*> requires: [A.4.2]
*> stdin: GR-14_9_1_4-20.in
*> source-format: free
*>---
*> §2023:14.9.1.4 GR20: "Data entered by the terminal operator in the current screen item shall be consistent with
*> the PICTURE clause of that item. If the screen item is numeric, the entered data shall be acceptable as an
*> argument to the NUMVAL function. If the screen item is numeric-edited, the entered data shall be acceptable as an
*> argument to the NUMVAL-C function." The operator keys ABC in an alphabetic item and leaves 123 in a numeric one.
*> The numeric-edited item starts as $12.0 with the cursor in its last column, by the CURSOR clause, and the key 5
*> makes it $12.5, whether a key replaces the character at the cursor or moves it to the right and out of the item.
*> After each key the content of the item is consistent, so the time of the verification, which is the implementor's,
*> changes nothing: both ACCEPT statements are successful and the fields get 123, ABC and 12.5. A compiler that
*> judges the numeric-edited item as NUMVAL does refuses the currency sign. What follows inconsistent data is the
*> implementor's and is not shown. The standard input holds the keys of the operator; a line end is the enter key.
*> The 2014 text has the same rule: §2014:14.9.1.3 GR20.
*> The SPECIAL-NAMES paragraph has the CRT STATUS clause and then the CURSOR clause, the order in which the general
*> formats of 2014 and 2023 print them (§2014:12.3.6.1, §2023:12.3.7.2). The format of 2002 prints the CURSOR clause
*> first (§2002:12.2.6.1), so the same program for 2002 is the test 2002-GR-14_8_1_3-20, with the two clauses the
*> other way round.
IDENTIFICATION DIVISION.
PROGRAM-ID. CONSDAT4.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-N PIC 9(3) VALUE 123.
01  WS-A PIC X(3) VALUE "???".
01  WS-E PIC 99V9 VALUE 12.0.
01  E-N PIC 999.
01  E-E PIC 99.9.
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  WS-CRT-1 PIC X(4) VALUE "????".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC 9(3) USING WS-N.
    05  LINE 2 COLUMN 1 PIC A(3) TO WS-A.
01  S2.
    05  LINE 3 COLUMN 1 PIC $99.9 USING WS-E.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE 002001 TO WS-CUR
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE WS-CRT TO WS-CRT-1
    MOVE "????" TO WS-CRT
    MOVE 003005 TO WS-CUR
    ACCEPT S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    MOVE WS-N TO E-N
    MOVE WS-E TO E-E
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST ACCEPT " R1 WS-CRT-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND ACCEPT " R2 WS-CRT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC=" E-N DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ALPHABETIC=" WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NUMERIC-EDITED=" E-E DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
