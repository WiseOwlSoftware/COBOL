*>--- conformance-case
*> id: implements_locale_name_differs
*> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3, 2002-GR-9.3.7.1.2-3,
*>    GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-6]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3) and 6): locale specifications match if "both specify the LOCALE phrase with the same external
*> identification, where the external identification is the external-locale-name or literal value associated with"
*> the locale-name in the LOCALE clause.
*> The locale-name is LC-A in the interface and LC-B in the class, and both are associated with the external-locale-name
*> SUITE-LOCALE. The SIZE phrases are the same, so the parameters and the returning items match.
*> Fails if a compiler compares the locale-names as they are written.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD42I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-A IS SUITE-LOCALE.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $Z9.99 LOCALE IS LC-A SIZE IS 8.
01 R PIC $Z9.99 LOCALE IS LC-A SIZE IS 8.
PROCEDURE DIVISION USING P RETURNING R.
END METHOD M.
END INTERFACE ICD42I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD42C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-B IS SUITE-LOCALE.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD42I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD42I.
PROCEDURE DIVISION.
METHOD-ID. M.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC $Z9.99 LOCALE IS LC-B SIZE IS 8.
01 R PIC $Z9.99 LOCALE IS LC-B SIZE IS 8.
PROCEDURE DIVISION USING P RETURNING R.
    CONTINUE.
END METHOD M.
END OBJECT.
END CLASS ICD42C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD42M.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "THE CLASS CONFORMS"
    STOP RUN.
END PROGRAM ICD42M.
