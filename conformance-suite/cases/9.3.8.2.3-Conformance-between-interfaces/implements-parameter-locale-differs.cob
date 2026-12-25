*>--- conformance-case
*> id: implements-parameter-locale-differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-locale-differs-control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): "both specify the LOCALE phrase with the same external identification". The formal parameter is
*> described with the locale-name LC-A in both; it names one locale in the interface and another in the class.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD11I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-A IS SUITE-LOCALE.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $Z9.99 LOCALE IS LC-A SIZE IS 8.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ICD11I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD11C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-A IS SUITE-LOCALE-2.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD11I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD11I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $Z9.99 LOCALE IS LC-A SIZE IS 8.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD11C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD11M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ICD11M.
