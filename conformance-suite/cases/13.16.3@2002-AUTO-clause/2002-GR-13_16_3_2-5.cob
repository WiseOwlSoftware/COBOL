*>--- conformance-case
*> id: 2002-GR-13_16_3_2-5
*> rules: [2002-GR-13.16.3.2-5, 2002-GR-9.2.3-L2.1, 2014-GR-13.18.3.2-5, GR-13.18.3.3-5, 2014-GR-9.2.3-L2.1,
*>    GR-9.2.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_3_2-5.in
*> source-format: free
*>---
*> §2002:13.16.3.2 GR5: "When the AUTO clause is specified for an input field that has no logical next field during
*> input, then when that field is available for input during an ACCEPT screen statement and data is entered into the
*> last character of the screen item, successful completion with normal termination of the ACCEPT statement results."
*> §2002:9.2.3 GRL2.1: "Termination was achieved by the operator pressing the enter key or entering data into the last
*> character of a screen item for which the AUTO clause is specified and for which no logical next field exists." The
*> first ACCEPT ends at C with no enter key, the CRT status is 0000 and the NOT ON EXCEPTION phrase is executed. The
*> second has two input fields with AUTO: I, the last character of the first, moves the cursor to the next field, and
*> L, the last character of the second, ends the ACCEPT with the same status. The third one, without AUTO, ends by the
*> enter key, with the same status. A compiler that waits for the enter key in the first ACCEPT puts D, E and F into
*> the wrong items; one that ends the second at I leaves its second field empty. The standard input holds the keys of
*> the operator; a line end is the enter key.
*> The later texts have the same rules: §2014:13.18.3.2 GR5, §2023:13.18.3.3 GR5, §2014:9.2.3 L2.1, §2023:9.2.3 GR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. AUTOEND.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-CRT-1 PIC X(4) VALUE "????".
01  WS-A PIC X(3) VALUE "???".
01  WS-CRT-3 PIC X(4) VALUE "????".
01  WS-C PIC X(3) VALUE "???".
01  WS-D PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A AUTO.
01  S2.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-B.
01  S3.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-C AUTO.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-D AUTO.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE WS-CRT TO WS-CRT-1
    MOVE "????" TO WS-CRT
    ACCEPT S3
        ON EXCEPTION MOVE "EXC" TO R3
        NOT ON EXCEPTION MOVE "OK" TO R3
    END-ACCEPT
    MOVE WS-CRT TO WS-CRT-3
    MOVE "????" TO WS-CRT
    ACCEPT S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "LAST CHARACTER=" WS-A " CRT " WS-CRT-1 " " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "LAST OF TWO FIELDS=" WS-C " " WS-D " CRT " WS-CRT-3 " " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ENTER KEY=" WS-B " CRT " WS-CRT " " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
