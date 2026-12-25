*>--- conformance-case
*> id: scr-dump-o-function-key-ends-the-accept
*> rules: [GR-9.2.3-2, 2014-GR-9.2.3-2, 2014-GR-9.2.3-L2.2, 2002-GR-9.2.3-2, 2002-GR-9.2.3-L2.2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-o-function-key-ends-the-accept.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-function-key-ends-the-accept.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.2.3: "Successful completion with termination by a function key keystroke": "CRT status = 1xxx. The input
*> statement was successfully executed. Termination was achieved by the operator pressing a function key", and 2xxx
*> when the operator pressed "a context-dependent function key"; against "CRT status = 0000", when termination "was
*> achieved by the operator pressing the enter key". §2023:14.9.1.4 GR22: the transfer occurs after "the operator
*> has pressed a terminator key or a user-defined or context-dependent function key", so the keyed data reaches the
*> data items whichever key ends the statement. The numbers of the keys are the implementor's (§2023:A.1 item 91);
*> WiseOwl COBOL's determination (row I9 of docs/rearchitecture/DESIGN-screen-facility.md section 2.14): F2 gives
*> 1002, Page Down 2002 and Escape 2005. The four ACCEPT statements end by the enter key (after AB, the tab key and
*> C), by F2 (ESC O Q, after Q), by Page Down (ESC [ 6 ~, after R, the tab key and S) and by Escape (ESC at the end
*> of the input, after T).
*> A runtime that gives a function key the status 0000, gives the two classes of key one class of status, or
*> transfers nothing when a function key ends the statement prints other lines.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXFKEND.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4).
01  WS-A PIC X(3).
01  WS-B PIC X(2).
01  WS-I PIC 9 VALUE 0.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
    05  LINE 2 COLUMN 1 PIC X(2) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    PERFORM 4 TIMES
        ADD 1 TO WS-I
        MOVE "????" TO WS-CRT
        MOVE "???" TO WS-A
        MOVE "??" TO WS-B
        ACCEPT S1
        MOVE SPACES TO RESULT-LINE
        STRING WS-I " CRT=" WS-CRT " A=" WS-A ". B=" WS-B "." DELIMITED BY SIZE INTO RESULT-LINE
        DISPLAY RESULT-GAP
        DISPLAY RESULT-LINE
    END-PERFORM
    STOP RUN.
