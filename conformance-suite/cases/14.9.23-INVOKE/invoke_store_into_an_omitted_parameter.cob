*>--- conformance-case
*> id: invoke_store_into_an_omitted_parameter
*> rules: [2014-GR-14.9.22.3-10, GR-14.9.23.4-10]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.23.4 GR10 (§2014:14.9.22.3 GR10): "If a parameter for which the omitted-argument condition is true is
*> referenced in an invoked method, except as an argument or in the omitted-argument condition, the
*> EC-OO-ARG-OMITTED exception condition is set to exist." The method names P as the receiving item of a MOVE
*> statement, and nowhere else but in the omitted-argument condition. With an argument the MOVE statement stores
*> into it and raises nothing; with OMITTED it sets the condition. A compiler that tests a parameter only where its
*> value is read shows no RAISED.
>>TURN EC-OO-ARG-OMITTED CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. ISTOCLS.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. STOREM.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(5).
PROCEDURE DIVISION USING OPTIONAL P.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-OO-ARG-OMITTED.
D1-P.
    DISPLAY "RAISED"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
M1.
    IF P IS OMITTED
        DISPLAY "OMITTED"
    ELSE
        DISPLAY "GIVEN"
    END-IF
    MOVE "STORE" TO P
    DISPLAY "END"
    GOBACK.
END METHOD STOREM.
END FACTORY.
END CLASS ISTOCLS.
IDENTIFICATION DIVISION.
PROGRAM-ID. ISTOM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ISTOCLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ARG PIC X(5) VALUE "FIRST".
PROCEDURE DIVISION.
MAIN-P.
    INVOKE ISTOCLS "STOREM" USING ARG
    DISPLAY "ARGUMENT " ARG
    INVOKE ISTOCLS "STOREM" USING OMITTED
    STOP RUN.
END PROGRAM ISTOM.
