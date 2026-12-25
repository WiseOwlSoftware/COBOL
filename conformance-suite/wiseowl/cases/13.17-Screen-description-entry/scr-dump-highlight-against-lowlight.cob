*>--- conformance-case
*> id: scr-dump-highlight-against-lowlight
*> rules: [GR-13.17.4-2, GR-13.18.30.3-1, GR-13.18.36.3-1, 2014-GR-13.17.3-2, 2014-GR-13.18.30.2-1,
*>     2014-GR-13.18.36.2-1, 2002-GR-13.15.3-2, 2002-GR-13.16.28.2-1, 2002-GR-13.16.34.2-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-highlight-against-lowlight.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.17.4 GR2: "If the HIGHLIGHT and LOWLIGHT clauses are both specified in the hierarchy of a screen item,
*> the clause that appears at the lowest level of the hierarchy is the one that takes effect." §2023:13.18.30.3 GR1
*> and §2023:13.18.36.3 GR1: the group's clause applies to each elementary item of the group. Under the group with
*> HIGHLIGHT, AA is highlighted and BB, which writes LOWLIGHT, is lowlighted; under the group with LOWLIGHT, CC is
*> lowlighted and DD, which writes HIGHLIGHT, is highlighted.
*> A compiler that lets the group's clause win, or sets both, writes other runs.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDHILO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  GH HIGHLIGHT.
        10  LINE 1 COLUMN 1 VALUE "AA".
        10  LINE 1 COLUMN 4 LOWLIGHT VALUE "BB".
    05  GL LOWLIGHT.
        10  LINE 2 COLUMN 1 VALUE "CC".
        10  LINE 2 COLUMN 4 HIGHLIGHT VALUE "DD".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
