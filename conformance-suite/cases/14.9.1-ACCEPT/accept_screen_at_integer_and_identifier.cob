*>--- conformance-case
*> id: accept_screen_at_integer_and_identifier
*> rules: [2002-FMT-14.8.1.1, 2014-FMT-14.9.1.1, FMT-14.9.1.2]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2023:14.9.1.2 (§2014:14.9.1.1, §2002:14.8.1.1), format 3: AT LINE NUMBER integer-1 and COL NUMBER
*> identifier-4 in one statement, with both exception phrases in the other order and END-ACCEPT.
*> The record starts at line 99999, which no terminal has, so no input item is on the screen: §2002:9.2.3, "The
*> ACCEPT screen statement was unsuccessful because no input screen item was located at a valid screen position."
*> The operator is not waited for.
*> A compiler that lacks a form does not translate the program.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ASAII.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC X(3) VALUE "KEP".
01 C PIC 9 VALUE 1.
01 R1 PIC X(4) VALUE "NONE".
01 RESULT-LINE PIC X(60).
01 RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01 S1.
   05 LINE 1 COLUMN 1 PIC X(3) TO F.
PROCEDURE DIVISION.
M-P.
    ACCEPT S1 AT LINE NUMBER 99999 COL NUMBER C
        NOT ON EXCEPTION MOVE "OK" TO R1
        ON EXCEPTION MOVE "EXC" TO R1
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "RESULT " R1 " " F DELIMITED BY SIZE INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
