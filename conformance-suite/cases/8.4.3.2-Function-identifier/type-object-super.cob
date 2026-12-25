*>--- conformance-case
*> id: type-object-super
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-11, 2014-AR-15.3-10, 2002-AR-15.2-10]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: type_object_super_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.3 (§2014:15.3, §2002:15.2) lists the types of argument; Object:
*> "An object reference shall be specified; the predefined object reference
*> SUPER shall not be specified." LENGTH takes an item of any class
*> (§2023:15.50.3 AR1), so SELF is an argument of it and SUPER is none.
IDENTIFICATION DIVISION.
CLASS-ID. TYPSUPFK INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. M1.
PROCEDURE DIVISION.
    IF FUNCTION LENGTH(SUPER) > 0 *> <<
        DISPLAY "TAKEN"
    END-IF.
END METHOD M1.
END OBJECT.
END CLASS TYPSUPFK.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPSUPF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS TYPSUPFK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O1 USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE TYPSUPFK "NEW" RETURNING O1
    INVOKE O1 "M1"
    STOP RUN.
END PROGRAM TYPSUPF.
