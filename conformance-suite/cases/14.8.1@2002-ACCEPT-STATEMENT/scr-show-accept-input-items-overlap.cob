*>--- conformance-case
*> id: scr-show-accept-input-items-overlap
*> rules: [2002-GR-14.8.1.3-22, 2014-GR-14.9.1.3-22, GR-14.9.1.4-22, 2002-GR-14.5.12.1.5-T14.93,
*>    2014-GR-14.6.12.1.5-T14.104, GR-14.6.13.1.6-T13.129]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: scr-show-accept-input-items-overlap.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.1.3 GR22: "The ACCEPT screen statement causes the transfer of data from each elementary screen item that
*> is subordinate to screen-name-1 and is specified with the TO or USING clause to the data item referenced in the TO
*> or USING clause." and, of those items, "the result of the transfer of data from the elementary screen items is
*> defined by the implementor" when two or more of them overlap, with the EC-SCREEN-FIELD-OVERLAP exception condition
*> set to exist. The checking of the exception is on.
*> Four ACCEPT statements, each ended by the enter key with no other key. S0: two input items of two characters in
*> columns 1 and 3 stand side by side, no condition, NOT ON EXCEPTION. S1: the same items in columns 1 and 2 share
*> column 2, the condition exists and ON EXCEPTION is executed (§2002:14.8.1.3 GR25), FUNCTION EXCEPTION-STATUS giving
*> its name. S2: an item with FROM alone in column 1 and an input item in column 2 share column 2, but the rule speaks
*> of the items with TO or USING, so no condition exists and NOT ON EXCEPTION is executed. S1 again with no ON
*> EXCEPTION phrase, in a program with no declarative: the condition is not fatal (§2002:14.5.12.1.5 Table 14 row 93:
*> "EC-SCREEN-FIELD-OVERLAP | NF | Screen fields overlap") and the next statement is executed. What the overlapping
*> items transfer is the implementor's and is not compared.
*> A compiler that tests no overlap in ACCEPT, or counts the output item, or the two items side by side, fails.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule and row: §2014:14.9.1.3 GR22, §2023:14.9.1.4 GR22, §2014:14.6.12.1.5 Table 14 row
*> 104, §2023:14.6.13.1.6 Table 13 row 129.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWACOVL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(2) VALUE SPACES.
01  WS-B PIC X(2) VALUE SPACES.
01  WS-C PIC X(2) VALUE SPACES.
01  EC-1 PIC X(31) VALUE SPACES.
01  RESULTS.
    05  R0 PIC X(4) VALUE "NONE".
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
    05  R3 PIC X(4) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S0.
    05  LINE 1 COLUMN 1 PIC X(2) TO WS-A.
    05  LINE 1 COLUMN 3 PIC X(2) TO WS-B.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(2) TO WS-A.
    05  LINE 1 COLUMN 2 PIC X(2) TO WS-B.
01  S2.
    05  LINE 1 COLUMN 1 PIC X(2) FROM WS-C.
    05  LINE 1 COLUMN 2 PIC X(2) TO WS-B.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT S0
        ON EXCEPTION MOVE "EXC" TO R0
        NOT ON EXCEPTION MOVE "OK" TO R0
    END-ACCEPT
    ACCEPT S1
        ON EXCEPTION
            MOVE "EXC" TO R1
            MOVE FUNCTION EXCEPTION-STATUS TO EC-1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-ACCEPT
    ACCEPT S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-ACCEPT
    ACCEPT S1 END-ACCEPT
    MOVE "ON" TO R3
    MOVE SPACES TO RESULT-LINE
    STRING "INPUT ITEMS SIDE BY SIDE " R0 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "INPUT ITEMS OVERLAP " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    MOVE SPACES TO RESULT-LINE
    STRING "OUTPUT ITEM UNDER AN INPUT ITEM " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "AFTER THE FOURTH ACCEPT " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
