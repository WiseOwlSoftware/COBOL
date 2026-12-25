*>--- conformance-case
*> id: implements-returning-item-locale-differs
*> rules: [GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-locale-differs-control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 6): "both specify the LOCALE phrase with the same external identification". The returning item is
*> described with the locale-name LC-A in both; it names one locale in the interface and another in the class.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD23I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-A IS SUITE-LOCALE.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC $Z9.99 LOCALE IS LC-A SIZE IS 8.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ICD23I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD23C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-A IS SUITE-LOCALE-2.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD23I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD23I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC $Z9.99 LOCALE IS LC-A SIZE IS 8.
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD23C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD23M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD23M.
