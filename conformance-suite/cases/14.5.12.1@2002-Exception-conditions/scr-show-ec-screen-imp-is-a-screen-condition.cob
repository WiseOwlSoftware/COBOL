*>--- conformance-case
*> id: scr-show-ec-screen-imp-is-a-screen-condition
*> rules: [2002-GR-14.5.12.1.5-T14.94, 2014-GR-14.6.12.1.5-T14.105, GR-14.6.13.1.6-T13.130]
*> accept: {from: 2002}
*> requires: [A.4.2, A.3-46]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.12.1.5 Table 14 row 94: "EC-SCREEN-IMP | Imp | Implementor-defined screen handling exception". When the
*> condition exists and whether it is fatal are the implementor's; that the name is a level-3 name below EC-SCREEN is
*> the table's, and a program shows it without a screen. §2002:14.8.28.2 SR1: "Exception-name-1 shall be a level-3
*> exception-name as specified in 14.5.12.1, Exception conditions." and §2002:14.8.28.3 GR1: "If exception-name-1 is
*> specified, the associated exception condition is raised, and EXCEPTION-OBJECT is set to null."
*> The TURN directive and the USE statement name EC-SCREEN, the level-2 name, and the program raises EC-SCREEN-IMP. The
*> level-2 name enables the checking of the condition and selects the declarative, where FUNCTION EXCEPTION-STATUS
*> reports the level-3 name. The declarative ends the run unit with STOP RUN, so the result is the same whether the
*> implementor makes the condition fatal or not.
*> A compiler whose table lacks the name does not translate the RAISE statement, and one in which the name is not below
*> EC-SCREEN does not execute the declarative: the program then writes the line of its main procedure or ends with no
*> result line.
*> The later texts have the same row and rules: §2014:14.6.12.1.5 Table 14 row 105, §2023:14.6.13.1.6 Table 13 row 130,
*> §2014:14.9.28.2 SR1, §2023:14.9.29.3 SR1.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWECIMP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  EC-1 PIC X(31) VALUE SPACES.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
PROCEDURE DIVISION.
DECLARATIVES.
SCR-ERR SECTION.
    USE AFTER EXCEPTION CONDITION EC-SCREEN.
SCR-ERR-PARA.
    MOVE FUNCTION EXCEPTION-STATUS TO EC-1
    DISPLAY RESULT-GAP
    DISPLAY EC-1
    STOP RUN.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    RAISE EXCEPTION EC-SCREEN-IMP
    MOVE "THE DECLARATIVE OF EC-SCREEN WAS NOT EXECUTED" TO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
