*>--- conformance-case
*> id: scr-dump-without-auto-the-cursor-stays
*> rules: [GR-13.18.3.3-4, 2014-GR-13.18.3.2-4, 2002-GR-13.16.3.2-4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-without-auto-the-cursor-stays.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-without-auto-the-cursor-stays.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.3.3 GR4 moves the cursor to the next input field for a field "whose definition contains this clause";
*> no rule moves it for a field without AUTO. WiseOwl COBOL's determination (row U9 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14): the character replaces the last position and the
*> cursor stays. The operator keys ABC and the enter key into two fields of two positions with no AUTO clause: the
*> first holds AC, the second stays empty, and the cursor is at line 1 column 2. The test
*> scr-dump-auto-moves-the-cursor shows the fields with AUTO.
*> A runtime that moves on at the end of every field gives AB and C.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDNOAUTO.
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
