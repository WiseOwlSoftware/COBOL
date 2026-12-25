*>--- conformance-case
*> id: module_name_current_in_a_method
*> rules: [RV-15.65.4-7]
*> accept: {from: 2023}
*> requires: [A.4.5]
*> source-format: free
*>---
*> The control of module-name-nested-in-a-method: CURRENT may be written in a
*> method, and its value is a name (§2023:15.65.4 RV7). Which form of the
*> name is returned is the implementor's (§2023:15.65.4 RV4), so the program
*> shows only that there is one.
*> Fails if MODULE-NAME is refused in a method, or gives spaces there.
IDENTIFICATION DIVISION.
CLASS-ID. MNNCLS.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MNNMETH.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 R PIC X(60).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION MODULE-NAME(CURRENT) TO R
    IF R NOT = SPACES DISPLAY "MODULE-NAME" ELSE DISPLAY "WRONG" END-IF
    GOBACK.
END METHOD MNNMETH.
END FACTORY.
END CLASS MNNCLS.
IDENTIFICATION DIVISION.
PROGRAM-ID. MNNPROG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS MNNCLS.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE MNNCLS "MNNMETH"
    STOP RUN.
END PROGRAM MNNPROG.
