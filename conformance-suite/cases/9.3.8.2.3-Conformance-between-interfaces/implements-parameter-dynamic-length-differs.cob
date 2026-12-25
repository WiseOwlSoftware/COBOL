*>--- conformance-case
*> id: implements-parameter-dynamic-length-differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3]
*> flag: {kind: syntax, at: {from: 2014}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-dynamic-length-differs-control
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "the corresponding formal parameter in interface-1 has the same ... ANY LENGTH, BLANK WHEN
*> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The formal parameter of the prototype has the DYNAMIC LENGTH clause, that of the method has not.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD03I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X DYNAMIC LENGTH LIMIT IS 8.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD03I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD03C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD03I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD03I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC X.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD03C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD03M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD03M.
