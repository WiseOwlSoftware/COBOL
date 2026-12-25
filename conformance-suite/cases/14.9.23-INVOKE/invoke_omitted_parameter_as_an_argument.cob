*>--- conformance-case
*> id: invoke_omitted_parameter_as_an_argument
*> rules: [2014-GR-14.9.22.3-10, GR-14.9.23.4-10]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.23.4 GR10 (§2014:14.9.22.3 GR10): "If a parameter for which the omitted-argument condition is true
*> is referenced in an invoked method, except as an argument or in the omitted-argument condition, the EC-OO-ARG-
*> OMITTED exception condition is set to exist."
*> The method FIRST names its omitted parameter P as the argument of an INVOKE statement, which sets no
*> condition, and the parameter of the method SECOND is omitted too. The MOVE statement after that sets the
*> condition.
*> A compiler that takes no notice of the exception displays RAISED before MOVE.
>>TURN EC-OO-ARG-OMITTED CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. IOPACLS.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. FIRSTM.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 T PIC X(5).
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
    INVOKE SELF "SECONDM" USING P
    DISPLAY "MOVE"
    MOVE P TO T
    DISPLAY "END"
    GOBACK.
END METHOD FIRSTM.
IDENTIFICATION DIVISION.
METHOD-ID. SECONDM.
DATA DIVISION.
LINKAGE SECTION.
01 Q PIC X(5).
PROCEDURE DIVISION USING OPTIONAL Q.
M2.
    IF Q IS OMITTED
        DISPLAY "Q IS OMITTED"
    END-IF
    GOBACK.
END METHOD SECONDM.
END FACTORY.
END CLASS IOPACLS.
IDENTIFICATION DIVISION.
PROGRAM-ID. IOPAM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS IOPACLS.
PROCEDURE DIVISION.
    INVOKE IOPACLS "FIRSTM" USING OMITTED
    STOP RUN.
END PROGRAM IOPAM.
