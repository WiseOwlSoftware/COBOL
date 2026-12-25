*>--- conformance-case
*> id: scr-dump-o-secure-on-a-group
*> rules: [GR-13.18.50.3-1, 2014-GR-13.18.50.2-1, 2002-GR-13.16.48.2-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-secure-on-a-group.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-secure-on-a-group.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.50.3 GR1: "If a SECURE clause is specified at the group level, it applies to each elementary input
*> screen item in that group." The group holds a literal and two input items, and a third input item stands outside
*> it. The operator keys ab, the tab key, cd, the tab key, ef and the enter key. The literal, which is no input
*> item, is shown; nothing of ab and cd is shown (GR3: "any data keyed by the terminal operator will not be
*> displayed"); ef is shown. The three data items receive what was keyed.
*> A compiler that does not pass the group's clause to its items shows ab and cd; one that passes it to the literal
*> hides ID:, and one that passes it beyond the group hides ef.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXSECGR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  WS-C PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  G1 SECURE.
        10  LINE 1 COLUMN 1 VALUE "ID:".
        10  LINE 1 COLUMN 5 PIC X(3) TO WS-A.
        10  LINE 2 COLUMN 5 PIC X(3) TO WS-B.
    05  LINE 3 COLUMN 5 PIC X(3) TO WS-C.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "A=" WS-A ". B=" WS-B ". C=" WS-C "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
