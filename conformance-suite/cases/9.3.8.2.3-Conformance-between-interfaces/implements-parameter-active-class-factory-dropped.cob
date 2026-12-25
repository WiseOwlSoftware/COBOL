*>--- conformance-case
*> id: implements-parameter-active-class-factory-dropped
*> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2, 2002-GR-9.3.7.1.2-2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-active-class-factory-dropped-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 2) d), §2014:9.3.8.1.2 and §2002:9.3.7.1.2 the same: "and the presence or absence of the FACTORY phrase is the same in both interfaces."
*> The parameter of the prototype is FACTORY OF ACTIVE-CLASS, that of the method ACTIVE-CLASS. Fails if only a FACTORY phrase
*> that the class adds is reported, and not one that it leaves out.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD40I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD40I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD40C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD40I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD40I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD40C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD40M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD40M.
