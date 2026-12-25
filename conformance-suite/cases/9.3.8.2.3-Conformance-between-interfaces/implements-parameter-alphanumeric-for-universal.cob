*>--- conformance-case
*> id: implements-parameter-alphanumeric-for-universal
*> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2, 2002-GR-9.3.7.1.2-2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-class-for-universal-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 2): "If the formal parameter of the method in interface-2 is an object reference, the
*> corresponding parameter in interface-1 is an object reference following these rules".
*> The parameter of the prototype is a universal object reference, that of the method is PIC X(4).
*> Fails if a compiler compares the two descriptions only when both are object references.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD39I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P USAGE OBJECT REFERENCE.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD39I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD39C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD39I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD39I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X(4).
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD39C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD39M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD39M.
