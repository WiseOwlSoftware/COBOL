*>--- conformance-case
*> id: scr-dump-o-initial-attributes-as-described
*> rules: [GR-8.6.4-p2, 2014-GR-8.6.3-p2, 2002-GR-8.6.3-p2, GR-13.9.4-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-initial-attributes-as-described.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.6.4: "The initial state of a screen item attribute depends on the description of the screen item."
*> §2023:14.6.2.3.2, of the initial state of a runtime element: "The attributes of screen items are set as specified
*> in the screen description entry." The called program has three items: one written with HIGHLIGHT, one with no
*> attribute and one with UNDERLINE and BLINK. It displays them, turns HIGHLIGHT off for the first, REVERSE-VIDEO on
*> for the second and BLINK off for the third, and displays them again. The first display shows each item as its own
*> entry describes it and the second shows the settings. The program is cancelled and called again: it is in its
*> initial state, and the third display shows again what the three entries describe, each a different state.
*> A runtime that gives every attribute one initial state (off), or keeps the settings through CANCEL, writes other
*> runs in the first or the third dump.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXINIAM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-GAP PIC X(60) VALUE ALL "*".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SDXINIAS"
    CANCEL "SDXINIAS"
    CALL "SDXINIAS"
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
END PROGRAM SDXINIAM.

IDENTIFICATION DIVISION.
PROGRAM-ID. SDXINIAS.
DATA DIVISION.
SCREEN SECTION.
01  S1.
    05  SA LINE 1 COLUMN 1 HIGHLIGHT VALUE "AA".
    05  SB LINE 1 COLUMN 4 VALUE "BB".
    05  SC LINE 1 COLUMN 7 UNDERLINE BLINK VALUE "CC".
PROCEDURE DIVISION.
SUB-PARA.
    DISPLAY S1
    SET SA ATTRIBUTE HIGHLIGHT OFF
    SET SB ATTRIBUTE REVERSE-VIDEO ON
    SET SC ATTRIBUTE BLINK OFF
    DISPLAY S1
    GOBACK.
END PROGRAM SDXINIAS.
