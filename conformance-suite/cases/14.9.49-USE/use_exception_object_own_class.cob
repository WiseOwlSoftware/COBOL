*>--- conformance-case
*> id: use_exception_object_own_class
*> rules: [SR-14.9.49.3-16, SR-8.4.6.4-p1, 2002-SR-14.8.45.2-16, 2002-SR-8.4.5.3-p1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.4.6.4 p1: the name of a class referenced in a source element is "either the name of the containing object class definition or
*> declared in the REPOSITORY paragraph of that or a containing source element" (§2002:8.4.5.3 p1 and §2014:8.4.5.3 p1 say it of class-names),
*> so the USE statement of a method of UEOCX names UEOCX although the class's REPOSITORY paragraph names only BASE. RAISE SELF raises an
*> object of that class, and its declarative handles it.
IDENTIFICATION DIVISION.
CLASS-ID. UEOCX INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MM.
PROCEDURE DIVISION.
DECLARATIVES.
A0 SECTION.
    USE EO UEOCX.
A0P.
    DISPLAY "HANDLED".
END DECLARATIVES.
M SECTION.
M1.
    RAISE SELF.
    DISPLAY "BACK".
    GOBACK.
END METHOD MM.
END OBJECT.
END CLASS UEOCX.
IDENTIFICATION DIVISION.
PROGRAM-ID. UEOPG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS UEOCX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O OBJECT REFERENCE UEOCX.
PROCEDURE DIVISION.
    INVOKE UEOCX "NEW" RETURNING O.
    INVOKE O "MM".
    GOBACK.
END PROGRAM UEOPG.
