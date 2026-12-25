*>--- conformance-case
*> id: accept_screen_order_and_optional_words
*> rules: [FMT-14.9.1.2, 2014-FMT-14.9.1.1, 2002-FMT-14.8.1.1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2023:14.9.1.2 (§2014:14.9.1.1, §2002:14.8.1.1), format 3: AT, NUMBER and ON are optional words; the LINE and the
*> COLUMN phrase stand within choice indicators, so each may stand alone and the two in either order; so do the two
*> exception phrases, each of which may stand alone; END-ACCEPT is optional.
*>   1  LINE without AT and NUMBER, ON EXCEPTION alone, no END-ACCEPT
*>   2  COLUMN before LINE, both exception phrases without ON
*>   3  NOT ON EXCEPTION alone, no END-ACCEPT
*>   4  no exception phrase, no AT, no END-ACCEPT
*> Each record starts at line 99999, which no terminal has, so no input item is on the screen and the statement is
*> unsuccessful (§2023:9.2.3, CRT status 8000) without waiting for the operator. So 1 and 2 execute the statement of
*> ON EXCEPTION and not the other one (§2023:14.9.1.4 GR25 a)), and 3 ignores its NOT ON EXCEPTION phrase (GR25 c)).
*> A compiler that lacks a form does not translate the program; one that takes a phrase for the other prints another
*> line.
IDENTIFICATION DIVISION.
PROGRAM-ID. ASCRORD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC X(3) VALUE "KEP".
01 R1 PIC X(4) VALUE "NONE".
01 R2 PIC X(4) VALUE "NONE".
01 R3 PIC X(4) VALUE "NONE".
01 RESULT-LINE PIC X(60).
01 RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01 S1.
   05 LINE 1 COLUMN 1 PIC X(3) TO F.
PROCEDURE DIVISION.
M-P.
    ACCEPT S1 LINE 99999 ON EXCEPTION MOVE "EXC" TO R1.
    ACCEPT S1 AT COLUMN NUMBER 3 LINE NUMBER 99999
        EXCEPTION MOVE "EXC" TO R2
        NOT EXCEPTION MOVE "OK" TO R2
    END-ACCEPT.
    ACCEPT S1 AT LINE NUMBER 99999 NOT ON EXCEPTION MOVE "OK" TO R3.
    ACCEPT S1 LINE NUMBER 99999.
    MOVE SPACES TO RESULT-LINE.
    STRING "RESULT " R1 " " R2 " " R3 " " F DELIMITED BY SIZE INTO RESULT-LINE.
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
