*>--- conformance-case
*> id: scr-dump-input-item-not-displayed
*> rules: [GR-13.18.56.4-2, GR-14.9.11.4-13, 2014-GR-13.18.56.3-2, 2014-GR-14.9.10.3-13, 2002-GR-13.16.54.3-2,
*>     2002-GR-14.8.10.3-12]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-input-item-not-displayed.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.56.4 GR2: "The TO clause has an effect only during execution of an ACCEPT screen statement
*> referencing the screen item." §2023:14.9.11.4 GR13 transfers data to the items "specified with the FROM, USING,
*> or VALUE clause". The first DISPLAY draws five number signs at line 2 column 3. The second names a record whose
*> item at that place has only TO: the number signs stay, and OUT is drawn on line 3.
*> A compiler that draws the TO item's data item, or spaces, over the number signs draws another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDTOONLY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(5) VALUE "HIDE!".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 2 COLUMN 3 VALUE "#####".
01  R2.
    05  LINE 2 COLUMN 3 PIC X(5) TO WS-A.
    05  LINE 3 COLUMN 3 VALUE "OUT".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    DISPLAY R2
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
