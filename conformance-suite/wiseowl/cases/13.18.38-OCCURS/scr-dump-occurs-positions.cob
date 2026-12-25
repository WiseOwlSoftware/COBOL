*>--- conformance-case
*> id: scr-dump-occurs-positions
*> rules: [GR-13.18.38.4-5, GR-13.18.38.4-6, 2014-GR-13.18.38.3-5, 2014-GR-13.18.38.3-6, 2002-GR-13.16.36.3-5,
*>     2002-GR-13.16.36.3-6]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-occurs-positions.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.38.4 GR6 a: "If the description of that screen item contains a COLUMN clause, each occurrence behaves
*> as though it had the same COLUMN clause specified"; GR6 c says the same of a LINE clause with PLUS. GR5: "the
*> data values for corresponding table elements are moved from the data table element to the screen table element".
*> The three occurrences with COLUMN PLUS 2 follow the mark in column 1 at columns 3, 6 and 9 of line 2 and show A1,
*> B2 and C3. The two occurrences with LINE PLUS 1 COLUMN 5 are on lines 3 and 4 and show X1 and Y2.
*> A compiler that draws every occurrence at one place, or shows the first element in each, draws another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDOCCPOS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T.
    05  WS-E PIC X(2) OCCURS 3 TIMES.
01  WS-U.
    05  WS-F PIC X(2) OCCURS 2 TIMES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 1 VALUE ">".
    05  COLUMN PLUS 2 PIC X(2) OCCURS 3 TIMES FROM WS-E.
    05  LINE PLUS 1 COLUMN 5 PIC X(2) OCCURS 2 TIMES FROM WS-F.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "A1B2C3" TO WS-T
    MOVE "X1Y2" TO WS-U
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
