*>--- conformance-case
*> id: scr-dump-o-display-position-identifiers
*> rules: [GR-14.9.11.4-14, 2014-GR-14.9.10.3-14, 2002-GR-14.8.10.3-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-display-position-identifiers.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.11.4 GR14: "The LINE and COLUMN phrases give the position on the terminal display screen at which the
*> screen record associated with screen-name-1 is to start", "Each subordinate elementary screen item is located
*> relative to the start of the containing screen record" and "Identifier-2 and identifier-3 are evaluated once at
*> the start of execution of the statement." The operands are data items. They hold 1 and 1 at the first DISPLAY (AB
*> at 1,1 and CD one line down and two columns right), 3 and 10 at the second (AB at 3,10), and at the third the
*> LINE phrase alone finds 5 (AB at 5,1). At the fourth the COLUMN phrase alone finds 20 (AB at 1,20). Both items of
*> the record move by the one value each statement finds at its start.
*> A compiler that evaluates an operand once for the program draws every record at 1,1; one that places the second
*> item by a number of its own draws CD elsewhere.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXDISID.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-L PIC 9 VALUE 1.
01  WS-C PIC 99 VALUE 1.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "AB".
    05  LINE 2 COLUMN 3 VALUE "CD".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 AT LINE WS-L COLUMN WS-C
    MOVE 3 TO WS-L
    MOVE 10 TO WS-C
    DISPLAY S1 AT LINE WS-L COLUMN WS-C
    MOVE 5 TO WS-L
    DISPLAY S1 AT LINE WS-L
    MOVE 20 TO WS-C
    DISPLAY S1 AT COLUMN WS-C
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
