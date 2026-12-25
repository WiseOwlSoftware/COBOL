*>--- conformance-case
*> id: implements-parameter-decimal-point-differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-decimal-point-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "Comma picture symbols match if and only if the DECIMAL-POINT IS COMMA clause is in effect for
*> both or for neither of these interfaces." The formal parameter is PIC ZZ9,99 in both; the interface has the clause
*> and the class has not.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD10I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC ZZ9,99.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD10I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD10C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD10I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD10I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC ZZ9,99.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD10C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD10M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD10M.
