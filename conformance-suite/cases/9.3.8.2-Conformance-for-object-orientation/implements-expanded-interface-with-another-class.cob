*>--- conformance-case
*> id: implements-expanded-interface-with-another-class
*> rules: [2002-GR-9.3.7.1.3-p1, 2014-GR-9.3.8.1.3-p1, GR-9.3.8.2.4-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules between interfaces are
*>    among those the warning mechanism checks (§2023:4.2.2)"}
*> control: implements-expanded-interface-with-another-class-control
*> requires: [A.4.10]
*> source-format: free
*>---
*> §2023:9.3.8.2.4 (§2014:9.3.8.1.3, §2002:9.3.7.1.3): the interface "is treated as if the actual parameter classes or
*> interfaces were substituted for the parameters throughout the class definition or interface definition". PIAX is
*> PIAI expanded with the class PIAA, so the parameter X of its method PUT is an object reference of PIAA. The class
*> that implements PIAX describes X as an object reference of PIAB, a class unrelated to PIAA, and does not conform.
*> Fails if an object reference described with the parameter-name T is taken for one that conforms to any class.
IDENTIFICATION DIVISION.
CLASS-ID. PIAA.
END CLASS PIAA.
IDENTIFICATION DIVISION.
CLASS-ID. PIAB.
END CLASS PIAB.
IDENTIFICATION DIVISION.
INTERFACE-ID. PIAI USING T.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS T.
PROCEDURE DIVISION.
METHOD-ID. PUT.
DATA DIVISION.
LINKAGE SECTION.
01 X USAGE OBJECT REFERENCE T.
PROCEDURE DIVISION USING X.
END METHOD PUT.
END INTERFACE PIAI.
IDENTIFICATION DIVISION.
CLASS-ID. PIAC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PIAA
    CLASS PIAB
    INTERFACE PIAI
    INTERFACE PIAX EXPANDS PIAI USING PIAA.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS PIAX.
PROCEDURE DIVISION.
METHOD-ID. PUT. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 X USAGE OBJECT REFERENCE PIAB.
PROCEDURE DIVISION USING X.
    CONTINUE.
END METHOD PUT.
END OBJECT.
END CLASS PIAC.
IDENTIFICATION DIVISION.
PROGRAM-ID. PIAM.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "CONFORMS"
    STOP RUN.
END PROGRAM PIAM.
