*>--- conformance-case
*> id: scr-show-screen-condition-of-a-completed-accept
*> rules: [2002-GR-14.8.1.3-25, 2014-GR-14.9.1.3-25, GR-14.9.1.4-25, 2002-GR-9.2.3-p1, 2014-GR-9.2.3-p1, GR-9.2.3-p1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-screen-condition-of-a-completed-accept.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR25: "If the execution of the ACCEPT statement results in an unsuccessful completion, is terminated
*> by a function key stroke, or causes an EC-SCREEN exception condition to exist, then: a) If the ON EXCEPTION phrase
*> is specified in the ACCEPT statement, control is transferred to imperative-statement-1." And c), with neither that
*> phrase nor an applicable declarative: 2. "If the EC-DATA-INCOMPATIBLE exception condition does not exist, control is
*> transferred to the end of the ACCEPT statement and the NOT ON EXCEPTION phrase, if specified, is ignored." The
*> checking of the EC-SCREEN conditions is on and the program has no declarative.
*> The third cause of the rule. S1 has an input item on line 1 and one on line 999, which no terminal has:
*> EC-SCREEN-LINE-NUMBER exists and that item takes no part (§2002:13.16.33.3 GR14). The operator keys ABC in the other
*> item and the enter key, a successful completion with normal termination, with the CRT status 0000 (§2002:9.2.3 GR1),
*> and the item is transferred. The ON EXCEPTION phrase is executed all the same. It saves the CRT status, which is set
*> "prior to the execution of any imperative statement associated with any ON EXCEPTION or NOT ON EXCEPTION clauses for
*> that ACCEPT statement" (§2002:9.2.3 p1): 0000. A compiler that executes the phrase of a statement by its CRT status
*> alone executes NOT ON EXCEPTION, and one that sets the status after the phrase saves ????.
*> No handler. The same ACCEPT with the NOT ON EXCEPTION phrase alone gets DEF; the phrase is ignored and the next
*> statement is executed. An ACCEPT whose one input item is on line 999 is unsuccessful and causes the condition too
*> (the test scr-show-screen-conditions-not-checked has the unsuccessful completion alone); it takes no key, its NOT ON
*> EXCEPTION phrase is ignored too, and the next statement is executed. Last, the same with no phrase at all. A
*> compiler that executes the NOT ON EXCEPTION phrase where there is no ON EXCEPTION phrase prints NOT, and one that
*> ends the run unit at the condition prints no line.
*> The later texts have the same rules: §2014:14.9.1.3 GR25, §2023:14.9.1.4 GR25, §2014:9.2.3, §2023:9.2.3. The
*> standard input holds the keys of the operator; a line end is the enter key.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPCOND.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-A PIC X(3) VALUE "???".
01  WS-B PIC X(3) VALUE "KEP".
01  A-1 PIC X(3) VALUE "???".
01  CRT-1 PIC X(4) VALUE "NONE".
01  EC-1 PIC X(31) VALUE SPACES.
01  N2 PIC X(4) VALUE "NONE".
01  N3 PIC X(4) VALUE "NONE".
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
    05  LINE 999 COLUMN 1 PIC X(3) TO WS-B.
01  S2.
    05  LINE 999 COLUMN 1 PIC X(3) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE WS-CRT TO CRT-1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    MOVE WS-A TO A-1
    ACCEPT S1
        NOT ON EXCEPTION MOVE "NOT" TO N2
    END-ACCEPT
    MOVE "NEXT" TO R2
    ACCEPT S2
        NOT ON EXCEPTION MOVE "NOT" TO N3
    END-ACCEPT
    MOVE "NEXT" TO R3
    ACCEPT S2 END-ACCEPT
    MOVE "NEXT" TO R4
    MOVE SPACES TO RESULT-LINE
    STRING "COMPLETED, WITH THE CONDITION " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "CRT STATUS IN THE PHRASE=" CRT-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED=" A-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NOT ON EXCEPTION, COMPLETED " N2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER IT " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED=" WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NOT ON EXCEPTION, NO INPUT ITEM " N3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER IT " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO PHRASE, STATEMENT AFTER IT " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ITEM OF LINE 999=" WS-B DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
