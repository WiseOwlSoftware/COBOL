*>--- conformance-case
*> id: scr-dump-group-line-and-column
*> rules: [GR-13.18.35.4-10, GR-13.18.14.4-13, GR-13.18.14.4-16, GR-13.18.14.4-17, 2014-GR-13.18.35.3-10,
*>     2014-GR-13.18.14.3-16, 2014-GR-13.18.14.3-17, 2002-GR-13.16.33.3-10, 2002-GR-13.16.14.3-16,
*>     2002-GR-13.16.14.3-17]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-group-line-and-column.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.35.4 GR10: "The LINE clause, in conjunction with the COLUMN clause, establishes the starting
*> coordinates for a screen item within a screen record." The text has no rule for the clause of a group; WiseOwl
*> COBOL's determination (row U1 of docs/rearchitecture/DESIGN-screen-facility.md section 2.14): the group's clauses
*> set the position once, where the group begins. The first item, with neither clause, starts there (AAA at 2,4) and
*> the next follows it (§2023:13.18.14.4 GR17: BBB at 2,7). An item's own COLUMN 20 is absolute (CC at 2,20). An
*> item's own LINE 4 with no COLUMN clause is at column 1 (§2023:13.18.14.4 GR16: DD at 4,1), not at the group's
*> column, and EE follows it.
*> A compiler that gives every item of the group the group's column, or adds the group's column to an item's own,
*> draws another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDGRPPOS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  G1 LINE 2 COLUMN 4.
        10  VALUE "AAA".
        10  VALUE "BBB".
        10  COLUMN 20 VALUE "CC".
        10  LINE 4 VALUE "DD".
        10  VALUE "EE".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
