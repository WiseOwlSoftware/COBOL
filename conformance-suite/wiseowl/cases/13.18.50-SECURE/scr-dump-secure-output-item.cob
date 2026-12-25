*>--- conformance-case
*> id: scr-dump-secure-output-item
*> rules: [GR-13.18.50.3-3, 2014-GR-13.18.50.2-3, 2002-GR-13.16.48.2-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-secure-output-item.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-secure-output-item.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.50.3 GR3: "For fields that are both input and output, the contents of the screen location of the
*> screen item prior to the execution of the ACCEPT screen statement remain unchanged and are unchangeable by the
*> terminal operator." The DISPLAY draws four number signs at line 1 column 1. The ACCEPT names a SECURE item with
*> USING at that place: neither its value OLD nor the key N is drawn, and the number signs stay. The key replaces
*> the first character of the item, so the data item receives NLD.
*> A runtime that shows the USING item's value, or echoes the key, changes line 1.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDSECOUT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-P PIC X(4) VALUE "OLD".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 1 COLUMN 1 VALUE "####".
01  S1.
    05  LINE 1 COLUMN 1 PIC X(4) SECURE USING WS-P.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-P "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
