*>--- conformance-case
*> id: active-class-factory-on-the-formal-alone
*> rules: [GR-14.8.2.3.2-4, 2014-SR-14.8.1.2.1-4, 2002-SR-14.7.1.2.1-4]
*> flag: {kind: syntax, at: {from: 2002}, why: "the declared types and the INVOKE show it"}
*> control: strong14-byref-active-class-legal
*> source-format: free
*>---
*> §2023:14.8.2.3.2 4) a) (§2014:14.8.1.2.1, §2002:14.7.1.2.1): the argument is "an object reference described with the
*> ACTIVE-CLASS phrase, where the presence or absence of the FACTORY phrase is the same as in the formal parameter". Method N
*> invokes MF on SELF. The formal parameter of MF is described with FACTORY OF ACTIVE-CLASS and the argument Y with
*> ACTIVE-CLASS alone, so a) fails; b) asks for a class-name and ONLY, which the argument has not. Fails if a compiler never
*> looks at the FACTORY phrase of the formal parameter.
IDENTIFICATION DIVISION.
CLASS-ID. ACFFAC INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. MF.
DATA DIVISION.
LINKAGE SECTION.
01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
PROCEDURE DIVISION USING P.
    DISPLAY "FACTORY".
END METHOD MF.
METHOD-ID. N.
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 Y USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION.
    INVOKE SELF "MF" USING Y *> <<
    DISPLAY "METHOD".
END METHOD N.
END OBJECT.
END CLASS ACFFAC.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACFFAM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ACFFAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R USAGE OBJECT REFERENCE ACFFAC.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE ACFFAC "NEW" RETURNING R
    INVOKE R "N"
    STOP RUN.
END PROGRAM ACFFAM.
