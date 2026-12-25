*>--- conformance-case
*> id: scr-show-screen-condition-perform-when
*> rules: [GR-14.9.11.4-18, GR-14.9.1.4-25, DOC-A.4.2-10]
*> accept: {from: 2023}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.11.4 GR18 b) and §2023:14.9.1.4 GR25 b) 1: "If the ACCEPT statement is specified in a statement that is
*> in imperative-statement-1 in an exception-checking PERFORM statement and a WHEN phrase in that statement specifies
*> the exception condition that occurred, control is transferred to the imperative-statement in that WHEN phrase and
*> the flow of control is specified in the rules for the WHEN phrase. If control is returned from the WHEN phrase,
*> control is then transferred to the end of the ACCEPT statement."
*> The program has no TURN directive: the WHEN phrase enables the checking (§2023:14.9.28.4 GR14). The DISPLAY of an
*> item on line 0 has no ON EXCEPTION phrase and stands in a PERFORM whose WHEN phrase names EC-SCREEN-LINE-NUMBER: the
*> phrase is executed, FUNCTION EXCEPTION-STATUS gives the name there, and, the condition being nonfatal, "execution
*> continues with an implicit CONTINUE statement immediately following the statement in imperative-statement-1 in which
*> the exception condition occurred" (§2023:14.9.28.4 GR20), so the statement after the DISPLAY is executed too. The
*> ACCEPT of a record whose one input item is on line 0 stands in a PERFORM whose WHEN phrase names EC-SCREEN, the name
*> of the level above, and its phrase is executed; the operator is not waited for and the field keeps KEP.
*> A compiler that enables no checking by the WHEN phrase, takes the condition to the end of the PERFORM, or matches
*> the exact name alone prints NONE where a phrase or the next statement should have set a value.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWPWHEN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-Z PIC 9 VALUE 0.
01  WS-A PIC X(3) VALUE "KEP".
01  EC-1 PIC X(31) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-Z COLUMN 1 VALUE "X".
01  S2.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
MAIN-PARA.
    PERFORM
        DISPLAY S1 END-DISPLAY
        MOVE "NEXT" TO R2
    WHEN EC-SCREEN-LINE-NUMBER
        MOVE "WHEN" TO R1
        MOVE FUNCTION EXCEPTION-STATUS TO EC-1
    END-PERFORM
    PERFORM
        ACCEPT S2 END-ACCEPT
        MOVE "NEXT" TO R4
    WHEN EC-SCREEN
        MOVE "WHEN" TO R3
    END-PERFORM
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY IN A PERFORM " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER THE DISPLAY " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ACCEPT IN A PERFORM " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER THE ACCEPT " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
