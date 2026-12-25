*>--- conformance-case
*> id: scr-show-portion-at-the-same-position
*> rules: [2002-GR-13.16.33.3-10, 2014-GR-13.18.35.3-10, GR-13.18.35.4-10]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-portion-at-the-same-position.in
*> source-format: free
*>---
*> §2002:13.16.33.3 GR10: "The LINE clause, in conjunction with the COLUMN clause, establishes the starting coordinates
*> for a screen item within a screen record. The LINE clause specifies the vertical coordinate. Positioning of the
*> screen record and within the screen record appears the same on the terminal display regardless of whether the whole
*> screen record or just a portion of it is referenced in an ACCEPT screen or a DISPLAY screen statement."
*> The cursor locator tells where an input item is: the operator presses the enter key alone, so the cursor is at the
*> start of the first input field, and the locator holds its line and its column (§2002:9.2.5 p2 and p3). Before each
*> ACCEPT it is 000000, which is no position in an input field (§2002:14.8.1.3 GR18 b).
*> The coordinates: items with LINE 5 COLUMN 7 and LINE 6 COLUMN 7 give 005007 and 006007.
*> An ACCEPT of a portion: in S1 the item F1 of the group G1 has LINE PLUS 2 COLUMN PLUS 5 after an item on line 2 that
*> ends in column 4, so it is on line 4 from column 9 (§2002:13.16.33.3 GR12, §2002:13.16.14.3 GR15). ACCEPT S1, ACCEPT
*> G1 and ACCEPT F1 give 004009 each. A compiler that places the group or the item as a record of its own gives 002005.
*> A DISPLAY of a portion: in S4 the group G4 has an item with COLUMN PLUS 2 after an item that ends in column 6, which
*> is column 8, and an item in column 8. The two overlap, so the DISPLAY is unsuccessful (§2002:14.8.10.3 GR12 and
*> GR18), whether it names S4 or G4. In S5 the second of them is in column 2, where the first would be if the group
*> began the record: no overlap, whether the DISPLAY names S5 or G5. A compiler that counts the column of a portion
*> from the start of the record prints OK for G4 and EXC for G5.
*> The later texts have the same rule: §2014:13.18.35.3 GR10, §2023:13.18.35.4 GR10. The standard input holds the keys
*> of the operator; a line end is the enter key.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPPORT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(3) VALUE SPACES.
01  P1 PIC X(6) VALUE "??????".
01  P2 PIC X(6) VALUE "??????".
01  P3 PIC X(6) VALUE "??????".
01  P4 PIC X(6) VALUE "??????".
01  P5 PIC X(6) VALUE "??????".
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 VALUE "AB".
    05  G1.
        10  F1 LINE PLUS 2 COLUMN PLUS 5 PIC X(3) TO WS-A.
01  S2.
    05  LINE 5 COLUMN 7 PIC X(3) TO WS-A.
01  S3.
    05  LINE 6 COLUMN 7 PIC X(3) TO WS-A.
01  S4.
    05  LINE 1 COLUMN 5 VALUE "  ".
    05  G4.
        10  COLUMN PLUS 2 VALUE " ".
        10  LINE 1 COLUMN 8 VALUE " ".
01  S5.
    05  LINE 1 COLUMN 5 VALUE "  ".
    05  G5.
        10  COLUMN PLUS 2 VALUE " ".
        10  LINE 1 COLUMN 2 VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S2 END-ACCEPT
    MOVE WS-CUR-X TO P1
    MOVE 0 TO WS-CUR
    ACCEPT S3 END-ACCEPT
    MOVE WS-CUR-X TO P2
    MOVE 0 TO WS-CUR
    ACCEPT S1 END-ACCEPT
    MOVE WS-CUR-X TO P3
    MOVE 0 TO WS-CUR
    ACCEPT G1 END-ACCEPT
    MOVE WS-CUR-X TO P4
    MOVE 0 TO WS-CUR
    ACCEPT F1 END-ACCEPT
    MOVE WS-CUR-X TO P5
    MOVE 0 TO WS-CUR
    DISPLAY S4
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY G4
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY S5
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-DISPLAY
    DISPLAY G5
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 5 COLUMN 7=" P1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 6 COLUMN 7=" P2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT OF THE RECORD=" P3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT OF THE GROUP=" P4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT OF THE ITEM=" P5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 8 TWICE, THE RECORD " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 8 TWICE, THE GROUP " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMNS 8 AND 2, THE RECORD " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMNS 8 AND 2, THE GROUP " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
