*>--- conformance-case
*> id: scr-show-ec-screen-in-raising-and-raise
*> rules: [DOC-A.4.2-10, 2014-DOC-A.4.1-10, 2002-GR-14.5.12.1.5-T14.92, 2002-GR-14.5.12.1.5-T14.95,
*>     2002-GR-14.5.12.1.5-T14.96, 2002-GR-14.5.12.1.5-T14.97,
*>    GR-14.6.13.1.6-T13.132]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*>---
*> §2023:A.4.2 item 10 lists the places of an EC-SCREEN exception-name: "the RAISING phrase of the EXIT and GOBACK
*> statements, the RAISING phrase of the procedure division header, the USE statement, the WHEN phrase of the PERFORM
*> statement, the RAISE statement, and the TURN compiler directive"; §2014:A.4.1 item 10 lists the same without the
*> PERFORM statement, and §2002:14.5.12.1.5 Table 14 names the conditions. This program writes one in each place but
*> two: the WHEN phrase, which scr-show-screen-condition-perform-when shows, and the header, where §2023:14.2.2 SR7
*> admits a level-3 EC-USER name alone.
*> RAISE EXCEPTION EC-SCREEN-ITEM-TRUNCATED sets the condition to exist in SHWRAIS. The called program SHWSUB returns
*> with EXIT PROGRAM RAISING EXCEPTION EC-SCREEN-LINE-NUMBER, then with GOBACK RAISING EXCEPTION
*> EC-SCREEN-STARTING-COLUMN, and the return raises each in SHWRAIS.
*> The three conditions are nonfatal, their checking is enabled, and the declarative that names EC-SCREEN is executed
*> for each: it writes the name FUNCTION EXCEPTION-STATUS gives.
*> A compiler that refuses a name in one of the places does not translate the program; one that raises nothing in the
*> calling program prints fewer lines.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWRAIS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-STEP PIC 9 VALUE 1.
01  EC-1 PIC X(31).
PROCEDURE DIVISION.
DECLARATIVES.
SCR-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN.
SCR-ERR-PARA.
    MOVE FUNCTION EXCEPTION-STATUS TO EC-1
    DISPLAY EC-1.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    RAISE EXCEPTION EC-SCREEN-ITEM-TRUNCATED
    CALL "SHWSUB" USING WS-STEP
    MOVE 2 TO WS-STEP
    CALL "SHWSUB" USING WS-STEP
    DISPLAY "END"
    STOP RUN.
END PROGRAM SHWRAIS.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWSUB.
DATA DIVISION.
LINKAGE SECTION.
01  LK-STEP PIC 9.
PROCEDURE DIVISION USING LK-STEP.
SUB-PARA.
    IF LK-STEP = 1
        EXIT PROGRAM RAISING EXCEPTION EC-SCREEN-LINE-NUMBER
    END-IF
    GOBACK RAISING EXCEPTION EC-SCREEN-STARTING-COLUMN.
END PROGRAM SHWSUB.
