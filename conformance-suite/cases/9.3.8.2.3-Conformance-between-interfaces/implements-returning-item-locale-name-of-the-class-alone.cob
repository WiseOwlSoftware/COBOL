*>--- conformance-case
*> id: implements-returning-item-locale-name-of-the-class-alone
*> rules: [GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-returning-item-locale-name-absent-control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 6): locale specifications match only if "both specify the LOCALE phrase without a locale-name or both
*> specify the LOCALE phrase with the same external identification". The LOCALE phrase of the returning item has a
*> locale-name in the class and none in the interface; the SIZE phrases are the same.
*> Fails if the locale is compared only when the interface has a locale-name.
IDENTIFICATION DIVISION.
INTERFACE-ID. ILA6I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC $Z9.99 LOCALE SIZE IS 8.
PROCEDURE DIVISION RETURNING R.
END METHOD M.
END INTERFACE ILA6I.
IDENTIFICATION DIVISION.
CLASS-ID. ILA6C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-A IS SUITE-LOCALE.
REPOSITORY.
    CLASS BASE
    INTERFACE ILA6I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ILA6I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC $Z9.99 LOCALE IS LC-A SIZE IS 8.
PROCEDURE DIVISION RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ILA6C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ILA6M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ILA6M.
