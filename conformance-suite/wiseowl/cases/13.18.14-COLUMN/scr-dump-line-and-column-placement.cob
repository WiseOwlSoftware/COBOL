*>--- conformance-case
*> id: scr-dump-line-and-column-placement
*> rules: [GR-13.18.14.4-14, GR-13.18.14.4-15, GR-13.18.14.4-16, GR-13.18.14.4-17, GR-13.18.35.4-11, GR-13.18.35.4-12,
*>     GR-13.18.35.4-13, 2014-GR-13.18.14.3-14, 2014-GR-13.18.14.3-15, 2014-GR-13.18.14.3-16, 2014-GR-13.18.14.3-17,
*>     2014-GR-13.18.35.3-11, 2014-GR-13.18.35.3-12, 2014-GR-13.18.35.3-13, 2002-GR-13.16.14.3-14,
*>     2002-GR-13.16.14.3-15, 2002-GR-13.16.14.3-16, 2002-GR-13.16.14.3-17, 2002-GR-13.16.33.3-11,
*>     2002-GR-13.16.33.3-12, 2002-GR-13.16.33.3-13]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-line-and-column-placement.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.14.4 GR14 to GR17 and §2023:13.18.35.4 GR11 to GR13, on the implementor's screen. GR17: with neither
*> clause the first item is at line 1 column 1 (AB) and the next on "the line of that previous item and COLUMN PLUS
*> 1" (CD at column 3). GR16: "A setting of COLUMN 1 is assumed for screen descriptions that specify the LINE clause
*> but omit the COLUMN clause" (EF at line 3 column 1). GR13 b and GR14: COLUMN 10 alone keeps line 3 (GH). GR15:
*> "if COLUMN PLUS 1 is specified, the screen item starts immediately following the preceding screen item", so PLUS
*> 3 after an item ending in column 11 is column 14 (IJ). §2023:13.18.35.4 GR12: LINE PLUS 2 after an item on line 3
*> is line 5 (KL at column 5). COLUMN MINUS 4 from the end of KL, column 6, is column 2 (MN).
*> A compiler that counts PLUS or MINUS from the start of the preceding item, or takes COLUMN 1 for an item with
*> neither clause, draws another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDPLACE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  VALUE "AB".
    05  VALUE "CD".
    05  LINE 3 VALUE "EF".
    05  COLUMN 10 VALUE "GH".
    05  COLUMN PLUS 3 VALUE "IJ".
    05  LINE PLUS 2 COLUMN 5 VALUE "KL".
    05  COLUMN MINUS 4 VALUE "MN".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
