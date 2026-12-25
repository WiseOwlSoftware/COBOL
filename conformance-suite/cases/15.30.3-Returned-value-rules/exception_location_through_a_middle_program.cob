*>--- conformance-case
*> id: exception_location_through_a_middle_program
*> rules: [2002-RV-15.25.2-2, 2002-RV-15.26.2-2, 2014-RV-15.27.2-2,
*>    2014-RV-15.28.2-2, RV-15.30.3-2, RV-15.31.3-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2002:15.25.2 RV2, §2014:15.27.2 RV2 and §2023:15.30.3 RV2, with the same
*> rule of EXCEPTION-LOCATION-N: "In the case of a propagated exception
*> condition, the name is that of the function, method, or program in which the
*> exception condition that was propagated actually occurred."
*> The size error occurs in LOWEST. The PROPAGATE directive passes it through
*> MIDDLE, which has no declarative, to TOPPER, whose declarative asks for the
*> location: LOWEST and its paragraph LOW-P of the section LOW-S.
*> Fails if each propagation sets the location anew (MIDDLE; MID-P), or if the
*> program that handles the condition is named (TOPPER).
>>TURN EC-SIZE CHECKING ON WITH LOCATION
>>PROPAGATE ON
IDENTIFICATION DIVISION.
PROGRAM-ID. TOPPER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L PIC X(60).
PROCEDURE DIVISION.
DECLARATIVES.
H-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
H-P.
    MOVE FUNCTION EXCEPTION-LOCATION TO L
    DISPLAY "LOCATION   [" L (1:24) "]"
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) TO L
    DISPLAY "LOCATION-N [" L (1:24) "]"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    CALL "MIDDLE"
    DISPLAY "RESUMED"
    STOP RUN.
END PROGRAM TOPPER.
IDENTIFICATION DIVISION.
PROGRAM-ID. MIDDLE.
PROCEDURE DIVISION.
MID-P.
    CALL "LOWEST"
    DISPLAY "NOT PROPAGATED"
    GOBACK.
END PROGRAM MIDDLE.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOWEST.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 9.
PROCEDURE DIVISION.
LOW-S SECTION.
LOW-P.
    ADD 5 TO X
    GOBACK.
END PROGRAM LOWEST.
