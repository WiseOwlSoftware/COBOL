*>--- conformance-case
*> id: scr-dump-secure
*> rules: [GR-13.18.50.3-3, GR-13.18.50.3-4, GR-13.18.50.3-2, 2014-GR-13.18.50.2-3, 2014-GR-13.18.50.2-4,
*>     2014-GR-13.18.50.2-2, 2002-GR-13.16.48.2-3, 2002-GR-13.16.48.2-4, 2002-GR-13.16.48.2-2, DOC-A.1-172,
*>     2014-DOC-A.1-153, 2002-DOC-B.1-138]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-secure.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-secure.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.50.3 GR2: "The SECURE clause has an effect only during the execution of an ACCEPT statement
*> referencing the screen item." The DISPLAY of S2, whose item has SECURE and USING, draws the value OPEN of its
*> data item on line 3.
*> §2023:13.18.50.3 GR3: "During the execution of an ACCEPT statement, the cursor will appear at the screen location
*> that corresponds to an input screen item, but any data keyed by the terminal operator will not be displayed."
*> GR4: "It is implementor-defined whether the cursor moves as data is entered into a field for which the SECURE
*> clause is specified"; WiseOwl COBOL's determination (row I10 of docs/rearchitecture/DESIGN-screen-facility.md
*> section 2.14): it moves. The operator keys S3C and the enter key: line 1 shows the literal alone, the cursor
*> stands three columns into the field, at column 8, and the data item holds S3C.
*> A runtime that hides a SECURE item in a DISPLAY too leaves line 3 empty; one that echoes the keys shows S3C on
*> the screen; one that keeps the cursor still reports column 5.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDSECURE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-P PIC X(5) VALUE "?????".
01  WS-U PIC X(4) VALUE "OPEN".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE "PW:".
    05  LINE 1 COLUMN 5 PIC X(5) SECURE TO WS-P.
01  S2.
    05  LINE 3 COLUMN 1 PIC X(4) SECURE USING WS-U.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S2
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-P "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
