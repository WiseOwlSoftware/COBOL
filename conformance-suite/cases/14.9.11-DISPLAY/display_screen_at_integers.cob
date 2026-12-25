*>--- conformance-case
*> id: display_screen_at_integers
*> rules: [2002-FMT-14.8.10.1, 2014-FMT-14.9.10.1, FMT-14.9.11.2]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2023:14.9.11.2 (§2014:14.9.10.1, §2002:14.8.10.1), format 2: AT LINE NUMBER integer-1 and COL NUMBER
*> integer-2, in either order, with both exception phrases and END-DISPLAY.
*> No terminal has a line or a column 99999, so the two statements are unsuccessful and the ON EXCEPTION phrase
*> is executed. The results are displayed after both.
*> A compiler that lacks a form does not translate the program.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. DSATI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R1 PIC X(4) VALUE "NONE".
01 R2 PIC X(4) VALUE "NONE".
01 RESULT-LINE PIC X(60).
01 RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01 S1.
   05 LINE 1 COLUMN 1 VALUE " ".
PROCEDURE DIVISION.
M-P.
    DISPLAY S1 AT LINE NUMBER 99999 COL NUMBER 1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S1 AT COL 99999 LINE 1
        NOT ON EXCEPTION MOVE "OK" TO R2
        ON EXCEPTION MOVE "EXC" TO R2
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "RESULTS " R1 " " R2 DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
