*>--- conformance-case
*> id: scr-dump-r-blank-screen-default-background
*> rules: [GR-13.18.7.3-2, GR-13.18.7.3-3, 2014-GR-13.18.7.2-2, 2014-GR-13.18.7.2-3, 2002-GR-13.16.7.2-2,
*>     2002-GR-13.16.7.2-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-r-blank-screen-default-background.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x12}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.7.3 GR3: "The BLANK SCREEN clause in combination with the BACKGROUND-COLOR clause for the same screen
*> item, or for a screen item to which it is subordinate, establishes the default background color to be used until
*> the same combination is encountered specifying another background color." §2023:13.18.7.3 GR2: "the screen is
*> cleared and the cursor is placed at line 1, column 1", and "Upon clearing the screen, the background color for
*> the entire screen is set to the value applicable at the time."
*> The DISPLAY of R1, which writes BLANK SCREEN and BACKGROUND-COLOR 4, makes 4 the default: every cell of the
*> screen has it. R2 has no BLANK clause: its item EF has its own background 2, and CD, which writes no color, has
*> the default (§2023:13.18.4.4 GR4: "the background color is implementor-defined"; row I5 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14 determines the screen's default color), and the
*> default stays 4. R3 writes BLANK SCREEN alone: the screen is cleared with the background applicable at the time,
*> 4, which takes EF's color away, and the cursor is at line 1 column 1, since the entry draws no character. In R4
*> the entry with BLANK SCREEN is subordinate to a group that writes BACKGROUND-COLOR 1: the default becomes 1.
*> A runtime that keeps no default background writes no default in the headings and no run for the cleared cells;
*> one that takes the color of any item for the default changes it at the second statement; one that looks for the
*> color in the entry of the BLANK clause alone keeps 4 at the fourth.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading of a dump ends with the default
*> colors the screen has (default foreground N background N). With a default color every cell of the screen has it,
*> so every line has a run. After a DISPLAY screen statement the cursor stands after the last character drawn (the
*> design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDRDEFBG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1 BLANK SCREEN BACKGROUND-COLOR 4.
    05  LINE 1 COLUMN 1 VALUE "AB".
01  R2.
    05  LINE 2 COLUMN 1 VALUE "CD".
    05  LINE 2 COLUMN 4 BACKGROUND-COLOR 2 VALUE "EF".
01  R3.
    05  BLANK SCREEN.
01  R4 BACKGROUND-COLOR 1.
    05  LINE 3 COLUMN 1 BLANK SCREEN VALUE "GH".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    DISPLAY R2
    DISPLAY R3
    DISPLAY R4
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
