*>--- conformance-case
*> id: scr-dump-cursor-keys
*> rules: [GR-9.2.4-p5, GR-9.2.6-p1, GR-9.2.5-p2, GR-9.2.5-p3, GR-14.9.1.4-23, GR-14.9.1.4-18, DOC-A.1-45,
*>     2014-GR-9.2.4-p5, 2014-GR-9.2.6-p1, 2014-GR-9.2.5-p2, 2014-GR-9.2.5-p3, 2014-GR-14.9.1.3-23,
*>     2014-GR-14.9.1.3-18, 2014-DOC-A.1-42, 2002-GR-9.2.4-p5, 2002-GR-9.2.6-p1, 2002-GR-9.2.5-p2, 2002-GR-9.2.5-p3,
*>     2002-GR-14.8.1.3-23, 2002-DOC-B.1-37]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-cursor-keys.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-cursor-keys.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.2.4: "the operator may move the cursor to elementary screen items whose specification includes a TO or
*> USING clause", and which keys do so is the implementor's (§2023:A.1 item 45). WiseOwl COBOL's keys (row I8 of
*> docs/rearchitecture/DESIGN-screen-facility.md sections 2.14 and 4.4), as a redirected standard input carries
*> them: the left arrow (ESC [ D) one position back, the tab key to the first position of the next input field, Home
*> (ESC [ H) to the first position of the field, End (ESC [ F) after its last character that is not a space. A key
*> replaces the character at the cursor. The operator keys ABC, goes left twice and keys X (AXC), tabs to the second
*> field and keys PQ, goes Home and keys Z (ZQ), goes to the End, column 7 of line 3, and presses the enter key.
*> §2023:14.9.1.4 GR23: the cursor locator "shall be updated to give the line and column position of the cursor when
*> the ACCEPT terminates", three digits each (§2023:9.2.5): 003007. Its initial 000000 is no position of an input
*> field, so the cursor starts in the first field (GR18 b).
*> A runtime with another key table, or one that stores no locator, shows other fields or another locator.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDCURKEY.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-A PIC X(4) VALUE "????".
01  WS-B PIC X(4) VALUE "????".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 PIC X(4) TO WS-A.
    05  LINE 3 COLUMN 5 PIC X(4) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A ". B=" WS-B ". CURSOR=" WS-CUR DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
