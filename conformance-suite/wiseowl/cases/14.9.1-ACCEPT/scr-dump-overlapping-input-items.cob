*>--- conformance-case
*> id: scr-dump-overlapping-input-items
*> rules: [GR-14.9.1.4-22, GR-14.9.1.4-25, DOC-A.1-3, 2014-DOC-A.1-3, 2002-DOC-B.1-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-overlapping-input-items.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-overlapping-input-items.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR22: "If two or more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP
*> exception condition is set to exist and the result of the transfer of data from the elementary screen items is
*> defined by the implementor." WiseOwl COBOL's determination (row I1 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14): each field keeps its own content, every input field
*> is transferred in the order of the entries, and the screen shows the later field over the earlier. The fields
*> share columns 3 and 4 of line 1. The operator keys ABCD, the tab key, WXYZ and the enter key: WS-A receives ABCD,
*> WS-B receives WXYZ, and line 1 shows ABWXYZ. Checking for EC-SCREEN is enabled, so the condition exists and ON
*> EXCEPTION runs (GR25), with the CRT status of the enter key.
*> A runtime with one buffer for the screen transfers ABWX; one that sets no condition prints NOT.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SDINOVER.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(4) VALUE "????".
01  WS-B PIC X(4) VALUE "????".
01  WS-W PIC X(3) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(4) TO WS-A.
    05  LINE 1 COLUMN 3 PIC X(4) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO WS-W
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "CRT=" WS-CRT " " WS-W " A=" WS-A " B=" WS-B DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
