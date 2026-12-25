*>--- conformance-case
*> id: scr-dump-o-color-numbers-of-an-identifier
*> rules: [GR-13.18.4.4-1, GR-13.18.4.4-4, GR-13.18.23.4-1, 2014-GR-13.18.4.3-1, 2014-GR-13.18.4.3-4,
*>     2014-GR-13.18.23.3-1, 2002-GR-13.16.4.3-1, 2002-GR-13.16.4.3-2, 2002-GR-13.16.4.3-4, 2002-GR-13.16.21.3-1,
*>     2002-GR-13.16.21.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-color-numbers-of-an-identifier.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-color-numbers-of-an-identifier.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.4.4 GR1 and §2023:13.18.23.4 GR1: "When an ACCEPT screen statement or a DISPLAY screen statement
*> referencing the associated screen item is executed, the content of the data item referenced by identifier-1 shall
*> be in the range of 0 to 7." GR2 of each: "the content of the data item referenced by identifier-1 specifies the
*> color number". §2023:13.18.4.4 GR4: "When a BACKGROUND-COLOR clause is not specified or the value is not in the
*> range 0 to 7, the background color is implementor-defined"; WiseOwl COBOL's determination (row I5 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14) is the screen's default color, which is the
*> terminal's own when no BLANK SCREEN has set one, so such an item has no color of its own. AB takes both colors
*> from data items and CD writes neither clause. The four DISPLAY statements find background 0 and foreground 7 (the
*> two ends of the range), then 7 and 0, then background 8 with foreground 3, then background 4 with foreground 8:
*> each end of the range is a color, and 8 is none. The first ACCEPT finds background 1 and foreground 6 for its
*> input field, the second finds 9 for both.
*> A runtime that reads the data items once, takes 0 for no color, takes 8 for a color, or reads them for DISPLAY
*> alone writes other runs.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXCOLID.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-BG PIC 9 VALUE 0.
01  WS-FG PIC 9 VALUE 7.
01  WS-A PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 BACKGROUND-COLOR WS-BG FOREGROUND-COLOR WS-FG VALUE "AB".
    05  LINE 1 COLUMN 4 VALUE "CD".
01  S2.
    05  LINE 2 COLUMN 1 BACKGROUND-COLOR WS-BG FOREGROUND-COLOR WS-FG PIC X(2) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    MOVE 7 TO WS-BG
    MOVE 0 TO WS-FG
    DISPLAY S1
    MOVE 8 TO WS-BG
    MOVE 3 TO WS-FG
    DISPLAY S1
    MOVE 4 TO WS-BG
    MOVE 8 TO WS-FG
    DISPLAY S1
    MOVE 1 TO WS-BG
    MOVE 6 TO WS-FG
    ACCEPT S2
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE 9 TO WS-BG
    MOVE 9 TO WS-FG
    ACCEPT S2
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
