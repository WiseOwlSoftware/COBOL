*>--- conformance-case
*> id: scr-dump-o-screen-items-are-internal
*> rules: [GR-8.6.3-p5, 2014-GR-8.6.2-p5, 2002-GR-8.6.2-p5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-screen-items-are-internal.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.6.3: "Records, subordinate data items, and various associated control information described in the
*> local-storage, linkage, report, and screen sections are always internal", and of an internal item "the storage
*> associated with it is associated only with the runtime module that describes it". Two programs each describe a
*> screen record S1 with an item SI. The first turns HIGHLIGHT on for its SI (§2023:14.9.39.4 GR11) and displays its
*> record, then calls the second, which displays its own record, turns UNDERLINE on for its own SI and displays it
*> again; the first then displays its record once more. The first program's item is highlighted and never
*> underlined, and the second program's item is never highlighted.
*> A runtime in which the two programs share the items of one name highlights SUB or underlines MAIN.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXINTMN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  SI LINE 1 COLUMN 1 VALUE "MAIN".
PROCEDURE DIVISION.
MAIN-PARA.
    SET SI ATTRIBUTE HIGHLIGHT ON
    DISPLAY S1
    CALL "SDXINTSB"
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
END PROGRAM SDXINTMN.

IDENTIFICATION DIVISION.
PROGRAM-ID. SDXINTSB.
DATA DIVISION.
SCREEN SECTION.
01  S1.
    05  SI LINE 2 COLUMN 1 VALUE "SUB".
PROCEDURE DIVISION.
SUB-PARA.
    DISPLAY S1
    SET SI ATTRIBUTE UNDERLINE ON
    DISPLAY S1
    GOBACK.
END PROGRAM SDXINTSB.
