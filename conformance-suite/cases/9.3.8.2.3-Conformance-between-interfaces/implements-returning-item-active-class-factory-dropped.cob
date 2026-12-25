*>--- conformance-case
*> id: implements-returning-item-active-class-factory-dropped
*> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5, 2002-GR-9.3.7.1.2-5]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-active-class-factory-dropped-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 5) d): "the corresponding returning item in interface-1 is described with the ACTIVE-CLASS phrase, and
*> the presence or absence of the FACTORY phrase is the same."
*> The prototype returns FACTORY OF ACTIVE-CLASS, the method ACTIVE-CLASS.
*> Fails if a compiler refuses only a FACTORY phrase that the method adds.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD46I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICD46I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD46C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD46I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD46I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD46C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD46M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD46M.
