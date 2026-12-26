*>--- conformance-case
*> id: scr-show-display-exception-phrase-with-a-transfer
*> rules: [2002-GR-14.8.10.3-17, 2014-GR-14.9.10.3-18, GR-14.9.11.4-18]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2002:14.8.10.3 GR17: "If the execution of the DISPLAY statement is unsuccessful, then: a) If the ON EXCEPTION
*> phrase is specified in the DISPLAY statement, control is transferred to imperative-statement-1. Execution then
*> continues according to the rules for each statement specified in imperative-statement-1. If a procedure branching
*> or conditional statement that causes explicit transfer of control is executed, control is transferred in
*> accordance with the rules for that statement; otherwise, upon completion of the execution of
*> imperative-statement-1, control is transferred to the end of the DISPLAY statement and the NOT ON EXCEPTION
*> phrase, if specified, is ignored."
*> The item is on line 0, which sets EC-SCREEN-LINE-NUMBER (§2002:13.16.33.3 GR14), and the checking is on. The first
*> DISPLAY has both phrases: the ON EXCEPTION phrase is executed, the NOT ON EXCEPTION phrase is not, and the next
*> statement is. The ON EXCEPTION phrase of the second has a GO TO: the next statement is not executed. A compiler
*> that executes both phrases prints NOT, and one that comes back to the end of the statement after the GO TO prints
*> NEXT for the last line.
*> The later texts have the same rule: §2014:14.9.10.3 GR18, §2023:14.9.11.4 GR18.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RBY010.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-Z PIC 9 VALUE 0.
01  R1 PIC X(4) VALUE "NONE".
01  R2 PIC X(4) VALUE "NONE".
01  R3 PIC X(4) VALUE "NONE".
01  R4 PIC X(4) VALUE "NONE".
01  R5 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-Z COLUMN 1 VALUE "X".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "PHR" TO R1
        NOT ON EXCEPTION MOVE "NOT" TO R2
    END-DISPLAY
    MOVE "NEXT" TO R3
    DISPLAY S1
        ON EXCEPTION
            MOVE "PHR" TO R4
            GO TO AFTER-PHRASE
    END-DISPLAY
    MOVE "NEXT" TO R5.
AFTER-PHRASE.
    MOVE SPACES TO RESULT-LINE
    STRING "ON EXCEPTION=" R1 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NOT ON EXCEPTION=" R2 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT STATEMENT=" R3 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "ON EXCEPTION WITH A GO TO=" R4 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "NEXT STATEMENT AFTER THE GO TO=" R5 "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
