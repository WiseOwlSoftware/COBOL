*>--- conformance-case
*> id: scr-dump-input-ends-9001
*> rules: [GR-9.2.3-4, GR-14.9.1.4-25, DOC-A.1-41, 2014-DOC-A.1-38, 2002-DOC-B.1-36, 2014-GR-9.2.3-4, 2002-GR-9.2.3-4,
*>     2014-GR-9.2.3-L2.4, 2002-GR-9.2.3-L2.4]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-dump-input-ends-9001.in
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.2.3: "CRT status = 9xxx. An implementor-defined condition exists. The numeric value xxx is defined by the
*> implementor." WiseOwl COBOL's determination (row I7 of docs/rearchitecture/DESIGN-screen-facility.md section
*> 2.14): 9001 when the ACCEPT had no keyboard or its input ended before a terminator. The standard input holds AB
*> and no line end, so no enter key ever comes. §2023:14.9.1.4 GR25: an ACCEPT that "results in an unsuccessful
*> completion" transfers control to the ON EXCEPTION phrase.
*> A runtime that waits, takes the end of the input as the enter key (0000, NOT), or reports 8001 prints another
*> line.
IDENTIFICATION DIVISION.
PROGRAM-ID. SDEOF.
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
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO WS-W
        NOT ON EXCEPTION MOVE "NOT" TO WS-W
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "CRT=" WS-CRT " " WS-W DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
