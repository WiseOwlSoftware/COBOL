*>--- conformance-case
*> id: module-name-nested-in-a-method
*> rules: [AR-15.65.3-1]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: module_name_current_in_a_method
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:15.65.3 AR1: "The NESTED keyword shall be specified only if the
*> function is specified within a nested program." A method stands inside a
*> class definition, but it is no program and no nested one
*> (§2023:8.4.3.2.3 SR8 sends to the rule).
*> Fails if the compiler asks only whether the source unit is contained in
*> another one.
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
    MOVE FUNCTION MODULE-NAME(NESTED) TO R *> <<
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
