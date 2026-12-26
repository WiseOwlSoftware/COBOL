*>--- conformance-case
*> id: scr-dump-record-position
*> rules: [GR-14.9.11.4-14, GR-14.9.11.4-15, GR-14.9.11.4-16, GR-14.9.1.4-15, 2014-GR-14.9.10.3-14,
*>    2014-GR-14.9.1.3-15, 2002-GR-14.8.10.3-13, 2002-GR-14.8.1.3-15, GR-9.2.4-p2, 2014-GR-9.2.4-p2,
*>    2002-GR-9.2.4-p2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-record-position.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-record-position.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.11.4 GR14: "Each subordinate elementary screen item is located relative to the start of the containing
*> screen record"; GR15 and GR16: without the LINE phrase the record starts on line 1, without the COLUMN phrase in
*> column 1. §2023:14.9.1.4 GR15 says of ACCEPT what GR14 says of DISPLAY. The record R1 is drawn at 1,1, then at
*> line 3 column 10 (AB at 3,10 and CD one line down, two columns right), then at line 5 with no COLUMN phrase (AB
*> at 5,1). The ACCEPT of R2 at line 2 column 20 puts its literal at 2,20 and its field at 2,22, where the operator
*> keys QR.
*> A compiler that ignores a phrase, or adds the phrase's number without counting line 1 and column 1 as the start,
*> draws another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDRECPOS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 1 COLUMN 1 VALUE "AB".
    05  LINE 2 COLUMN 3 VALUE "CD".
01  R2.
    05  LINE 1 COLUMN 1 VALUE "N:".
    05  LINE 1 COLUMN 3 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    DISPLAY R1 AT LINE 3 COLUMN 10
    DISPLAY R1 AT LINE 5
    ACCEPT R2 AT LINE 2 COLUMN 20
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
