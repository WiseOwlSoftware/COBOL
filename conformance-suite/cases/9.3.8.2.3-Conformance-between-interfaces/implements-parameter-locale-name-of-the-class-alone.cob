*>--- conformance-case
*> id: implements-parameter-locale-name-of-the-class-alone
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-locale-name-absent-control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): locale specifications match only if "both specify the LOCALE phrase without a locale-name or both
*> specify the LOCALE phrase with the same external identification". The LOCALE phrase of the formal parameter has a
*> locale-name in the class and none in the interface; the SIZE phrases are the same.
*> Fails if the locale is compared only when the interface has a locale-name.
IDENTIFICATION DIVISION.
INTERFACE-ID. ILA3I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $Z9.99 LOCALE SIZE IS 8.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ILA3I.
IDENTIFICATION DIVISION.
CLASS-ID. ILA3C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-A IS SUITE-LOCALE.
REPOSITORY.
    CLASS BASE
    INTERFACE ILA3I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ILA3I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $Z9.99 LOCALE IS LC-A SIZE IS 8.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ILA3C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ILA3M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ILA3M.
