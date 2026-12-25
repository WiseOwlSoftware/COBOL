*>--- conformance-case
*> id: scr-dump-national-item-columns
*> rules: [GR-9.2.1-p1, DOC-A.1-199, 2014-DOC-A.1-181, 2002-DOC-B.1-164]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-national-item-columns.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.2.1: "There is a fixed correspondence, specified by the implementor, between a column and a character in
*> the computer's national coded character set." WiseOwl COBOL's determination (row I11 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14): one character position of a screen item is one
*> column, for usage national as for usage display. The national item of two positions is at columns 1 and 2, and
*> the item that follows it by the default COLUMN PLUS 1 (§2023:13.18.14.4 GR17) is at column 3.
*> A runtime that counts two columns for a wide character puts X at column 5.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDNATCOL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 USAGE NATIONAL VALUE N"日本".
    05  VALUE "X".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
