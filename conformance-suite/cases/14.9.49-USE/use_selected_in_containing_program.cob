*>--- conformance-case
*> id: use_selected_in_containing_program
*> rules: [2002-GR-14.8.45.3-3, 2014-GR-14.9.45.3-3, GR-14.9.49.4-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.49.4 GR3 (§2014:14.9.45.3 GR3, §2002:14.8.45.3 GR3): the USE statements of the source element are
*> examined in the order a) to g); "If no qualifying USE statement is found, and a containing source element
*> contains a USE statement with the GLOBAL clause, the search is repeated".
*> A READ at the end of the global file raises EC-I-O-AT-END, I-O status 10, which is not fatal, so control
*> returns after the READ. The containing program has a GLOBAL USE statement for the file (tier a). USCNEAR has
*> only a USE statement of the level-2 exception-name EC-I-O (tier f): it is found first, because the search goes
*> to the containing program only after the last tier. USCFAR has a USE statement of EC-SIZE, which does not
*> qualify: the GLOBAL one is executed.
*> A compiler that looks for a USE statement of the file in the containing program first displays CONTAINING
*> twice; one that does not go to the containing program displays no line for USCFAR.
>>TURN EC-I-O-AT-END CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. USCMAIN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "uscmain.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F IS GLOBAL.
01 R PIC X(3).
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F.
D1.
    DISPLAY "CONTAINING".
END DECLARATIVES.
M SECTION.
M1.
    OPEN OUTPUT F
    CLOSE F
    OPEN INPUT F
    CALL "USCNEAR"
    CLOSE F
    OPEN INPUT F
    CALL "USCFAR"
    CLOSE F
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. USCNEAR.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O.
D1.
    DISPLAY "CONTAINED".
END DECLARATIVES.
M SECTION.
M1.
    READ F
    DISPLAY "AFTER THE READ OF USCNEAR"
    EXIT PROGRAM.
END PROGRAM USCNEAR.
IDENTIFICATION DIVISION.
PROGRAM-ID. USCFAR.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
D1.
    DISPLAY "SIZE".
END DECLARATIVES.
M SECTION.
M1.
    READ F
    DISPLAY "AFTER THE READ OF USCFAR"
    EXIT PROGRAM.
END PROGRAM USCFAR.
END PROGRAM USCMAIN.
