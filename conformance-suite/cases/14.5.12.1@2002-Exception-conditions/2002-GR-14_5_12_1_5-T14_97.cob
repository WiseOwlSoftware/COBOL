*>--- conformance-case
*> id: 2002-GR-14_5_12_1_5-T14_97
*> rules: [2002-GR-14.5.12.1.5-T14.97, 2014-GR-14.6.12.1.5-T14.108, GR-14.6.13.1.6-T13.133]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:14.5.12.1.5 Table 14 row 97: "EC-SCREEN-STARTING-COLUMN | NF | Screen item starting column exceeds line size".
*> The condition: §2002:13.16.14.3 GR19: "If the explicit or implicit column number of the first character of the
*> screen item exceeds the number of columns available for a terminal, the EC-SCREEN-STARTING-COLUMN exception
*> condition is set to exist and that screen item does not take part in the execution of the ACCEPT screen or DISPLAY
*> screen statement." The checking of this one condition is on. The DISPLAY of an item in column 99999, which no
*> terminal has, is unsuccessful (§2002:14.8.10.3 GR18) and has no ON EXCEPTION phrase, so the declarative for the
*> condition is executed; it counts its executions and saves the name FUNCTION EXCEPTION-STATUS gives. The DISPLAY of
*> the same item in column 1 before it executes nothing: the count is 0 there and 1 after the second.
*> NF, not fatal: after the declarative the next statement is executed, both after the DISPLAY and after a RAISE
*> statement for the condition, which executes the declarative a second time.
*> A compiler that raises no condition for the column leaves the count at 0, one that raises it for any column has 1
*> too early, one that raises another condition executes no declarative, and one that takes the condition as fatal ends
*> the run unit.
*> The later texts have the same row and rules: §2014:14.6.12.1.5 Table 14 row 108, §2023:14.6.13.1.6 Table 13 row 133,
*> §2014:13.18.14.3 GR19, §2023:13.18.14.4 GR19.
>>TURN EC-SCREEN-STARTING-COLUMN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. ECSCOL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC 9(5) VALUE 1.
01  WS-COUNT PIC 9 VALUE 0.
01  COUNT-1 PIC 9 VALUE 9.
01  COUNT-2 PIC 9 VALUE 9.
01  EC-1 PIC X(31) VALUE SPACES.
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN WS-C VALUE "X".
PROCEDURE DIVISION.
DECLARATIVES.
SCR-COL-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN-STARTING-COLUMN.
SCR-COL-PARA.
    ADD 1 TO WS-COUNT
    MOVE FUNCTION EXCEPTION-STATUS TO EC-1.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    MOVE WS-COUNT TO COUNT-1
    MOVE 99999 TO WS-C
    DISPLAY S1 END-DISPLAY
    MOVE "NEXT" TO R2
    MOVE WS-COUNT TO COUNT-2
    RAISE EXCEPTION EC-SCREEN-STARTING-COLUMN
    MOVE "NEXT" TO R3
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 1, DECLARATIVE EXECUTED " COUNT-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "COLUMN 99999, DECLARATIVE EXECUTED " COUNT-2 DELIMITED BY SIZE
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
    STRING "RAISE, DECLARATIVE EXECUTED " WS-COUNT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "STATEMENT AFTER THE RAISE " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
