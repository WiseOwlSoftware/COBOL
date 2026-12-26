*>--- conformance-case
*> id: exit-raising-factory-of-active-class-under-class-header
*> rules: [2014-SR-14.9.13.2-5]
*> flag: {kind: syntax, at: [2014]}
*> control: exit_raising_factory_of_active_class_under_factory_header
*> source-format: free
*>---
*> §2014:14.9.13.2 SR5 c): for an identifier-1 described with the ACTIVE-CLASS phrase, "the presence or absence of the
*> FACTORY phrase is the same in the data description entry of identifier-1 as in the RAISING phrase of the procedure
*> division header". X is FACTORY OF ACTIVE-CLASS and the header names the class without FACTORY. The text of 2002 has
*> not the condition, and that of 2023 has no EXIT METHOD statement.
*> A compiler that compares the phrases only when the header has FACTORY accepts the line.
IDENTIFICATION DIVISION.
CLASS-ID. P7D2FKX INHERITS FROM BASE.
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
PROCEDURE DIVISION RAISING P7D2FKX.
MAIN-PARA.
    SET X TO SELF
    IF W = "Y"
        EXIT METHOD RAISING X *> <<
    END-IF
    DISPLAY "IN M1".
END METHOD M1.
END FACTORY.
END CLASS P7D2FKX.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2FPX.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS P7D2FKX.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE P7D2FKX "M1"
    DISPLAY "DONE"
    STOP RUN.
END PROGRAM P7D2FPX.
