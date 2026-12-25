*>--- conformance-case
*> id: scr-dump-function-keys
*> rules: [GR-9.2.2-p1, GR-9.2.3-2, GR-14.9.1.4-25, DOC-A.1-91, 2014-GR-9.2.2-p1, 2014-DOC-A.1-84, 2002-GR-9.2.2-p1,
*>     2002-DOC-B.1-70, 2014-GR-9.2.3-2, 2002-GR-9.2.3-2, 2014-GR-9.2.3-L2.2, 2002-GR-9.2.3-L2.2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-function-keys.in
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.2.2: "A function key has a function key number associated with it that is returned to the run unit when
*> it is pressed." §2023:9.2.3: CRT status 1xxx, "The number of the function key that was pressed is given by the
*> numeric value of xxx", and 2xxx for a context-dependent function key. Which keys exist and their numbers are the
*> implementor's (§2023:A.1 item 91). WiseOwl COBOL's determination (row I9 of
*> docs/rearchitecture/DESIGN-screen-facility.md section 2.14): F1 to F24 give 1001 to 1024, Page Up 2001, Page Down
*> 2002 and Escape 2005. §2023:14.9.1.4 GR25: an ACCEPT that "is terminated by a function key stroke" transfers
*> control to the ON EXCEPTION phrase. The standard input holds the 27 keys as the xterm and VT220 sequences of the
*> design's section 5.4: ESC O P to ESC O S for F1 to F4, ESC [ n ~ with n 15, 17 to 21, 23 to 26, 28, 29 and 31 to
*> 34 for F5 to F20, ESC [ n ; 2 ~ with n 20, 21, 23 and 24 (the shifted F9 to F12) for F21 to F24, ESC [ 5 ~ and
*> ESC [ 6 ~ for Page Up and Page Down, and ESC at the end of the input for Escape.
*> A runtime with other numbers, or one that takes a function key as normal termination, prints other lines.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDFKEYS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(3) VALUE SPACES.
01  WS-W PIC X(3) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    PERFORM 27 TIMES
        MOVE "????" TO WS-CRT
        ACCEPT S1
            ON EXCEPTION MOVE "EXC" TO WS-W
            NOT ON EXCEPTION MOVE "NOT" TO WS-W
        END-ACCEPT
        MOVE SPACES TO RESULT-LINE
        STRING "CRT=" WS-CRT " " WS-W DELIMITED BY SIZE INTO RESULT-LINE
        DISPLAY RESULT-GAP
        DISPLAY RESULT-LINE
    END-PERFORM
    STOP RUN.
