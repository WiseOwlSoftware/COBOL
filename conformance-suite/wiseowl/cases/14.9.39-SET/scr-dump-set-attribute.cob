*>--- conformance-case
*> id: scr-dump-set-attribute
*> rules: [GR-14.9.39.4-11, 2014-GR-14.9.35.3-11, 2002-GR-14.8.35.3-10]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-set-attribute.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.39.4 GR11: "When the SET statement is executed, the settings of the specified attributes of the screen
*> item referenced by screen-name-1 are turned on or off as specified. The latest settings of the attributes are
*> used when screen-name-1 is referenced in an ACCEPT screen or DISPLAY screen statement." The first DISPLAY shows
*> the entries as written: only SI-C is underlined. Then UNDERLINE is turned on for SI-A, and for the group SG it is
*> turned off and BLINK on: SI-A is underlined, both items of SG blink, and SI-C keeps the UNDERLINE its own entry
*> writes (WiseOwl COBOL's determination, row U2 of docs/rearchitecture/DESIGN-screen-facility.md section 2.14, by
*> §2023:13.17.4 GR1). Then UNDERLINE is turned off for SI-A and for SI-C itself: only the blinking of SG's items is
*> left.
*> A compiler that changes the screen at the SET statement, forgets a setting at the next DISPLAY, or lets the
*> group's OFF remove SI-C's own clause writes other runs.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDSETATR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  SI-A LINE 1 COLUMN 1 VALUE "AA".
    05  SG.
        10  SI-B LINE 2 COLUMN 1 VALUE "BB".
        10  SI-C LINE 2 COLUMN 4 UNDERLINE VALUE "CC".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    SET SI-A ATTRIBUTE UNDERLINE ON
    SET SG ATTRIBUTE UNDERLINE OFF BLINK ON
    DISPLAY S1
    SET SI-A ATTRIBUTE UNDERLINE OFF
    SET SI-C ATTRIBUTE UNDERLINE OFF
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
