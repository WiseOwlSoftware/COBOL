*>--- conformance-case
*> id: GR-14_6_13_1_6-T13_131
*> rules: [GR-14.6.13.1.6-T13.131, 2014-GR-14.6.12.1.5-T14.106, 2002-GR-14.5.12.1.5-T14.95, GR-13.18.14.4-19,
*>     2014-GR-13.18.14.3-19, 2002-GR-13.16.14.3-19]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> environment: {WISEOWL_COBOL_TERMINAL_SIZE: 4x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.6.13.1.6 Table 13: "EC-SCREEN-ITEM-TRUNCATED | NF | Screen field too long for line"; §2014:14.6.12.1.5
*> Table 14 and §2002:14.5.12.1.5 Table 14 hold the same row. §2023:13.18.14.4 GR19: if "the starting column and length
*> of a screen item are such that the field would extend outside" the line, "the EC-SCREEN-ITEM-TRUNCATED exception
*> condition is set to exist". The terminal has 10 columns. The item of three positions at column 8 ends at column 10
*> and raises nothing; the one at column 9 would end at column 11 and raises the condition. Neither DISPLAY has an ON
*> EXCEPTION phrase, so the declarative that names the condition is executed, once.
*> A compiler that refuses the name does not translate the program; one that raises the condition for a field that ends
*> in the last column prints 2, and one that never raises it prints 0 and spaces.
>>TURN EC-SCREEN-ITEM-TRUNCATED CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. T13S131.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-COUNT PIC 9 VALUE 0.
01  EC-1 PIC X(31) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 8 VALUE "ABC".
01  S2.
    05  LINE 2 COLUMN 9 VALUE "DEF".
PROCEDURE DIVISION.
DECLARATIVES.
SCR-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN-ITEM-TRUNCATED.
SCR-ERR-PARA.
    ADD 1 TO WS-COUNT
    MOVE FUNCTION EXCEPTION-STATUS TO EC-1.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    DISPLAY S2 END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARATIVE EXECUTED " WS-COUNT " " EC-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
