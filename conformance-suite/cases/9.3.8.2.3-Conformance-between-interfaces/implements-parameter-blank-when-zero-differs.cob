*>--- conformance-case
*> id: implements-parameter-blank-when-zero-differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-blank-when-zero-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "the corresponding formal parameter in interface-1 has the same ... ANY LENGTH, BLANK WHEN
*> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The formal parameter of the prototype has the BLANK WHEN ZERO clause, that of the method has not.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD02I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3) BLANK WHEN ZERO.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD02I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD02C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD02I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD02I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(3).
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD02C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD02M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD02M.
