*>--- conformance-case
*> id: implements-returning-item-dynamic-length-differs
*> rules: [GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-6]
*> flag: {kind: syntax, at: {from: 2014}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-dynamic-length-differs-control
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 6): "the corresponding returning item has the same ... ANY LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH,
*> JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The returning item of the prototype has the DYNAMIC LENGTH clause, that of the method has not.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD15I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X DYNAMIC LENGTH LIMIT IS 8.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICD15I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD15C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD15I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD15I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X.
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD15C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD15M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD15M.
