*>--- conformance-case
*> id: scr-show-implicit-line-off-the-screen
*> rules: [2002-GR-13.16.33.3-14, 2014-GR-13.18.35.3-14, GR-13.18.35.4-14]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-implicit-line-off-the-screen.in
*> source-format: free
*>---
*> §2002:13.16.33.3 GR14: "If the explicit or implicit line number of a screen item is zero or exceeds the number of
*> lines available for a terminal, the EC-SCREEN-LINE-NUMBER exception condition is set to exist and that screen item
*> does not take part in the execution of the ACCEPT screen or DISPLAY screen statement." The tests
*> 2002-GR-13_16_33_3-14 and scr-show-line-beyond-the-last have a LINE clause in the item itself. Here the items F1, F2
*> and F3 have none: their line number is implicit.
*> F1 and F2 follow an item with the line number WS-L, and "if a previous screen item has been defined, the line of
*> that previous item is assumed" (§2002:13.16.33.3 GR13 b). F3 is in a group whose LINE clause has WS-L. Each
*> statement names the item alone, so no other item can cause the condition. WS-L is 999, a line no terminal has, then
*> 0, then 1.
*> On line 999 and on line 0 the DISPLAY of F1 and the one of F3 are unsuccessful, and FUNCTION EXCEPTION-STATUS gives
*> the name of the condition. On line 1 both are successful. ACCEPT F2 with line 999 and with line 0 has no input item
*> left, so it takes no key, executes its ON EXCEPTION phrase and leaves KEP in the data item; "CRT status = 8000. The
*> ACCEPT screen statement was unsuccessful because no input screen item was located at a valid screen position"
*> (§2002:9.2.3). On line 1 it gets the keys ABC.
*> A compiler that checks the LINE clause of the item alone, or gives an item with no LINE clause line 1, prints OK for
*> line 999 or for line 0 and gives the keys to the first ACCEPT.
*> The later texts have the same rules: §2014:13.18.35.3 GR13 and GR14, §2023:13.18.35.4 GR13 and GR14, §2014:9.2.3,
*> §2023:9.2.3. The standard input holds the keys of the operator; a line end is the enter key.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPIMPLN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-L PIC 9(3) VALUE 999.
01  WS-A PIC X(3) VALUE "KEP".
01  EC-1 PIC X(31) VALUE SPACES.
01  EC-2 PIC X(31) VALUE SPACES.
01  CRT-1 PIC X(4) VALUE "????".
01  CRT-2 PIC X(4) VALUE "????".
01  A-1 PIC X(3) VALUE "???".
01  A-2 PIC X(3) VALUE "???".
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
    05  R5 PIC X(4) VALUE "NONE".
    05  R6 PIC X(4) VALUE "NONE".
    05  R7 PIC X(4) VALUE "NONE".
    05  R8 PIC X(4) VALUE "NONE".
    05  R9 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-L COLUMN 1 VALUE "X".
    05  F1 COLUMN 5 VALUE "Y".
01  S2.
    05  LINE WS-L COLUMN 1 VALUE "X".
    05  F2 COLUMN 5 PIC X(3) TO WS-A.
01  S3.
    05  LINE WS-L.
        10  F3 COLUMN 5 VALUE "Y".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY F1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY F3
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    ACCEPT F2
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-ACCEPT
    MOVE WS-CRT TO CRT-1
    MOVE WS-A TO A-1
    MOVE "????" TO WS-CRT
    MOVE 0 TO WS-L
    DISPLAY F1
        ON EXCEPTION MOVE "EXC" TO R4
        NOT ON EXCEPTION MOVE "OK" TO R4
    END-DISPLAY
    DISPLAY F3
        ON EXCEPTION
            MOVE "EXC" TO R5
            MOVE FUNCTION EXCEPTION-STATUS TO EC-2
        NOT ON EXCEPTION MOVE "OK" TO R5
    END-DISPLAY
    ACCEPT F2
        ON EXCEPTION MOVE "EXC" TO R6
        NOT ON EXCEPTION MOVE "OK" TO R6
    END-ACCEPT
    MOVE WS-CRT TO CRT-2
    MOVE WS-A TO A-2
    MOVE 1 TO WS-L
    DISPLAY F1
        ON EXCEPTION MOVE "EXC" TO R7
        NOT ON EXCEPTION MOVE "OK" TO R7
    END-DISPLAY
    DISPLAY F3
        ON EXCEPTION MOVE "EXC" TO R8
        NOT ON EXCEPTION MOVE "OK" TO R8
    END-DISPLAY
    ACCEPT F2
        ON EXCEPTION MOVE "EXC" TO R9
        NOT ON EXCEPTION MOVE "OK" TO R9
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 999, OF THE PREVIOUS ITEM " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 999, OF THE GROUP " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 999, ACCEPT " R3 CRT-1 " " A-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 0, OF THE PREVIOUS ITEM " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 0, OF THE GROUP " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-2
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 0, ACCEPT " R6 CRT-2 " " A-2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 1, OF THE PREVIOUS ITEM " R7 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 1, OF THE GROUP " R8 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LINE 1, ACCEPT " R9 WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
