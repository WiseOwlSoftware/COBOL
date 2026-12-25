*>--- conformance-case
*> id: scr-show-screen-condition-phrase-before-when
*> rules: [GR-14.9.11.4-18, GR-14.9.1.4-25]
*> accept: {from: 2023}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.11.4 GR18 a): "If the ON EXCEPTION phrase is specified in the DISPLAY statement, control is transferred
*> to imperative-statement-1." Case b), the WHEN phrase of a PERFORM statement around the DISPLAY, begins "If the ON
*> EXCEPTION phrase is not specified in the DISPLAY statement". §2023:14.9.1.4 GR25 a) and b) say the same of the
*> ACCEPT statement: "If the ON EXCEPTION phrase is specified in the ACCEPT statement, control is transferred to
*> imperative-statement-1. If control is returned from imperative-statement-1, control is then transferred to the end
*> of the ACCEPT statement." §2023:14.6.13.1.4 gives the order for every nonfatal condition, "one of the following
*> occurs in the order specified", and its first case is "If a conditional phrase without the NOT phrase is specified
*> in the interrupted statement, the imperative statement associated with that conditional phrase is executed as
*> specified in the rules for the specific statement."
*> The program has no TURN directive: the WHEN phrase enables the checking (§2023:14.9.28.4 GR14). A DISPLAY of an item
*> on line 0 with an ON EXCEPTION phrase stands in a PERFORM whose WHEN phrase names EC-SCREEN-LINE-NUMBER. The
*> condition exists, so the ON EXCEPTION phrase is executed, FUNCTION EXCEPTION-STATUS gives the name there, the WHEN
*> phrase is not executed, and the statement after the DISPLAY is. An ACCEPT of a record whose one input item is on
*> line 0, with an ON EXCEPTION phrase, stands in a PERFORM whose WHEN phrase names EC-SCREEN: the same holds, the
*> operator is not waited for and the field keeps KEP.
*> A compiler that executes the WHEN phrase beside or in place of the ON EXCEPTION phrase prints WHEN, one that leaves
*> the PERFORM after the phrase prints NONE for the statement after, and one in which the WHEN phrase enables no
*> checking finds no condition: the DISPLAY executes no phrase and the function gives spaces.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWPHRWH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-Z PIC 9 VALUE 0.
01  WS-A PIC X(3) VALUE "KEP".
01  EC-1 PIC X(31) VALUE SPACES.
01  EC-2 PIC X(31) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
    05  R4 PIC X(4) VALUE "NONE".
    05  R5 PIC X(4) VALUE "NONE".
    05  R6 PIC X(4) VALUE "NONE".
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
        DISPLAY S1
            ON EXCEPTION
                MOVE "PHR" TO R1
                MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        END-DISPLAY
        MOVE "NEXT" TO R2
    WHEN EC-SCREEN-LINE-NUMBER
        MOVE "WHEN" TO R3
    END-PERFORM
    PERFORM
        ACCEPT S2
            ON EXCEPTION
                MOVE "PHR" TO R4
                MOVE FUNCTION EXCEPTION-STATUS TO EC-2
        END-ACCEPT
        MOVE "NEXT" TO R5
    WHEN EC-SCREEN
        MOVE "WHEN" TO R6
    END-PERFORM
    MOVE SPACES TO RESULT-LINE
    STRING "PHRASE OF THE DISPLAY " R1 DELIMITED BY SIZE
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
    STRING "WHEN PHRASE OF THE DISPLAY " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "PHRASE OF THE ACCEPT " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-2
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER THE ACCEPT " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "WHEN PHRASE OF THE ACCEPT " R6 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
