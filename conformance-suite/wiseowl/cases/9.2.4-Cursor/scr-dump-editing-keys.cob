*>--- conformance-case
*> id: scr-dump-editing-keys
*> rules: [GR-9.2.4-p5, DOC-A.1-45, 2014-GR-9.2.4-p5, 2014-DOC-A.1-42, 2002-GR-9.2.4-p5, 2002-DOC-B.1-37]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-editing-keys.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-editing-keys.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.2.4: "Depending on the screen description entry for the item, the operator may move the cursor to
*> characters within the displayed item"; the keys are the implementor's (§2023:A.1 item 45). WiseOwl COBOL's keys
*> (row I8 of docs/rearchitecture/DESIGN-screen-facility.md sections 2.14 and 4.4), as a redirected standard input
*> carries them: Backspace (08) removes the character before the cursor, Insert (ESC [ 2 ~) changes between
*> replacing and inserting, Delete (ESC [ 3 ~) removes the character at the cursor; the rest of the field moves left
*> and a space enters at the right. The operator keys ABC and Backspace (AB), goes Home, presses Insert and keys X
*> (XAB, the cursor after X), presses Delete (XB) and the enter key.
*> A runtime with another key table leaves other characters in the field.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDEDKEYS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(4) VALUE "????".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(4) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
