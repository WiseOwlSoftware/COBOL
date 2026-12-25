*>--- conformance-case
*> id: implements-parameter-usage-differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-usage-differs-control
*> requires: [A.3-15]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "the corresponding formal parameter in interface-1 has the same ... ANY LENGTH, BLANK WHEN
*> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The formal parameter of the prototype is USAGE BINARY, that of the method USAGE DISPLAY.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD07I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC S9(4) USAGE BINARY.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD07I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD07C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD07I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD07I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC S9(4) USAGE DISPLAY.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD07C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD07M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD07M.
