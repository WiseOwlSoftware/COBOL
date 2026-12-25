*>--- conformance-case
*> id: type_object_super_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-11, 2014-AR-15.3-10, 2002-AR-15.2-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of type-object-super: the marked line holds the nearest
*> legal text. §2023:15.3 (§2014:15.3, §2002:15.2) lists the types of
*> argument; Object: "An object reference shall be specified; the
*> predefined object reference SUPER shall not be specified." LENGTH takes
*> an item of any class (§2023:15.50.3 AR1), so SELF is an argument of it
*> and SUPER is none.
IDENTIFICATION DIVISION.
CLASS-ID. TYPSUPCK INHERITS BASE.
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
    IF FUNCTION LENGTH(SELF) > 0 *> <<
        DISPLAY "TAKEN"
    END-IF.
END METHOD M1.
END OBJECT.
END CLASS TYPSUPCK.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPSUPC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS TYPSUPCK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O1 USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE TYPSUPCK "NEW" RETURNING O1
    INVOKE O1 "M1"
    STOP RUN.
END PROGRAM TYPSUPC.
