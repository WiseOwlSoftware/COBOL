*>--- conformance-case
*> id: implements-returning-item-aligned-differs
*> rules: [GR-9.3.8.2.3-6]
*> flag: {kind: syntax, at: {from: 2023}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-aligned-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 6): "the corresponding returning item has the same ... ANY LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH,
*> JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The returning item of the prototype has the ALIGNED clause, that of the method has not. The clause is in the list
*> from COBOL 2023.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD20I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 1(4) USAGE BIT ALIGNED.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICD20I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD20C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD20I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD20I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 1(4) USAGE BIT.
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD20C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD20M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD20M.
