*>--- conformance-case
*> id: scr-dump-o-blink-in-accept-and-display
*> rules: [GR-13.18.9.3-2, 2014-GR-13.18.9.2-2, 2002-GR-13.16.9.2-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-blink-in-accept-and-display.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-blink-in-accept-and-display.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.9.3 GR2: "When the BLINK clause is specified, the characters that constitute the screen item will
*> blink when the screen item is referenced in an ACCEPT screen statement or a DISPLAY screen statement." The record
*> has a literal and an input field with the clause and an input field without it. The DISPLAY shows the literal
*> blinking; the input fields are not shown by a DISPLAY (§2023:13.18.56.4 GR2). The ACCEPT shows the literal and
*> the three positions of the first field blinking, the two the operator keyed and the one left empty, and the
*> second field with no attribute.
*> A runtime that gives the attribute in DISPLAY alone, to the keyed characters alone, or to every field of the
*> record writes other runs.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXBLINK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 BLINK VALUE "LIT".
    05  LINE 2 COLUMN 1 BLINK PIC X(3) TO WS-A.
    05  LINE 3 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A ". B=" WS-B "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
