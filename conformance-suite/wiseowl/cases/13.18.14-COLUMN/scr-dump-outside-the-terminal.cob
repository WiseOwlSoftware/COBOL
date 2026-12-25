*>--- conformance-case
*> id: scr-dump-outside-the-terminal
*> rules: [GR-13.18.14.4-18, GR-13.18.14.4-19, GR-13.18.35.4-14, 2014-GR-13.18.14.3-18, 2014-GR-13.18.14.3-19,
*>     2014-GR-13.18.35.3-14, 2002-GR-13.16.14.3-18, 2002-GR-13.16.33.3-14, 2002-GR-13.16.14.3-19]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-outside-the-terminal.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 4x10}
*> source-format: free
*> portable: unverified
*>---
*> On a terminal of 4 lines and 10 columns (WISEOWL_COBOL_TERMINAL_SIZE; the number of lines and columns is row I12
*> of docs/rearchitecture/DESIGN-screen-facility.md section 2.14). §2023:13.18.14.4 GR19: an item whose first column
*> "exceeds the number of columns available for a terminal" "does not take part" (ZZ at column 11), and otherwise
*> "the field is truncated at the end of the line" (ABCDE at column 8 shows ABC). §2023:13.18.35.4 GR14: an item
*> whose line "exceeds the number of lines available for a terminal" "does not take part" (YY at line 5).
*> §2023:13.18.14.4 GR18: for a column number of zero "the results are as if 1 were specified for the column number"
*> (Q at 4,1). Checking for EC-SCREEN is not enabled, so no condition is raised and the placement results alone
*> show.
*> A compiler that wraps the item to the next line, or draws an item it should leave out at the edge, draws another
*> screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDEDGES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-ZERO PIC 9 VALUE 0.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 8 VALUE "ABCDE".
    05  LINE 3 COLUMN 11 VALUE "ZZ".
    05  LINE 5 COLUMN 1 VALUE "YY".
    05  LINE 4 COLUMN WS-ZERO VALUE "Q".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
