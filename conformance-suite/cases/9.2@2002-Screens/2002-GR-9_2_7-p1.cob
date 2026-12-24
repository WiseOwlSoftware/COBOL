*>--- conformance-case
*> id: 2002-GR-9_2_7-p1
*> rules: [2002-GR-9.2.7-p1, 2014-GR-9.2.7-p1, GR-9.2.7-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-9_2_7-p1.in
*> source-format: free
*>---
*> §2002:9.2.7 p1: "Color is one of the attributes that may be specified for screen items." A group, an item that
*> shows a literal and an input item have colors, by integer and by identifier. The DISPLAY and the ACCEPT are
*> successful whatever colors the terminal has, and the input item gets ABC. Fails if a color clause is refused, or
*> if the DISPLAY or the ACCEPT is unsuccessful because of a color. The rendition of the color, and what a monochrome
*> terminal shows for it, is not tested: it depends on the terminal (§2002:B.3 item 2). The standard input holds the
*> keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:9.2.7 p1, §2023:9.2.7 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. COLORSPEC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  FG PIC 9 VALUE 7.
01  BG PIC 9 VALUE 1.
01  WS-A PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 FOREGROUND-COLOR 7 BACKGROUND-COLOR 1.
    05  LINE 1 COLUMN 1 VALUE "HI" FOREGROUND-COLOR IS FG.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-A BACKGROUND-COLOR IS BG.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY " R1 " ACCEPT " R2 " " WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
