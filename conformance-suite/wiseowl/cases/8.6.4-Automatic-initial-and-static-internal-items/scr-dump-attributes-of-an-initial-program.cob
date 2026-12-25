*>--- conformance-case
*> id: scr-dump-attributes-of-an-initial-program
*> rules: [GR-8.6.4-p5, 2014-GR-8.6.3-p5, 2002-GR-8.6.3-p5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-attributes-of-an-initial-program.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.6.4: "screen item attributes in an initial program are treated as initial items. They are set to their
*> initial state each time an initial program is activated." The called program IS INITIAL; it shows its item and
*> then turns UNDERLINE on for it. Both calls show the item as its entry says, with no attribute. The test
*> scr-dump-attributes-last-used-and-cancel shows the same program without INITIAL, where the second call is
*> underlined.
*> A runtime that keeps the setting of an initial program writes a run in the second dump.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDATTIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SDATTIB"
    CALL "SDATTIB"
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
END PROGRAM SDATTIN.

IDENTIFICATION DIVISION.
PROGRAM-ID. SDATTIB IS INITIAL.
DATA DIVISION.
SCREEN SECTION.
01  S1.
    05  SI LINE 1 COLUMN 1 VALUE "AA".
PROCEDURE DIVISION.
SUB-PARA.
    DISPLAY S1
    SET SI ATTRIBUTE UNDERLINE ON
    GOBACK.
END PROGRAM SDATTIB.
