*>--- conformance-case
*> id: scr-dump-o-accept-exception-phrases-and-declarative
*> rules: [GR-14.9.1.4-25, 2014-GR-14.9.1.3-25, 2002-GR-14.8.1.3-25]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-dump-o-accept-exception-phrases-and-declarative.in
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-accept-exception-phrases-and-declarative.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.1.4 GR25: "If the execution of the ACCEPT statement results in an unsuccessful completion, is
*> terminated by a function key stroke, or causes an EC-SCREEN exception condition to exist", then with the ON
*> EXCEPTION phrase "control is transferred to imperative-statement-1"; without it, "if there is no applicable WHEN
*> phrase and there is an applicable declarative, control is transferred to that declarative"; and with neither,
*> when EC-DATA-INCOMPATIBLE does not exist, "control is transferred to the end of the ACCEPT statement and the NOT
*> ON EXCEPTION phrase, if specified, is ignored". Checking for EC-SCREEN is on and a declarative names
*> EC-SCREEN-STARTING-COLUMN. Statements 1 and 2 end by F1: with both phrases ON EXCEPTION runs; with NOT ON
*> EXCEPTION alone nothing runs, since a function key sets no exception condition and no declarative applies.
*> Statements 3 and 4 accept a record with a literal at column 31 of 30, which sets EC-SCREEN-STARTING-COLUMN
*> (§2023:13.18.14.4 GR19), and end by the enter key with the CRT status 0000: with NOT ON EXCEPTION alone the
*> declarative runs and the phrase does not; with both phrases ON EXCEPTION runs and the declarative does not.
*> Statement 5 ends by the enter key with no condition: NOT ON EXCEPTION runs (§2023:14.9.1.4 GR24). The data keyed
*> is transferred in each.
*> A runtime that runs NOT ON EXCEPTION after a function key or beside the declarative, or runs the declarative
*> where ON EXCEPTION is written, prints other lines.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXACCEX.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(2) VALUE "??".
01  WS-W PIC X(3) VALUE "---".
01  WS-D PIC X(3) VALUE "---".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SA.
    05  LINE 1 COLUMN 1 PIC X(2) TO WS-A.
01  SB.
    05  LINE 2 COLUMN 31 VALUE "Z".
    05  LINE 2 COLUMN 1 PIC X(2) TO WS-A.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN-STARTING-COLUMN.
D1-PARA.
    MOVE "DCL" TO WS-D.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    MOVE "---" TO WS-W
    MOVE "---" TO WS-D
    MOVE "??" TO WS-A
    ACCEPT SA
        ON EXCEPTION MOVE "EXC" TO WS-W
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "1 CRT=" WS-CRT " W=" WS-W " D=" WS-D " A=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "---" TO WS-W
    MOVE "---" TO WS-D
    MOVE "??" TO WS-A
    ACCEPT SA
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "2 CRT=" WS-CRT " W=" WS-W " D=" WS-D " A=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "---" TO WS-W
    MOVE "---" TO WS-D
    MOVE "??" TO WS-A
    ACCEPT SB
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "3 CRT=" WS-CRT " W=" WS-W " D=" WS-D " A=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "---" TO WS-W
    MOVE "---" TO WS-D
    MOVE "??" TO WS-A
    ACCEPT SB
        ON EXCEPTION MOVE "EXC" TO WS-W
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "4 CRT=" WS-CRT " W=" WS-W " D=" WS-D " A=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE "---" TO WS-W
    MOVE "---" TO WS-D
    MOVE "??" TO WS-A
    ACCEPT SA
        ON EXCEPTION MOVE "EXC" TO WS-W
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "5 CRT=" WS-CRT " W=" WS-W " D=" WS-D " A=" WS-A "." DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
