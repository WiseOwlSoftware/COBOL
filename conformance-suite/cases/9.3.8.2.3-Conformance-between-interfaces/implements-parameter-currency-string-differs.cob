*>--- conformance-case
*> id: implements-parameter-currency-string-differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-currency-string-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "Currency symbols match if and only if the corresponding currency strings are the same." The
*> formal parameter is PIC $$9 in both; $ stands for EUR in the interface and for GBP in the class.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD09I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $$9.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD09I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD09C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "$".
REPOSITORY.
    CLASS BASE
    INTERFACE ICD09I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD09I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $$9.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD09C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD09M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD09M.
