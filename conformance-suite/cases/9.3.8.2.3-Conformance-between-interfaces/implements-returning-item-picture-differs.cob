*>--- conformance-case
*> id: implements-returning-item-picture-differs
*> rules: [GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-picture-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 6): "the corresponding returning item has the same ... ANY LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH,
*> JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The returning item of the prototype is PIC X(3), that of the method PIC A(3).
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD17I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(3).
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICD17I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD17C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD17I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD17I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC A(3).
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD17C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD17M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD17M.
