*>--- conformance-case
*> id: pb5716-goback-raising-active-class-factory
*> rules: [SR-14.9.18.3-4, 2014-SR-14.9.17.2-4]
*> source-format: free
*> portable: unverified
*>---
*> NEGATIVE (kb/Work PB5716). §2023:14.9.18.3 SR4c: when identifier-1 is described
*> with ACTIVE-CLASS, "the presence or absence of the FACTORY phrase is the same"
*> in its description as in the RAISING phrase of the procedure division header.
*> X has no FACTORY phrase and the header says RAISING FACTORY OF XAC5716, so the
*> statement is refused (COBOL4211). COBOL-2002's c) has no FACTORY agreement and
*> accepts the same source: g2-exit-raising-active-class-factory.
IDENTIFICATION DIVISION.
CLASS-ID. XAC5716 INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M1.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION RAISING FACTORY OF XAC5716.
P1.
    SET X TO SELF.
    GOBACK RAISING X.
END METHOD M1.
END OBJECT.
END CLASS XAC5716.
