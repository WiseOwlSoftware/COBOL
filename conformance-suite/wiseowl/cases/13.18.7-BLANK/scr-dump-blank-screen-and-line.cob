*>--- conformance-case
*> id: scr-dump-blank-screen-and-line
*> rules: [GR-13.18.7.3-1, GR-13.18.7.3-2, GR-13.18.7.3-5, 2014-GR-13.18.7.2-1, 2014-GR-13.18.7.2-2,
*>     2014-GR-13.18.7.2-5, 2002-GR-13.16.7.2-1, 2002-GR-13.16.7.2-2, 2002-GR-13.16.7.2-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-blank-screen-and-line.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-blank-screen-and-line.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.7.3 GR1: with BLANK LINE "the entire line specified for the screen item that is the subject of the
*> entry, columns 1 through the end of the line, is cleared during the execution of a DISPLAY screen statement
*> before data is transferred to the screen item": the second DISPLAY leaves NEW alone on line 2, with lines 1 and 3
*> as they were. GR2: with BLANK SCREEN "the screen is cleared": the third DISPLAY leaves END alone. GR5: "The BLANK
*> clause is ignored during all phases of the execution of an ACCEPT screen statement": the ACCEPT of a record with
*> BLANK SCREEN and BLANK LINE on END's line leaves END on the screen.
*> A compiler that clears from the item's column only, clears after drawing, or clears during the ACCEPT draws
*> another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDBLANK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 1 COLUMN 1 VALUE "ONE-ONE-ONE".
    05  LINE 2 COLUMN 1 VALUE "TWO-TWO-TWO".
    05  LINE 3 COLUMN 1 VALUE "THREE-THREE".
01  R2.
    05  LINE 2 COLUMN 5 BLANK LINE VALUE "NEW".
01  R3 BLANK SCREEN.
    05  LINE 3 COLUMN 2 VALUE "END".
01  R4 BLANK SCREEN.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
    05  LINE 3 COLUMN 8 BLANK LINE PIC X(2) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    DISPLAY R2
    DISPLAY R3
    ACCEPT R4
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
