*>--- conformance-case
*> id: scr-dump-o-attributes-of-each-location
*> rules: [GR-9.2.1-p3, 2014-GR-9.2.1-p3, 2002-GR-9.2.1-p3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-attributes-of-each-location.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.2.1: "A screen has visible attributes associated with each display location." The first DISPLAY draws six
*> highlighted characters at 1,1. The second draws BB, an item with no attribute, at columns 5 and 6: those two
*> locations lose the highlight and the four before them keep it. The third draws CC underlined at columns 3 and 4:
*> columns 1 and 2 stay highlighted, 3 and 4 are underlined and not highlighted, 5 and 6 have no attribute.
*> A runtime that keeps one attribute for a line, or leaves the attribute of the item drawn before on a location
*> that a later item takes, writes other runs.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXATLOC.
DATA DIVISION.
WORKING-STORAGE SECTION.

01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 1 COLUMN 1 HIGHLIGHT VALUE "AAAAAA".
01  R2.
    05  LINE 1 COLUMN 5 VALUE "BB".
01  R3.
    05  LINE 1 COLUMN 3 UNDERLINE VALUE "CC".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    DISPLAY R2
    DISPLAY R3
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
