*>--- conformance-case
*> id: scr-show-accept-condition-beside-a-valid-item
*> rules: [2002-GR-14.8.1.3-25, 2014-GR-14.9.1.3-25, GR-14.9.1.4-25, 2002-GR-9.2.3-L2.3, 2014-GR-9.2.3-L2.3,
*>    GR-9.2.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-accept-condition-beside-a-valid-item.in
*> source-format: free
*>---
*> §2002:14.8.1.3 GR25: "If the execution of the ACCEPT statement results in an unsuccessful completion, is
*> terminated by a function key stroke, or causes an EC-SCREEN exception condition to exist, then: a) If the ON
*> EXCEPTION phrase is specified in the ACCEPT statement, control is transferred to imperative-statement-1." Each
*> ACCEPT of the program gets its keys, so the condition alone brings a), b) and c). The checking of the EC-SCREEN
*> conditions is on.
*> S1 has an input item on line 0, which sets EC-SCREEN-LINE-NUMBER and takes no part in the ACCEPT (§2002:13.16.33.3
*> GR14), and one on line 2, which gets the keys. a) The first ACCEPT has the ON EXCEPTION phrase, whose GO TO leaves
*> the statement: "If a procedure branching or conditional statement that causes explicit transfer of control is
*> executed, control is transferred in accordance with the rules for that statement". The statement after the ACCEPT
*> is not executed. b) The second has no such phrase and the declarative for the condition is executed; the NOT ON
*> EXCEPTION phrase is ignored and the next statement executed. c) 2: the third names S2, whose item in column 0 sets
*> EC-SCREEN-STARTING-COLUMN and is as in column 1 (§2002:13.16.14.3 GR18). No declarative is for that condition:
*> "control is transferred to the end of the ACCEPT statement and the NOT ON EXCEPTION phrase, if specified, is
*> ignored."
*> §2002:9.2.3 GRL2.3a gives the status 8000 to an ACCEPT that is unsuccessful "because no input screen item was
*> located at a valid screen position". S1 has one at a valid position, so the status after the first ACCEPT is not
*> 8000. What it is the test does not say.
*> A compiler that takes the phrases only for a failed ACCEPT prints NONE and NOT, and one that gives up at the first
*> invalid item prints 8000 and leaves the field of line 2.
*> The later texts have the same rules: §2014:14.9.1.3 GR25, §2023:14.9.1.4 GR25; §2014:9.2.3 GRL2.3a, §2023:9.2.3
*> GR3a.
*> The standard input holds the keys of the operator; a line end is the enter key.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY001.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS WS-CRT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-CRT PIC X(4) VALUE "????".
01  WS-Z PIC 9 VALUE 0.
01  WS-COUNT PIC 9 VALUE 0.
01  WS-A PIC X(3) VALUE "KEP".
01  WS-B PIC X(3) VALUE "???".
01  WS-C PIC X(3) VALUE "???".
01  B1 PIC X(3) VALUE "???".
01  IS-8000 PIC X(4) VALUE "NONE".
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  N3 PIC X(4) VALUE "NONE".
01  R4 PIC X(4) VALUE "NONE".
01  N4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-A.
    05  LINE 2 COLUMN 1 PIC X(3) TO WS-B.
01  S2.
    05  LINE 3 COLUMN WS-Z PIC X(3) TO WS-C.
PROCEDURE DIVISION.
DECLARATIVES.
LINE-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN-LINE-NUMBER.
LINE-ERR-PARA.
    ADD 1 TO WS-COUNT.
END DECLARATIVES.
MAIN-SECT SECTION.
MAIN-PARA.
    ACCEPT S1
        ON EXCEPTION
            MOVE "PHR" TO R1
            GO TO AFTER-PHRASE
        NOT ON EXCEPTION MOVE "NOT" TO R1
    END-ACCEPT
    MOVE "NEXT" TO R2.
AFTER-PHRASE.
    MOVE WS-B TO B1
    IF WS-CRT = "8000"
        MOVE "YES" TO IS-8000
    ELSE
        MOVE "NO" TO IS-8000
    END-IF
    ACCEPT S1
        NOT ON EXCEPTION MOVE "NOT" TO N3
    END-ACCEPT
    MOVE "NEXT" TO R3
    ACCEPT S2
        NOT ON EXCEPTION MOVE "NOT" TO N4
    END-ACCEPT
    MOVE "NEXT" TO R4
    MOVE SPACES TO RESULT-LINE
    STRING "PHRASE OF THE FIRST ACCEPT=" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER THE FIRST=" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD OF LINE 2=" B1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD OF LINE 0=" WS-A "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "CRT STATUS IS 8000=" IS-8000 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARATIVE EXECUTED=" WS-COUNT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "SECOND, NOT ON EXCEPTION=" N3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER THE SECOND=" R3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD OF LINE 2, SECOND=" WS-B "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO DECLARATIVE, NOT ON EXCEPTION=" N4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER THE THIRD=" R4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD OF COLUMN 0=" WS-C "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
