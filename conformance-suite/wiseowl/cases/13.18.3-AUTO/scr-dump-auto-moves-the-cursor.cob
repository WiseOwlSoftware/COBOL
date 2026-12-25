*>--- conformance-case
*> id: scr-dump-auto-moves-the-cursor
*> rules: [GR-13.18.3.3-1, GR-13.18.3.3-3, GR-13.18.3.3-4, GR-14.9.1.4-23, 2014-GR-13.18.3.2-1, 2014-GR-13.18.3.2-3,
*>     2014-GR-13.18.3.2-4, 2014-GR-14.9.1.3-23, 2002-GR-13.16.3.2-1, 2002-GR-13.16.3.2-3, 2002-GR-13.16.3.2-4,
*>     2002-GR-14.8.1.3-23]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-auto-moves-the-cursor.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-auto-moves-the-cursor.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.3.3 GR4: "The AUTO clause causes the cursor to be automatically moved to the next input field
*> declared for the screen item when the last character of the input field whose definition contains this clause has
*> data entered into it." GR1: the group's clause applies to each input item. The operator keys ABCD and the enter
*> key: ABC fills the first field, the cursor moves to the second, D goes there, and the cursor is at line 2 column
*> 2 when the statement ends (§2023:14.9.1.4 GR23: 002002).
*> A runtime without the move puts D over C, or loses it, and reports the cursor in the first field.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDAUTO.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A ". B=" WS-B ". CURSOR=" WS-CUR DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
