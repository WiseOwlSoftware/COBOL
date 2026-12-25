*>--- conformance-case
*> id: scr-dump-r-bell-of-a-group
*> rules: [GR-13.18.6.3-2, GR-13.18.6.3-1, 2014-GR-13.18.6.2-2, 2014-GR-13.18.6.2-1, 2002-GR-13.16.6.2-2,
*>     2002-GR-13.16.6.2-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-r-bell-of-a-group.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x20}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.6.3 GR2: "A BELL clause specified at the group level applies to each elementary screen item in that
*> group." The group G1 writes BELL; its items G1-A and G1-B write none, and PLAIN-ITEM stands outside the group.
*> The DISPLAY of G1-B alone sounds the audio tone, because the group's clause applies to it. The DISPLAY of
*> PLAIN-ITEM sounds none. The DISPLAY of the record processes both items of the group and sounds one tone:
*> §2023:13.18.6.3 GR1 has "The audio tone sounds once at the start of the execution of the DISPLAY screen statement
*> regardless of how many entries specify the clause."
*> A runtime that looks for the clause in the elementary entry alone counts no tone in the first heading and none in
*> the third; one that gives the clause to the whole record counts one in the second.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading of a dump ends with the count of
*> the audio tones the terminal was asked for since the dump before (bell N), when there were any. BELL is a sound
*> and no rendition of the characters, so an item that has it has no run. After a DISPLAY screen statement the
*> cursor stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDRBELLG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  G1 BELL.
        10  G1-A LINE 1 COLUMN 1 VALUE "AB".
        10  G1-B LINE 1 COLUMN 4 VALUE "CD".
    05  PLAIN-ITEM LINE 2 COLUMN 1 VALUE "EF".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY G1-B
    DISPLAY PLAIN-ITEM
    DISPLAY R1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
