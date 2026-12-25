*>--- conformance-case
*> id: implements-parameter-universal-for-active-class
*> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2, 2002-GR-9.3.7.1.2-2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-universal-for-active-class-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 2) d): "If the parameter in interface-2 is described with the ACTIVE-CLASS phrase, the
*> corresponding parameter in interface-1 is described with the ACTIVE-CLASS phrase".
*> The parameter of the prototype is ACTIVE-CLASS, that of the method is universal.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD31I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD31I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD31C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD31I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD31I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P USAGE OBJECT REFERENCE.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD31C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD31M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD31M.
