*>--- conformance-case
*> id: scr-dump-o-cursor-locator-counts-from-the-screen
*> rules: [GR-9.2.5-p1, GR-12.3.7.4-15, 2014-GR-9.2.5-p1, 2014-GR-12.3.6.3-15, 2002-GR-9.2.5-p1,
*>     2002-GR-12.2.6.3-15]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-cursor-locator-counts-from-the-screen.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-cursor-locator-counts-from-the-screen.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.2.5: the cursor locator indicates "the position of the visible cursor on the display screen when the
*> keyboard becomes synchronously enabled during execution of an ACCEPT screen statement. The position is relative
*> to the top left hand corner of the screen." §2023:12.3.7.4 GR15: "The content of the data item referenced by
*> data-name-1 specifies the position of the cursor at the beginning of the execution of an ACCEPT screen statement.
*> This content shall be updated by the execution of a successful ACCEPT screen statement to indicate the position
*> of the visible cursor upon termination." The ACCEPT places its record at line 3 column 11, so the two fields
*> stand at 3,11 and 4,11 of the screen. With the locator at line 4 column 12, the second position of the second
*> field on the screen, the key X goes there and the locator ends as line 4 column 13. With the locator at line 2
*> column 1, which is the second field's place in the record and no input field on the screen, the cursor starts in
*> the first field (§2023:14.9.1.4 GR18 b): Y goes to 3,11 and the locator ends as line 3 column 12. The locator is
*> the group of two three-digit items §2023:12.3.7.3 SR29 allows.
*> A runtime that counts the locator from the start of the screen record keys X into the first field and Y into the
*> second, and reports the positions less the record's start.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXCURSC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR.
    05  WS-CUR-L PIC 9(3) VALUE 0.
    05  WS-CUR-C PIC 9(3) VALUE 0.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE 4 TO WS-CUR-L
    MOVE 12 TO WS-CUR-C
    ACCEPT S1 AT LINE 3 COLUMN 11
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST: A=" WS-A ". B=" WS-B ". LINE=" WS-CUR-L " COLUMN=" WS-CUR-C DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE 2 TO WS-CUR-L
    MOVE 1 TO WS-CUR-C
    ACCEPT S1 AT LINE 3 COLUMN 11
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND: A=" WS-A ". B=" WS-B ". LINE=" WS-CUR-L " COLUMN=" WS-CUR-C DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
