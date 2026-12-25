*>--- conformance-case
*> id: scr-dump-default-terminal-size
*> rules: [GR-13.18.35.4-14, GR-13.18.14.4-19, 2014-GR-13.18.35.3-14, 2014-GR-13.18.14.3-19, 2002-GR-13.16.33.3-14]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-default-terminal-size.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.35.4 GR14 speaks of "the number of lines available for a terminal" and §2023:13.18.14.4 GR19 of "the
*> number of columns available for a terminal"; neither gives the number. WiseOwl COBOL's determination (row I12 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14): 24 by 80 when no screen device reports a size and
*> WISEOWL_COBOL_TERMINAL_SIZE is not set. So Z at line 24 column 79 is drawn, N at line 25 and M at column 81 are
*> not.
*> A runtime with another default size draws N or M, or leaves Z out, and the heading of the dump names its size.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDSIZE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 24 COLUMN 79 VALUE "Z".
    05  LINE 25 COLUMN 1 VALUE "N".
    05  LINE 1 COLUMN 81 VALUE "M".
    05  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
