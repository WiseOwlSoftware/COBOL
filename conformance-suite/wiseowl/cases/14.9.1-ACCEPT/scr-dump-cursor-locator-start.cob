*>--- conformance-case
*> id: scr-dump-cursor-locator-start
*> rules: [GR-14.9.1.4-18, GR-14.9.1.4-23, GR-9.2.4-p4, 2014-GR-14.9.1.3-18, 2014-GR-14.9.1.3-23,
*>    2014-GR-9.2.4-p4, 2002-GR-14.8.1.3-23, 2002-GR-9.2.4-p4, GR-9.2.4-p1, 2014-GR-9.2.4-p1,
*>    2002-GR-9.2.4-p1, GR-9.2.4-p3, 2014-GR-9.2.4-p3, 2002-GR-9.2.4-p3, 2002-GR-14.8.1.3-18]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-cursor-locator-start.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-cursor-locator-start.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR18 b: "the initial cursor position is that represented by the value of the cursor locator at the
*> beginning of the execution of the ACCEPT screen statement. If the cursor locator does not indicate a position
*> within an input field, the cursor shall be positioned as if the CURSOR clause had not been specified." Before the
*> first ACCEPT the locator is 003006, the second position of the second field: the key X goes there, and the
*> locator is 003007 when the enter key ends the statement (GR23). Before the second ACCEPT the locator is 001001,
*> where no input field is: the key Y goes to the start of the first field, line 2 column 3, and the locator ends as
*> 002004.
*> A compiler that ignores the locator keys X into the first field; one that takes 001001 as it is keys Y nowhere.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDCURLOC.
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
    MOVE 003006 TO WS-CUR
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST: A=" WS-A ". B=" WS-B ". CURSOR=" WS-CUR DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE 001001 TO WS-CUR
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND: A=" WS-A ". B=" WS-B ". CURSOR=" WS-CUR DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
