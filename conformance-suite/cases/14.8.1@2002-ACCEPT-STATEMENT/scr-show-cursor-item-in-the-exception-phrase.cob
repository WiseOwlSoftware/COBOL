*>--- conformance-case
*> id: scr-show-cursor-item-in-the-exception-phrase
*> rules: [2002-GR-14.8.1.3-23, 2014-GR-14.9.1.3-23, GR-14.9.1.4-23]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-cursor-item-in-the-exception-phrase.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR23: "the data item referenced in the CURSOR clause shall be updated during the execution of an
*> ACCEPT screen statement and prior to the execution of any imperative statement associated with any ON EXCEPTION or
*> NOT ON EXCEPTION clauses for that ACCEPT statement. It shall be updated to give the line and column position of the
*> cursor when the ACCEPT terminates." The test 2002-GR-14_8_1_3-23 shows NOT ON EXCEPTION; this one shows ON
*> EXCEPTION.
*> After an unsuccessful ACCEPT "the value of the cursor locator is undefined" (§2002:9.2.5 p2), so the program uses
*> the other cause that executes the phrase, "causes an EC-SCREEN exception condition to exist" (§2002:14.8.1.3 GR25).
*> The record has an input item on line 2 from column 3 and one on line 999, which no terminal has: the
*> EC-SCREEN-LINE-NUMBER exception condition exists and that item takes no part (§2002:13.16.33.3 GR14). The operator
*> keys AB in the first and the enter key, with the cursor in column 5 of line 2: a normal termination. The ON
*> EXCEPTION phrase saves the item of the CURSOR clause, which holds 002005. A compiler that updates the item after the
*> phrase saves the 000000 it held before.
*> The later texts have the same rules: §2014:14.9.1.3 GR23, §2023:14.9.1.4 GR23. The standard input holds the keys of
*> the operator; a line end is the enter key.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPCUREX.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURSOR IS WS-CUR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CUR PIC 9(6) VALUE 0.
01  WS-CUR-X REDEFINES WS-CUR PIC X(6).
01  WS-A PIC X(4) VALUE "????".
01  WS-B PIC X(3) VALUE "KEP".
01  IN-PHRASE PIC X(6) VALUE "??????".
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 2 COLUMN 3 PIC X(4) TO WS-A.
    05  LINE 999 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE WS-CUR-X TO IN-PHRASE
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "PHRASE " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CURSOR ITEM IN THE PHRASE=" IN-PHRASE DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
