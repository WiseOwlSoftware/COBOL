*>--- conformance-case
*> id: scr-dump-erase-eol-and-eos
*> rules: [GR-13.18.21.4-1, GR-13.18.21.4-2, 2014-GR-13.18.21.3-1, 2014-GR-13.18.21.3-2, 2002-GR-13.16.19.3-1,
*>     2002-GR-13.16.19.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-erase-eol-and-eos.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-erase-eol-and-eos.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.21.4 GR1: "The clearing begins at the line and column coordinates specified for the subject of the
*> entry" and continues to the end of the line or to the end of the screen, "before data is transferred to the
*> screen item". The second DISPLAY clears line 1 from column 4 and draws A there; the columns before it stay. The
*> third clears line 3 from column 6 and all of line 4, and draws B. GR2: "The ERASE clause is ignored during all
*> phases of the execution of an ACCEPT screen statement": the ACCEPT of an item with ERASE EOS at line 2 column 3
*> leaves the rest of line 2 and line 3 as they were.
*> A compiler that clears the whole line, clears from column 1, or clears during the ACCEPT draws another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDERASE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 1 COLUMN 1 VALUE "1111111111".
    05  LINE 2 COLUMN 1 VALUE "2222222222".
    05  LINE 3 COLUMN 1 VALUE "3333333333".
    05  LINE 4 COLUMN 1 VALUE "4444444444".
01  R2.
    05  LINE 1 COLUMN 4 ERASE EOL VALUE "A".
01  R3.
    05  LINE 3 COLUMN 6 ERASE EOS VALUE "B".
01  R4.
    05  LINE 2 COLUMN 3 ERASE EOS PIC X(2) TO WS-A.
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
