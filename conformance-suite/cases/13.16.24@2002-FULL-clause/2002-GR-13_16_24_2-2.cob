*>--- conformance-case
*> id: 2002-GR-13_16_24_2-2
*> rules: [2002-GR-13.16.24.2-2, 2014-GR-13.18.26.2-2, GR-13.18.26.3-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: 2002-GR-13_16_24_2-2.in
*> source-format: free
*>---
*> §2002:13.16.24.2 GR2: "The FULL clause is effective during the execution of any ACCEPT screen statement that
*> causes the screen item to be accepted, provided the cursor enters the screen item at some time during the
*> execution of the ACCEPT statement." An alphanumeric item satisfies the clause when "either the entire item shall
*> contain spaces, or both the first and last character positions shall contain non-space characters"
*> (§2002:13.16.24.2 GR3a). The FULL item starts with Q and two spaces, which does not. The first ACCEPT has it as
*> its second input item: the cursor is in the first one (§2002:9.2.4 p4), X and the enter key end the ACCEPT, and
*> the FULL item is not entered. The second ACCEPT has the cursor in it: the enter key is rejected and ZZZ and the
*> enter key follow. A compiler that applies the clause to an item the cursor has not entered does not end the first
*> ACCEPT; one that never applies it leaves Q. The standard input holds the keys of the operator; a line end is the
*> enter key.
*> The later texts have the same rule: §2014:13.18.26.2 GR2, §2023:13.18.26.3 GR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. FULLENT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-B PIC X(3) VALUE "Q".
01  WS-B1 PIC X(3) VALUE "???".
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) USING WS-A.
    05  F2 LINE 2 COLUMN 1 PIC X(3) USING WS-B FULL.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE WS-B TO WS-B1
    ACCEPT F2 END-ACCEPT
    IF WS-B (1:1) NOT = SPACE AND WS-B (3:1) NOT = SPACE
        MOVE "FULL" TO R1
    ELSE
        MOVE "PART" TO R1
    END-IF
    MOVE SPACES TO RESULT-LINE
    STRING "FIRST ITEM=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FULL ITEM NOT ENTERED=" WS-B1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FULL ITEM ENTERED " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
