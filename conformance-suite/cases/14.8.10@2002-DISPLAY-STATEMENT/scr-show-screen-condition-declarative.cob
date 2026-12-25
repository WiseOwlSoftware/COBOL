*>--- conformance-case
*> id: scr-show-screen-condition-declarative
*> rules: [2002-GR-14.8.10.3-17, 2014-GR-14.9.10.3-18, GR-14.9.11.4-18, 2002-GR-14.8.1.3-25, 2014-GR-14.9.1.3-25,
*>    GR-14.9.1.4-25]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.10.3 GR17: "If the execution of the DISPLAY statement is unsuccessful, then: a) If the ON EXCEPTION
*> phrase is specified in the DISPLAY statement, control is transferred to imperative-statement-1." and b), for a
*> statement without the phrase where an applicable declarative exists, control goes to the declarative and, when it
*> returns, to the end of the DISPLAY statement. §2002:14.8.1.3 GR25 says the same of the ACCEPT statement that
*> "results in an unsuccessful completion, is terminated by a function key stroke, or causes an EC-SCREEN exception
*> condition to exist".
*> The checking of the EC-SCREEN conditions is on and the program has a declarative for EC-SCREEN-LINE-NUMBER, which
*> counts its executions. A DISPLAY of an item on line 0 without the phrase executes the declarative (count 1) and then
*> the next statement. An ACCEPT of a record whose one input item is on line 0, without the phrase, does the same
*> (count 2); the operator is not waited for. The same DISPLAY with an ON EXCEPTION phrase executes the phrase and not
*> the declarative, so the count stays 2.
*> A compiler that ignores the declarative for a screen statement prints 0, one that executes it beside the phrase
*> prints 3, and one that ends the run unit after the declarative prints no result line.
*> The later texts have the same order of phrase and declarative: §2014:14.9.10.3 GR18, §2014:14.9.1.3 GR25,
*> §2023:14.9.11.4 GR18 a) and b) 2, §2023:14.9.1.4 GR25 a) and b) 2.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWDECL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-Z PIC 9 VALUE 0.
01  WS-A PIC X(3) VALUE "KEP".
01  WS-COUNT PIC 9 VALUE 0.
01  EC-1 PIC X(31) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-Z COLUMN 1 VALUE "X".
01  S2.
    05  LINE WS-Z COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
DECLARATIVES.
SCR-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN-LINE-NUMBER.
SCR-ERR-PARA.
    ADD 1 TO WS-COUNT
    MOVE FUNCTION EXCEPTION-STATUS TO EC-1.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    MOVE "NEXT" TO R1
    ACCEPT S2 END-ACCEPT
    MOVE "NEXT" TO R2
    DISPLAY S1
        ON EXCEPTION MOVE "PHR" TO R3
    END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER THE DISPLAY " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER THE ACCEPT " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DISPLAY WITH THE PHRASE " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARATIVE EXECUTED " WS-COUNT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "FIELD " WS-A DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
