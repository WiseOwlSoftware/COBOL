*>--- conformance-case
*> id: scr-show-accept-at-a-position
*> rules: [2002-GR-14.8.1.3-15, 2014-GR-14.9.1.3-15, GR-14.9.1.4-15, 2002-GR-13.16.14.3-14, 2014-GR-13.18.14.3-14,
*>    GR-13.18.14.4-14, 2002-GR-13.16.33.3-11, 2014-GR-13.18.35.3-11, GR-13.18.35.4-11]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-accept-at-a-position.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR15: "The LINE and COLUMN phrases give the position on the terminal display screen at which the
*> screen record associated with screen-name-1 is to start. Column and line number positions are specified in terms of
*> alphanumeric character positions. The position is relative to the leftmost character column in the topmost line of
*> the display that is identified as column 1 of line 1. Each subordinate elementary screen item is located relative to
*> the start of the containing screen record. Identifier-3 and identifier-4 are evaluated once at the start of
*> execution of the statement."
*> The cursor locator tells where the item is: when the ACCEPT ends it holds "the position of the visible cursor at the
*> time the operator presses the terminator key" (§2002:9.2.5 p2), three digits of the line, "the topmost line being
*> 001", and three of the column, "the first column number being 001" (§2002:9.2.5 p3). Before each ACCEPT it is
*> 000000, which is no position in an input field, so the cursor starts at the first one (§2002:14.8.1.3 GR18 b).
*> The item at line 1, column 1 of its record. §2002:13.16.33.3 GR11: "A line number of 1 represents the first line of
*> the screen record." §2002:13.16.14.3 GR14: "A column number of 1 represents the first column of the screen record."
*> AT LINE 1 COLUMN 1 and the enter key alone: 001001. AT LINE 3 COLUMN 11: 003011. A compiler that counts either
*> number from 0 gives 002002 for the first and 004012 for the second.
*> The item at line 2, column 3 of its record, AT LINE 3 COLUMN 11: it starts on line 4 in column 13. The keys AB move
*> the cursor by two alphanumeric character positions: 004015.
*> A record of two items, at 1, 1 and at 3, 5, AT LINE 2 COLUMN 4. The key X fills the first, whose AUTO clause moves
*> the cursor to the second, on line 4 in column 8, where Y is keyed: 004009. A compiler that places the items after
*> the first at another distance gives another line or column.
*> Evaluated once: the operand of the LINE phrase is an element of a table whose subscript is a function that counts
*> its activations, and so is that of the COLUMN phrase. The first elements are 3 and 5: the locator is 003005, and the
*> next activation after the statement returns 2 for each. A compiler that evaluates an identifier twice places the
*> record by the second element, or gets 3.
*> At the start: the operand of the LINE phrase is also the item the statement transfers to. It holds 4; the key 9
*> makes the screen item 90, whether the key replaces the first 0 or is put before it, and the operand is 90 after the
*> statement, but the locator is 004002, by the place the operand gave at the start.
*> The later texts have the same rules: §2014:14.9.1.3 GR15, §2023:14.9.1.4 GR15, §2014:13.18.14.3 GR14,
*> §2023:13.18.14.4 GR14, §2014:13.18.35.3 GR11, §2023:13.18.35.4 GR11, §2014:9.2.5, §2023:9.2.5. The standard input
*> holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
FUNCTION-ID. SRPNEXTA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CALLS VALUE "00".
    05  TIMES-CALLED PIC 9 OCCURS 2 TIMES.
LINKAGE SECTION.
01  WHICH PIC 9.
01  RES PIC 9.
PROCEDURE DIVISION USING WHICH RETURNING RES.
    ADD 1 TO TIMES-CALLED (WHICH)
    MOVE TIMES-CALLED (WHICH) TO RES
    GOBACK.
END FUNCTION SRPNEXTA.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPACCAT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
REPOSITORY.
    FUNCTION SRPNEXTA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(4) VALUE SPACES.
01  WS-B PIC X(4) VALUE SPACES.
01  LINE-VALUES VALUE "379".
    05  T-LINE PIC 9 OCCURS 3 TIMES.
01  COLUMN-VALUES VALUE "579".
    05  T-COLUMN PIC 9 OCCURS 3 TIMES.
01  WS-ONE PIC 9 VALUE 1.
01  WS-TWO PIC 9 VALUE 2.
01  NEXT-1 PIC 9 VALUE 0.
01  NEXT-2 PIC 9 VALUE 0.
01  WS-L PIC 99 VALUE 4.
01  P1 PIC X(6) VALUE "??????".
01  P2 PIC X(6) VALUE "??????".
01  P3 PIC X(6) VALUE "??????".
01  P4 PIC X(6) VALUE "??????".
01  P5 PIC X(6) VALUE "??????".
01  P6 PIC X(6) VALUE "??????".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(4) TO WS-A.
01  S2.
    05  LINE 2 COLUMN 3 PIC X(4) TO WS-A.
01  S3.
    05  LINE 1 COLUMN 1 PIC X TO WS-A AUTO.
    05  LINE 3 COLUMN 5 PIC X(4) TO WS-B.
01  S4.
    05  LINE 1 COLUMN 1 PIC 9(2) TO WS-L.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 AT LINE 1 COLUMN 1 END-ACCEPT
    MOVE WS-CUR-X TO P1
    MOVE 0 TO WS-CUR
    ACCEPT S1 AT LINE 3 COLUMN 11 END-ACCEPT
    MOVE WS-CUR-X TO P2
    MOVE 0 TO WS-CUR
    ACCEPT S2 AT LINE 3 COLUMN 11 END-ACCEPT
    MOVE WS-CUR-X TO P3
    MOVE 0 TO WS-CUR
    ACCEPT S3 AT LINE 2 COLUMN 4 END-ACCEPT
    MOVE WS-CUR-X TO P4
    MOVE 0 TO WS-CUR
    ACCEPT S1
        AT LINE T-LINE (FUNCTION SRPNEXTA (WS-ONE))
        COLUMN T-COLUMN (FUNCTION SRPNEXTA (WS-TWO))
    END-ACCEPT
    MOVE WS-CUR-X TO P5
    MOVE 0 TO WS-CUR
    MOVE FUNCTION SRPNEXTA (WS-ONE) TO NEXT-1
    MOVE FUNCTION SRPNEXTA (WS-TWO) TO NEXT-2
    ACCEPT S4 AT LINE WS-L END-ACCEPT
    MOVE WS-CUR-X TO P6
    MOVE SPACES TO RESULT-LINE
    STRING "1, 1 OF THE RECORD AT 1, 1=" P1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "1, 1 OF THE RECORD AT 3, 11=" P2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "2, 3 OF THE RECORD AT 3, 11, TWO KEYS=" P3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "3, 5 OF THE RECORD AT 2, 4, ONE KEY=" P4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "POSITION FROM TWO TABLES=" P5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT ACTIVATIONS=" NEXT-1 NEXT-2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "POSITION FROM THE RECEIVING ITEM=" P6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "RECEIVING ITEM=" WS-L DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
END PROGRAM SRPACCAT.
