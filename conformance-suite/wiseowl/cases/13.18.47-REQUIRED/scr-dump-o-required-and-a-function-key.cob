*>--- conformance-case
*> id: scr-dump-o-required-and-a-function-key
*> rules: [GR-13.18.47.3-5, 2014-GR-13.18.47.2-5, 2002-GR-13.16.45.2-5]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-required-and-a-function-key.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-required-and-a-function-key.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.47.3 GR5: "The REQUIRED clause is not effective if a function key is used to terminate the execution
*> of the ACCEPT statement." The field is empty, so the clause refuses the enter key (GR3: it rejects "the
*> terminator keystroke" until an alphanumeric item "contains at least one non-space character"); F3 (ESC O R) then
*> ends the first ACCEPT with the field still empty. Page Down (ESC [ 6 ~), a context-dependent function key, ends
*> the second at once. The CRT status is 1003 and 2002 (row I9 of docs/rearchitecture/DESIGN-screen-facility.md
*> section 2.14) and the data item receives spaces.
*> A runtime that applies the clause to a function key never ends the first ACCEPT; one that takes the enter key
*> ends it with the status 0000 and gives F3 to the second.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. The heading says `, bell N` when N audio
*> tones were asked for since the dump before: one for each refused key (the design's row I3).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXREQFK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) REQUIRED TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "1 CRT=" WS-CRT " A=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "???" TO WS-A
    ACCEPT S1
    MOVE SPACES TO RESULT-LINE
    STRING "2 CRT=" WS-CRT " A=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
