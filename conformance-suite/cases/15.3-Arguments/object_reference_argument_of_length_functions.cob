*>--- conformance-case
*> id: object_reference_argument_of_length_functions
*> rules: [AR-15.3-11]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.3 AR11: "Object. An object reference shall be specified;
*> the predefined object reference SUPER shall not be specified."
*> LENGTH and BYTE-LENGTH take a data item of any class (§2023:15.50.3
*> AR1, §2023:15.14.3 AR1). The size of an object reference is the
*> implementor's, so what is shown is that it is above zero and that
*> two items of one description, and an item and the predefined object
*> reference SELF in a method, are taken.
*> Fails if an object reference is refused, or if its length is 0 or
*> follows its content: O2 is null and O1 is not.
IDENTIFICATION DIVISION.
PROGRAM-ID. OBJARG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS OBJCLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O1 USAGE OBJECT REFERENCE.
01 O2 USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE OBJCLS "NEW" RETURNING O1
    SET O2 TO NULL
    IF FUNCTION LENGTH(O1) > 0 AND FUNCTION BYTE-LENGTH(O1) > 0
        DISPLAY "ABOVE ZERO" ELSE DISPLAY "ZERO" END-IF
    IF FUNCTION LENGTH(O1) = FUNCTION LENGTH(O2)
            AND FUNCTION BYTE-LENGTH(O1) = FUNCTION BYTE-LENGTH(O2)
        DISPLAY "ONE LENGTH" ELSE DISPLAY "TWO LENGTHS" END-IF
    INVOKE O1 "SELF-LEN"
    STOP RUN.
END PROGRAM OBJARG.
IDENTIFICATION DIVISION.
CLASS-ID. OBJCLS INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. SELF-LEN.
PROCEDURE DIVISION.
MAIN-P.
    IF FUNCTION LENGTH(SELF) > 0 AND FUNCTION BYTE-LENGTH(SELF) > 0
        DISPLAY "SELF ABOVE ZERO" ELSE DISPLAY "SELF ZERO" END-IF.
END METHOD SELF-LEN.
END OBJECT.
END CLASS OBJCLS.
