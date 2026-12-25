*>--- conformance-case
*> id: scr-dump-attributes
*> rules: [GR-13.18.9.3-1, GR-13.18.9.3-2, GR-13.18.59.3-1, GR-13.18.59.3-2, GR-13.18.48.3-1, GR-13.18.48.3-2,
*>     GR-13.18.30.3-2, GR-13.18.36.3-2, 2014-GR-13.18.9.2-1, 2014-GR-13.18.9.2-2, 2014-GR-13.18.59.2-1,
*>     2014-GR-13.18.59.2-2, 2014-GR-13.18.48.2-1, 2014-GR-13.18.48.2-2, 2014-GR-13.18.30.2-2, 2014-GR-13.18.36.2-2,
*>     2002-GR-13.16.9.2-1, 2002-GR-13.16.57.2-1, 2002-GR-13.16.57.2-2, 2002-GR-13.16.46.2-1, 2002-GR-13.16.46.2-2,
*>     2002-GR-13.16.28.2-2, 2002-GR-13.16.34.2-2, 2002-GR-13.16.9.2-2, GR-9.2.1-p3, 2014-GR-9.2.1-p3,
*>     2002-GR-9.2.1-p3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-attributes.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.9.3 GR2: "the characters that constitute the screen item will blink"; §2023:13.18.59.3 GR2,
*> §2023:13.18.48.3 GR2, §2023:13.18.30.3 GR2 and §2023:13.18.36.3 GR2 say the same of UNDERLINE, REVERSE-VIDEO,
*> HIGHLIGHT and LOWLIGHT. GR1 of BLINK, UNDERLINE and REVERSE-VIDEO: a clause at the group level "applies to each
*> elementary screen item in that group". Line 1 holds one item for each clause and PL with none; on line 2 both
*> items of the group blink and are underlined, and the second has its own REVERSE-VIDEO as well; on line 3 both
*> items of the group that writes REVERSE-VIDEO have it.
*> A compiler that drops an attribute, gives it to the wrong item, or does not pass a group's clause to its items
*> writes other runs.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDATTR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 BLINK VALUE "BL".
    05  LINE 1 COLUMN 4 UNDERLINE VALUE "UN".
    05  LINE 1 COLUMN 7 REVERSE-VIDEO VALUE "RV".
    05  LINE 1 COLUMN 10 HIGHLIGHT VALUE "HI".
    05  LINE 1 COLUMN 13 LOWLIGHT VALUE "LO".
    05  LINE 1 COLUMN 16 VALUE "PL".
    05  G1 UNDERLINE BLINK.
        10  LINE 2 COLUMN 1 VALUE "G1".
        10  LINE 2 COLUMN 4 REVERSE-VIDEO VALUE "G2".
    05  G2 REVERSE-VIDEO.
        10  LINE 3 COLUMN 1 VALUE "R1".
        10  LINE 3 COLUMN 4 VALUE "R2".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
