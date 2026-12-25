*>--- conformance-case
*> id: GR-14_6_13_1_6-T13_130
*> rules: [GR-14.6.13.1.6-T13.130, 2014-GR-14.6.12.1.5-T14.105, 2002-GR-14.5.12.1.5-T14.94]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> stdin: GR-14_6_13_1_6-T13_130.in
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.6.13.1.6 Table 13: "EC-SCREEN-IMP | Imp | Implementor-defined screen handling exception"; §2014:14.6.12.1.5
*> Table 14 and §2002:14.5.12.1.5 Table 14 hold the same row. WiseOwl COBOL's determination (row DOC-A.1-41 of
*> docs/CONFORMANCE.md): an ACCEPT screen statement whose input ends before a terminator sets the condition to exist,
*> when its checking is enabled, beside CRT status 9001. The standard input holds AB and no line end. The ACCEPT has no
*> ON EXCEPTION phrase, so the declarative that names EC-SCREEN-IMP is executed, once, and FUNCTION EXCEPTION-STATUS
*> gives the name. An "Imp" condition is fatal or not as the implementor says; the declarative ends with RESUME AT
*> NEXT STATEMENT, which continues after the ACCEPT in both cases.
*> A compiler that refuses the name in the TURN directive or the USE statement does not translate the program; one that
*> never raises the condition prints 0 and spaces.
>>TURN EC-SCREEN-IMP CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. T13S130.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  WS-COUNT PIC 9 VALUE 0.
01  EC-1 PIC X(31) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-A.
PROCEDURE DIVISION.
DECLARATIVES.
SCR-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN-IMP.
SCR-ERR-PARA.
    ADD 1 TO WS-COUNT
    MOVE FUNCTION EXCEPTION-STATUS TO EC-1
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARATIVE EXECUTED " WS-COUNT " " EC-1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
