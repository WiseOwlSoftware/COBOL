*>--- conformance-case
*> id: scr-show-level-2-name-ec-screen
*> rules: [2002-GR-14.5.12.1-p5, 2014-GR-14.6.12.1-p5, GR-14.6.13.1.1-p6, 2002-GR-14.5.12.1.5-T14.92,
*>    2014-GR-14.6.12.1.5-T14.103, GR-14.6.13.1.6-T13.128]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.12.1 p5: "Exception-names are organized into a hierarchy of three levels for purposes of enabling
*> checking, selecting a declarative, and reporting the exception that occurred." EC-SCREEN is one of the level-2 names
*> of the paragraph, and "Only the lowest level exception-names are associated with exception status indicators."
*> The TURN directive and the USE statement both name EC-SCREEN, the level-2 name. A DISPLAY of an item on line 0
*> raises EC-SCREEN-LINE-NUMBER (§2002:13.16.33.3 GR14) and a DISPLAY of an item in column 0 raises
*> EC-SCREEN-STARTING-COLUMN (§2002:13.16.14.3 GR18); neither statement has an ON EXCEPTION phrase. The level-2 name
*> enables the checking of both and selects the declarative for both, so it is executed twice, and FUNCTION
*> EXCEPTION-STATUS reports the level-3 name each time.
*> A compiler in which the level-2 name enables or selects nothing prints 0, and one that reports the name written in
*> the USE statement prints EC-SCREEN twice.
*> §2002:14.5.12.1.5 Table 14 row 92: "EC-SCREEN | | Screen handling exception", the row of the level-2 name above the
*> rows of the screen conditions (§2014:14.6.12.1.5 Table 14 row 103, §2023:14.6.13.1.6 Table 13 row 128). A compiler
*> whose table lacks the name does not translate the directive or the USE statement, and one in which the name is not
*> the level above EC-SCREEN-LINE-NUMBER and EC-SCREEN-STARTING-COLUMN prints 0.
*> The later texts have the same hierarchy: §2014:14.6.12.1 p5, §2023:14.6.13.1.1 p6.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWLVL2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-Z PIC 9 VALUE 0.
01  WS-COUNT PIC 9 VALUE 0.
01  EC-1 PIC X(31) VALUE SPACES.
01  EC-2 PIC X(31) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE WS-Z COLUMN 1 VALUE "X".
01  S2.
    05  LINE 1 COLUMN WS-Z VALUE "X".
PROCEDURE DIVISION.
DECLARATIVES.
SCR-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN.
SCR-ERR-PARA.
    ADD 1 TO WS-COUNT
    IF WS-COUNT = 1
        MOVE FUNCTION EXCEPTION-STATUS TO EC-1
    ELSE
        MOVE FUNCTION EXCEPTION-STATUS TO EC-2
    END-IF.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    DISPLAY S2 END-DISPLAY
    MOVE SPACES TO RESULT-LINE
    STRING "DECLARATIVE EXECUTED " WS-COUNT DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    DISPLAY RESULT-GAP
    DISPLAY EC-2
    STOP RUN.
