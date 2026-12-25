*>--- conformance-case
*> id: scr-dump-arrow-keys-between-fields
*> rules: [GR-9.2.4-p5, GR-9.2.6-p1, DOC-A.1-45, 2014-GR-9.2.4-p5, 2014-GR-9.2.6-p1, 2014-DOC-A.1-42,
*>     2002-GR-9.2.4-p5, 2002-GR-9.2.6-p1, 2002-DOC-B.1-37]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-arrow-keys-between-fields.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-arrow-keys-between-fields.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.2.6: "The operator is able to move the cursor between the screen items using context-dependent cursor
*> positioning keys"; which keys is the implementor's (§2023:A.1 item 45). WiseOwl COBOL's keys (row I8 of
*> docs/rearchitecture/DESIGN-screen-facility.md sections 2.14 and 4.4): the right arrow (ESC [ C) at the last
*> position of a field goes to the first position of the next input field, the left arrow (ESC [ D) at the first
*> position to the last position of the previous one, the down arrow (ESC [ B) to the next input field and the up
*> arrow (ESC [ A) and Shift+Tab (ESC [ Z) to the previous one, from the first field to the last. The operator keys
*> A, right, B (second field), left twice (the last position of the first field), C (AC), down and up (the first
*> position of the first field), D (DC), Shift+Tab (the second field), E (over B) and the enter key.
*> A runtime with another key table leaves other characters in the fields.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDARROWS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE "??".
01  WS-B PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) TO WS-A.
    05  LINE 2 COLUMN 1 PIC X(2) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A ". B=" WS-B "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
