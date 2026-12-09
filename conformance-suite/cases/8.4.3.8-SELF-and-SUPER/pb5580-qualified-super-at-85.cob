*>--- conformance-case
*> id: pb5580-qualified-super-at-85
*> rules: [GR-8.4.3.8.4-4]
*> source-format: free
*> portable: unverified
*>---
*> The below-edition twin of pb5580_super_reaches_shadowed_method (kb/Work PB5580): class-name-1 OF SUPER
*> naming a later superclass is object orientation, a COBOL-2002 introduction, so at --std 85 the class
*> definition itself is refused (COBOL0900). From 2002 the SUPER runs the named superclass's method.
CLASS-ID. Q85C INHERITS FROM Q85A Q85B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS Q85A
    CLASS Q85B.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. RUNB.
PROCEDURE DIVISION.
    INVOKE Q85B OF SUPER "M1".
END METHOD RUNB.
END OBJECT.
END CLASS Q85C.
CLASS-ID. Q85A.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M1.
PROCEDURE DIVISION.
    DISPLAY "A-M1".
END METHOD M1.
END OBJECT.
END CLASS Q85A.
CLASS-ID. Q85B.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M1.
PROCEDURE DIVISION.
    DISPLAY "B-M1".
END METHOD M1.
END OBJECT.
END CLASS Q85B.
