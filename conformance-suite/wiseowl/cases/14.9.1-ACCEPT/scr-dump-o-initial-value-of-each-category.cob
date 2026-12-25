*>--- conformance-case
*> id: scr-dump-o-initial-value-of-each-category
*> rules: [GR-14.9.1.4-13, 2014-GR-14.9.1.3-13, 2002-GR-14.8.1.3-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-initial-value-of-each-category.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-initial-value-of-each-category.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 9x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR13: "Identifiers specified in FROM or USING clauses or literals specified in FROM or VALUE
*> clauses provide the initial values displayed for the associated screen item during execution of an ACCEPT screen
*> statement. For elementary screen items that have no FROM, USING, or VALUE clause, the initial value is as if a
*> MOVE statement were executed with the screen item as the receiving field", from alphanumeric spaces for an
*> alphabetic, alphanumeric or alphanumeric-edited item, from national spaces for a national or national-edited
*> item, and from zeros for a boolean, numeric or numeric-edited item. Eight lines of five number signs are drawn
*> first. The ACCEPT has one TO item of each category at column 1 of the eight lines, in the order of the rule's
*> table, and at column 11 an item for each source: a FROM identifier, a USING identifier, a FROM literal and a
*> VALUE literal. The operator presses the enter key alone. Each field has replaced its number signs: by spaces, by
*> 00 for the boolean item and the numeric item (its device form, row I4 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14) and by 0.0 for the numeric-edited item of PICTURE
*> 9.9. The transfer of §2023:14.9.1.4 GR22 gives the eight data items those values, and the USING item its own.
*> A runtime that shows the data item of a TO clause, leaves a field's place as it was, or gives a boolean item
*> spaces draws another screen or prints other lines.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXINICA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-AL PIC A(2) VALUE "ZZ".
01  WS-AN PIC X(2) VALUE "??".
01  WS-AE PIC X(3) VALUE "???".
01  WS-BO PIC 1(2) VALUE B"11".
01  WS-NA PIC N(2) VALUE N"??".
01  WS-NE PIC N(3) VALUE N"???".
01  WS-NU PIC 9(2) VALUE 55.
01  WS-ED PIC 9V9 VALUE 5.5.
01  WS-F PIC X(2) VALUE "FI".
01  WS-U PIC X(2) VALUE "US".
01  WS-XED PIC 9.9.
01  WS-XBO PIC X(2) VALUE "??".
01  WS-XNA PIC X(2) VALUE "??".
01  WS-XNE PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R0.
    05  LINE 1 COLUMN 1 VALUE "#####".
    05  LINE 2 COLUMN 1 VALUE "#####".
    05  LINE 3 COLUMN 1 VALUE "#####".
    05  LINE 4 COLUMN 1 VALUE "#####".
    05  LINE 5 COLUMN 1 VALUE "#####".
    05  LINE 6 COLUMN 1 VALUE "#####".
    05  LINE 7 COLUMN 1 VALUE "#####".
    05  LINE 8 COLUMN 1 VALUE "#####".
01  S1.
    05  LINE 1 COLUMN 1 PIC A(2) TO WS-AL.
    05  LINE 2 COLUMN 1 PIC X(2) TO WS-AN.
    05  LINE 3 COLUMN 1 PIC XBX TO WS-AE.
    05  LINE 4 COLUMN 1 PIC 1(2) TO WS-BO.
    05  LINE 5 COLUMN 1 PIC N(2) TO WS-NA.
    05  LINE 6 COLUMN 1 PIC NBN TO WS-NE.
    05  LINE 7 COLUMN 1 PIC 9(2) TO WS-NU.
    05  LINE 8 COLUMN 1 PIC 9.9 TO WS-ED.
    05  LINE 1 COLUMN 11 PIC X(2) FROM WS-F.
    05  LINE 2 COLUMN 11 PIC X(2) USING WS-U.
    05  LINE 3 COLUMN 11 PIC X(2) FROM "FL".
    05  LINE 4 COLUMN 11 VALUE "VL".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R0
    ACCEPT S1
    MOVE WS-ED TO WS-XED
    MOVE SPACES TO RESULT-LINE
    STRING "AL=" WS-AL ". AN=" WS-AN ". AE=" WS-AE ". NU=" WS-NU ". ED=" WS-XED ". U=" WS-U "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    IF WS-BO = B"00"
        MOVE "00" TO WS-XBO
    END-IF
    IF WS-NA = N"  "
        MOVE SPACES TO WS-XNA
    END-IF
    IF WS-NE = N"   "
        MOVE SPACES TO WS-XNE
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "BO=" WS-XBO ". NA=" WS-XNA ". NE=" WS-XNE "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
