*>--- conformance-case
*> id: implements-parameter-aligned-differs
*> rules: [GR-9.3.8.2.3-3]
*> flag: {kind: syntax, at: {from: 2023}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-aligned-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "the corresponding formal parameter in interface-1 has the same ... ANY LENGTH, BLANK WHEN
*> ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses".
*> The formal parameter of the prototype has the ALIGNED clause, that of the method has not. The clause is in the list
*> from COBOL 2023.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD08I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 1(4) USAGE BIT ALIGNED.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD08I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD08C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD08I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD08I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 1(4) USAGE BIT.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD08C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD08M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD08M.
