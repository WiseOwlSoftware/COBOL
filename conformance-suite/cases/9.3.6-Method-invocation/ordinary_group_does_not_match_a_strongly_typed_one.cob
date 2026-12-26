*>--- conformance-case
*> id: ordinary_group_does_not_match_a_strongly_typed_one
*> rules: [GR-9.3.6-L3.3, 2014-GR-9.3.6-L3.3]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:9.3.6 and §2014:9.3.6, match rule 3 c): the parameter of the method "is the same class and category" as the
*> parameter passed by reference. "Both the class and the category of a strongly-typed group item are the type-name
*> specified in the TYPE clause" (§2023:8.5.2.1). The parameter of TS is a strongly-typed group of the type ST-T. SV is
*> of that type and matches. G is an ordinary group with the same one item PIC X(4): neither group has any of the clauses
*> that rule 3 e) compares, and the class and the category differ, so TS does not match and the EC-OO-METHOD exception
*> condition is set to exist (step 6).
*> A compiler that compares the clauses alone runs TS a second time.
>>TURN EC-OO CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. STGMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS STGCLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ST-T TYPEDEF STRONG.
    05 S1 PIC X(4).
01 U USAGE OBJECT REFERENCE.
01 SV TYPE ST-T.
01 G.
    05 G1 PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-OO.
H-P.
    DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    INVOKE STGCLS "NEW" RETURNING U
    MOVE "WXYZ" TO S1 OF SV
    INVOKE U "TS" USING SV
    INVOKE U "TS" USING G
    DISPLAY "END"
    STOP RUN.
END PROGRAM STGMAIN.
IDENTIFICATION DIVISION.
CLASS-ID. STGCLS INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ST-T TYPEDEF STRONG.
    05 S1 PIC X(4).
PROCEDURE DIVISION.
METHOD-ID. TS.
DATA DIVISION.
LINKAGE SECTION.
01 LS TYPE ST-T.
PROCEDURE DIVISION USING LS.
    DISPLAY "TS " S1 OF LS.
END METHOD TS.
END OBJECT.
END CLASS STGCLS.
