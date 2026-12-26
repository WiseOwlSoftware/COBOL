*>--- conformance-case
*> id: exit_raising_factory_of_active_class_under_factory_header
*> rules: [2014-SR-14.9.13.2-5, 2002-SR-14.8.13.2-5]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> §2014:14.9.13.2 SR5 c) and §2002:14.8.13.2 SR5 c): X is FACTORY OF ACTIVE-CLASS and the header has FACTORY OF the class
*> that contains the statement, so the statement is legal. It is not executed.
*> A compiler that refuses each ACTIVE-CLASS item under a header with FACTORY fails here.
*> This is the control of exit-raising-factory-of-active-class-under-class-header, which has a header without FACTORY.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2FKC INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. M1.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 W PIC X VALUE "N".
01 X USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
PROCEDURE DIVISION RAISING FACTORY OF P7D2FKC.
MAIN-PARA.
    SET X TO SELF
    IF W = "Y"
        EXIT METHOD RAISING X
    END-IF
    DISPLAY "IN M1".
END METHOD M1.
END FACTORY.
END CLASS P7D2FKC.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2FPC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P7D2FKC.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE P7D2FKC "M1"
    DISPLAY "DONE"
    STOP RUN.
END PROGRAM P7D2FPC.
