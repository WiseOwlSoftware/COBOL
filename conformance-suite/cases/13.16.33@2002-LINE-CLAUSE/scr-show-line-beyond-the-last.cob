*>--- conformance-case
*> id: scr-show-line-beyond-the-last
*> rules: [2002-GR-13.16.33.3-14, 2014-GR-13.18.35.3-14, GR-13.18.35.4-14, 2002-GR-14.5.12.1.5-T14.96,
*>    2014-GR-14.6.12.1.5-T14.107, GR-14.6.13.1.6-T13.132]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-line-beyond-the-last.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.33.3 GR14: "If the explicit or implicit line number of a screen item is zero or exceeds the number of
*> lines available for a terminal, the EC-SCREEN-LINE-NUMBER exception condition is set to exist and that screen item
*> does not take part in the execution of the ACCEPT screen or DISPLAY screen statement." The second case of the rule:
*> line 999, which no terminal has. The checking of the exception is on.
*> The DISPLAY of an item on line 999 is unsuccessful and FUNCTION EXCEPTION-STATUS gives the name of the condition.
*> The ACCEPT names a record with an input item on line 999 and one on line 1: the first does not take part, so WS-A
*> keeps KEP, and the second takes the keys ABC, which go to positions that hold spaces; the condition exists, so the
*> ON EXCEPTION phrase is executed (§2002:14.8.1.3 GR25: "or causes an EC-SCREEN exception condition to exist"). A
*> compiler that places the item on the last line, or leaves the whole record out, gives WS-A the keys or leaves WS-B
*> as it was.
*> §2002:14.5.12.1.5 Table 14 row 96: "EC-SCREEN-LINE-NUMBER | NF | Screen item line number exceeds terminal size". The
*> condition is not fatal: the third statement, a DISPLAY with no ON EXCEPTION phrase in a program with no declarative,
*> is followed by the next statement, and the last result line is written.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule and row: §2014:13.18.35.3 GR14, §2023:13.18.35.4 GR14, §2014:14.6.12.1.5 Table 14
*> row 107, §2023:14.6.13.1.6 Table 13 row 132.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWLN999.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE "KEP".
01  WS-B PIC X(3) VALUE "???".
01  WS-C PIC X(3) VALUE "OUT".
01  EC-1 PIC X(31) VALUE SPACES.
01  EC-2 PIC X(31) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 999 COLUMN 1 PIC X(3) FROM WS-C.
01  S2.
    05  LINE 999 COLUMN 1 PIC X(3) TO WS-A.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-B.
01  S3.
    05  LINE 999 COLUMN 1 VALUE "X".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    ACCEPT S2
        ON EXCEPTION
            MOVE "EXC" TO R2
            MOVE FUNCTION EXCEPTION-STATUS TO EC-2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    DISPLAY S3 END-DISPLAY
    MOVE "ON" TO R3
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY LINE 999 " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT LINE 999 " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-2
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM ON LINE 999=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM ON LINE 1=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER THE THIRD STATEMENT " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
