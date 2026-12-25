*>--- conformance-case
*> id: implements-returning-item-currency-string-differs
*> rules: [GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-currency-string-differs-control
*> source-format: free
*>---
*> §2023:9.3.8.2.3 6): "Currency symbols match if and only if the corresponding currency strings are the same." The
*> returning item is PIC $$9 in both; $ stands for EUR in the interface and for GBP in the class.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD21I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC $$9.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICD21I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD21C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CURRENCY SIGN IS "GBP" WITH PICTURE SYMBOL "$".
REPOSITORY.
    CLASS BASE
    INTERFACE ICD21I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD21I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC $$9.
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD21C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD21M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD21M.
