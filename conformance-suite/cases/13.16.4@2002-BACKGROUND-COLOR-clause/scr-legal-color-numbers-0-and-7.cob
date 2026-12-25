*>--- conformance-case
*> id: scr-legal-color-numbers-0-and-7
*> rules: [2002-SR-13.16.4.2-2, 2014-SR-13.18.4.2-2, SR-13.18.4.3-2, 2002-SR-13.16.21.2-2,
*>    2014-SR-13.18.23.2-2, SR-13.18.23.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-legal-color-numbers-0-and-7.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.4.2 SR2 and §2002:13.16.21.2 SR2, of the BACKGROUND-COLOR and the FOREGROUND-COLOR clause: "Integer-1
*> shall have a value in the range of 0 to 7." The legal side: the two ends of the range in each clause,
*> BACKGROUND-COLOR 0 and 7 and FOREGROUND-COLOR 0 and 7, each in an input item. A screen item with TO alone holds
*> spaces (§2002:14.8.1.3 GR13): the keys A, B and C fill the first three items, whose AUTO clause moves the cursor
*> on (§2002:13.16.3.2 GR4), D goes to the fourth, and the enter key ends the statement. A compiler that takes the
*> range as 1 to 7 or as 0 to 6 does not translate the program, and one that drops an entry with one of the numbers
*> leaves its question mark. The color a terminal shows is not a thing a program reads, so the result lines hold the
*> keys alone.
*> The later texts have the same rule: §2014:13.18.4.2 SR2, §2014:13.18.23.2 SR2, §2023:13.18.4.3 SR2,
*> §2023:13.18.23.3 SR2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SLGCLN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T1 PIC X VALUE "?".
01  WS-T2 PIC X VALUE "?".
01  WS-T3 PIC X VALUE "?".
01  WS-T4 PIC X(2) VALUE "??".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 PIC X TO WS-T1 BACKGROUND-COLOR 0.
    05  LINE 2 COLUMN 1 PIC X TO WS-T2 BACKGROUND-COLOR 7.
    05  LINE 3 COLUMN 1 PIC X TO WS-T3 FOREGROUND-COLOR 0.
    05  LINE 4 COLUMN 1 PIC X(2) TO WS-T4 FOREGROUND-COLOR 7.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "BACKGROUND-COLOR 0=" WS-T1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "BACKGROUND-COLOR 7=" WS-T2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FOREGROUND-COLOR 0=" WS-T3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FOREGROUND-COLOR 7=" WS-T4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
