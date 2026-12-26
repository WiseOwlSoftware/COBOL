*>--- conformance-case
*> id: use_exception_object_selects_no_format_3
*> rules: [2002-GR-14.8.45.3-3, 2014-GR-14.9.45.3-3, GR-14.9.49.4-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.49.4 GR3 (§2014:14.9.45.3 GR3, §2002:14.8.45.3 GR3): "If an exception object was raised, the method
*> specified in General rule 14 is applied. Otherwise, the following rules are applied in order", a) to g), of which g)
*> selects a USE statement of a level-1 exception-name.
*> The USE statement of EC-ALL is written first. An object of UXTAKEN selects the one that names its class. No USE
*> statement names the class of an object of UXFREE: no declarative is executed, and the statement after the
*> RAISE follows (§2023:14.9.29.4 GR2). The exception condition EC-USER-UX, raised last, selects the declarative of
*> EC-ALL, which shows that it can be reached; the condition is not fatal, and control returns after the RAISE.
*> A compiler that goes on to rule g) for an object displays EC-ALL for the object of UXFREE; one that takes the first
*> USE statement displays it for both.
>>TURN EC-OO-EXCEPTION EC-USER-UX CHECKING ON
IDENTIFICATION DIVISION.
CLASS-ID. UXTAKEN INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS UXTAKEN.
IDENTIFICATION DIVISION.
CLASS-ID. UXFREE INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS UXFREE.
IDENTIFICATION DIVISION.
PROGRAM-ID. UXMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS UXTAKEN
    CLASS UXFREE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
D1-P.
    DISPLAY "  EC-ALL".
D2 SECTION.
    USE AFTER EXCEPTION OBJECT UXTAKEN.
D2-P.
    DISPLAY "  UXTAKEN".
END DECLARATIVES.
M SECTION.
M-P.
    DISPLAY "OBJECT OF UXTAKEN"
    INVOKE UXTAKEN "NEW" RETURNING O
    RAISE O
    DISPLAY "OBJECT OF UXFREE"
    INVOKE UXFREE "NEW" RETURNING O
    RAISE O
    DISPLAY "EC-USER-UX"
    RAISE EXCEPTION EC-USER-UX
    DISPLAY "END"
    STOP RUN.
END PROGRAM UXMAIN.
