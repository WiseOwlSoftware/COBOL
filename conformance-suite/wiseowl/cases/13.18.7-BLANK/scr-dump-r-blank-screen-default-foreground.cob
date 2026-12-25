*>--- conformance-case
*> id: scr-dump-r-blank-screen-default-foreground
*> rules: [GR-13.18.7.3-4, GR-13.18.7.3-3, 2014-GR-13.18.7.2-4, 2014-GR-13.18.7.2-3, 2002-GR-13.16.7.2-4,
*>     2002-GR-13.16.7.2-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-r-blank-screen-default-foreground.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x12}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.7.3 GR4: "The BLANK SCREEN clause in combination with the FOREGROUND-COLOR clause for the same screen
*> item, or for a screen item to which it is subordinate, establishes the default foreground color to be used until
*> the same combination is encountered specifying another foreground color." §2023:13.18.7.3 GR3 says the same of
*> BACKGROUND-COLOR and the default background color.
*> The DISPLAY of R1, which writes BLANK SCREEN and FOREGROUND-COLOR 6, makes 6 the default foreground and
*> establishes no background. R2 has no BLANK clause: its item EF has its own foreground 3, and CD, which writes no
*> color, has the default (§2023:13.18.23.4 GR4: "the foreground color is implementor-defined"; row I5 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14 determines the screen's default color). R3 writes
*> BLANK SCREEN with BACKGROUND-COLOR 5: that combination specifies no foreground color, so the default foreground
*> stays 6 and the default background becomes 5. R4 writes BLANK SCREEN with both clauses: the defaults become
*> foreground 2 and background 0, which is a color number as the others are.
*> A runtime that forgets the default foreground when a BLANK SCREEN names a background alone writes background 5
*> alone at the third statement; one that takes color number 0 for no color writes no default background at the
*> fourth.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading of a dump ends with the default
*> colors the screen has (default foreground N background N). With a default color every cell of the screen has it,
*> so every line has a run. After a DISPLAY screen statement the cursor stands after the last character drawn (the
*> design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDRDEFFG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1 BLANK SCREEN FOREGROUND-COLOR 6.
    05  LINE 1 COLUMN 1 VALUE "AB".
01  R2.
    05  LINE 2 COLUMN 1 VALUE "CD".
    05  LINE 2 COLUMN 4 FOREGROUND-COLOR 3 VALUE "EF".
01  R3 BLANK SCREEN BACKGROUND-COLOR 5.
    05  LINE 3 COLUMN 1 VALUE "GH".
01  R4 BLANK SCREEN FOREGROUND-COLOR 2 BACKGROUND-COLOR 0.
    05  LINE 1 COLUMN 1 VALUE "IJ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    DISPLAY R2
    DISPLAY R3
    DISPLAY R4
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
