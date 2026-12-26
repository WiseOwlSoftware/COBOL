*>--- conformance-case
*> id: scr-show-screen-condition-when-before-declarative
*> rules: [GR-14.9.11.4-18, GR-14.9.1.4-25]
*> accept: {from: 2023}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2023:14.9.11.4 GR18b: "If the ON EXCEPTION phrase is not specified in the DISPLAY statement, the following
*> occurs." Case 1 is a DISPLAY in an exception-checking PERFORM statement with a WHEN phrase: "control is then
*> transferred to the end of the DISPLAY statement and the NOT ON EXCEPTION phrase, if specified, is ignored." Case
*> 2: "If there is no applicable WHEN phrase and there is an applicable USE declarative, control is transferred to
*> the declarative." §2023:14.9.1.4 GR25b has the two cases for the ACCEPT statement: "Otherwise, if there is no
*> applicable WHEN phrase and there is an applicable declarative, control is transferred to that declarative."
*> The program has a declarative for EC-SCREEN-LINE-NUMBER that counts its executions. A DISPLAY of an item on line
*> 0, with a NOT ON EXCEPTION phrase alone, stands in a PERFORM whose WHEN phrase names the condition: the WHEN
*> phrase is executed, the NOT ON EXCEPTION phrase is ignored, and the declarative is not executed. The same holds
*> for an ACCEPT of a record whose one input item is on line 0; the operator is not waited for. A last DISPLAY
*> outside the PERFORM has no applicable WHEN phrase and executes the declarative, so the count is 1. The checking is
*> on for the whole program. A compiler that takes the declarative first, or executes it too, gives another count,
*> and one that executes a NOT ON EXCEPTION phrase prints NOT.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY011.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-Z PIC 9 VALUE 0.
01  WS-A PIC X(3) VALUE "KEP".
01  WS-COUNT PIC 9 VALUE 0.
01  COUNT-1 PIC 9 VALUE 9.
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-Z COLUMN 1 VALUE "X".
01  S2.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
DECLARATIVES.
LINE-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN-LINE-NUMBER.
LINE-ERR-PARA.
    ADD 1 TO WS-COUNT.
END DECLARATIVES.
MAIN-SECT SECTION.
MAIN-PARA.
    PERFORM
        DISPLAY S1
            NOT ON EXCEPTION MOVE "NOT" TO R2
        END-DISPLAY
    WHEN EC-SCREEN-LINE-NUMBER
        MOVE "WHEN" TO R1
    END-PERFORM
    PERFORM
        ACCEPT S2
            NOT ON EXCEPTION MOVE "NOT" TO R4
        END-ACCEPT
    WHEN EC-SCREEN-LINE-NUMBER
        MOVE "WHEN" TO R3
    END-PERFORM
    MOVE WS-COUNT TO COUNT-1
    DISPLAY S1 END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY, WHEN PHRASE=" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY, NOT ON EXCEPTION=" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT, WHEN PHRASE=" R3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT, NOT ON EXCEPTION=" R4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARATIVE EXECUTED AFTER THE TWO=" COUNT-1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARATIVE EXECUTED AT THE END=" WS-COUNT "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
