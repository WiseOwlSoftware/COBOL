*>--- conformance-case
*> id: implements-parameter-locale-phrase-of-the-interface-alone
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: implements-parameter-locale-name-absent-control
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3): locale specifications in the PICTURE clauses match only if "both specify the same SIZE phrase in
*> the LOCALE phrase of the PICTURE clause" and "both specify the LOCALE phrase". The PICTURE clause of the
*> formal parameter has the LOCALE phrase in the interface and has none in the class; the character-strings are the same.
*> Fails if locale specifications are compared only where both PICTURE clauses have a LOCALE phrase.
IDENTIFICATION DIVISION.
INTERFACE-ID. ILP3I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $Z9.99 LOCALE SIZE IS 8.
PROCEDURE DIVISION USING P.
END METHOD M.
END INTERFACE ILP3I.
IDENTIFICATION DIVISION.
CLASS-ID. ILP3C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE ILP3I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ILP3I.
PROCEDURE DIVISION.
METHOD-ID. M. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $Z9.99.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ILP3C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ILP3M.
PROCEDURE DIVISION.
MAIN-PARA.
    STOP RUN.
END PROGRAM ILP3M.
