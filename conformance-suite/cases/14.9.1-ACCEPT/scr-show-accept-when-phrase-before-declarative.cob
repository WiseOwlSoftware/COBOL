*>--- conformance-case
*> id: scr-show-accept-when-phrase-before-declarative
*> rules: [GR-14.9.1.4-25]
*> accept: {from: 2023}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2023:14.9.1.4 GR25 b), for an ACCEPT statement with no ON EXCEPTION phrase: 1. "If the ACCEPT statement is
*> specified in a statement that is in imperative-statement-1 in an exception-checking PERFORM statement and a WHEN
*> phrase in that statement specifies the exception condition that occurred, control is transferred to the
*> imperative-statement in that WHEN phrase", and 2. "Otherwise, if there is no applicable WHEN phrase and there is an
*> applicable declarative, control is transferred to that declarative. If control is returned from the declarative,
*> control is transferred to the end of the ACCEPT statement."
*> The one input item of S1 is on line 0 and takes no part, and EC-SCREEN-LINE-NUMBER exists (§2023:13.18.35.4 GR14).
*> The checking is on, and the program has a declarative for that condition, which counts its executions. The operator
*> is not waited for.
*> The first ACCEPT stands in a PERFORM whose WHEN phrase names the condition: the phrase is executed and the
*> declarative is not, so the count stays 0. The WHEN phrase of the second PERFORM names another condition of a screen
*> statement, EC-SCREEN-FIELD-OVERLAP: it does not apply, so the declarative is executed, the count is 1, the phrase is
*> not executed, and the statement after the ACCEPT is. The third ACCEPT stands in no PERFORM: the count is 2.
*> A compiler that executes the declarative first, or beside the WHEN phrase, prints 1 for the first ACCEPT; one that
*> takes every WHEN phrase for an applicable one, or looks for no declarative within a PERFORM, prints 0 for the
*> second.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPWHDEC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-Z PIC 9 VALUE 0.
01  WS-A PIC X(3) VALUE "KEP".
01  WS-COUNT PIC 9 VALUE 0.
01  COUNT-1 PIC 9 VALUE 9.
01  COUNT-2 PIC 9 VALUE 9.
01  W1 PIC X(4) VALUE "NONE".
01  W2 PIC X(4) VALUE "NONE".
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
DECLARATIVES.
SCR-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN-LINE-NUMBER.
SCR-ERR-PARA.
    ADD 1 TO WS-COUNT.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    PERFORM
        ACCEPT S1 END-ACCEPT
        MOVE "NEXT" TO R1
    WHEN EC-SCREEN-LINE-NUMBER
        MOVE "WHEN" TO W1
    END-PERFORM
    MOVE WS-COUNT TO COUNT-1
    PERFORM
        ACCEPT S1 END-ACCEPT
        MOVE "NEXT" TO R2
    WHEN EC-SCREEN-FIELD-OVERLAP
        MOVE "WHEN" TO W2
    END-PERFORM
    MOVE WS-COUNT TO COUNT-2
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "WHEN PHRASE OF THE CONDITION " W1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARATIVE EXECUTED " COUNT-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER THE ACCEPT " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "WHEN PHRASE OF ANOTHER CONDITION " W2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARATIVE EXECUTED " COUNT-2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER THE ACCEPT " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NO PERFORM, DECLARATIVE EXECUTED " WS-COUNT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
