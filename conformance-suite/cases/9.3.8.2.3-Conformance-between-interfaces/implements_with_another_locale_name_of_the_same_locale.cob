*>--- conformance-case
*> id: implements_with_another_locale_name_of_the_same_locale
*> rules: [GR-9.3.8.2.3-3, GR-9.3.8.2.3-6, 2014-GR-9.3.8.1.2-3, 2014-GR-9.3.8.1.2-6, 2002-GR-9.3.7.1.2-3,
*>    2002-GR-9.3.7.1.2-6, 2014-GR-8.3.1.1.1-p2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:9.3.8.2.3 3) and 6), §2014:9.3.8.1.2 and §2002:9.3.7.1.2 the same: locale specifications in the PICTURE clauses
*> match if "both specify the LOCALE phrase with the same external identification, where the external identification is
*> the external-locale-name or literal value associated with the locale-name in the LOCALE clause of the SPECIAL-NAMES
*> paragraph." LC-A of the interface and LC-B of the class stand for one external locale, so the pictures match: MP has
*> the picture in its parameter and MR in its returning item.
*> Fails if the locale-names are compared in place of the locales they stand for. (Two locales behind one name are in
*> implements-parameter-locale-differs and implements-returning-item-locale-differs.)
*> §2014:8.3.1.1.1 p2 lists the types of user-defined words. LC-A is a locale-name: the program declares and uses it.
IDENTIFICATION DIVISION.
INTERFACE-ID. ICD43I.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-A IS SUITE-LOCALE.
PROCEDURE DIVISION.
METHOD-ID. MP.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC ZZ9.99 LOCALE IS LC-A SIZE IS 8.
PROCEDURE DIVISION USING P.
END METHOD MP.
METHOD-ID. MR.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC ZZ9.99 LOCALE IS LC-A SIZE IS 8.
PROCEDURE DIVISION RETURNING P.
END METHOD MR.
END INTERFACE ICD43I.
IDENTIFICATION DIVISION.
CLASS-ID. ICD43C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LC-B IS SUITE-LOCALE.
REPOSITORY.
    CLASS BASE
    INTERFACE ICD43I.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICD43I.
PROCEDURE DIVISION.
METHOD-ID. MP.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC ZZ9.99 LOCALE IS LC-B SIZE IS 8.
PROCEDURE DIVISION USING P.
    CONTINUE.
END METHOD MP.
METHOD-ID. MR.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC ZZ9.99 LOCALE IS LC-B SIZE IS 8.
PROCEDURE DIVISION RETURNING P.
    MOVE 1 TO P.
END METHOD MR.
END OBJECT.
END CLASS ICD43C.
IDENTIFICATION DIVISION.
PROGRAM-ID. ICD43M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS ICD43C
    INTERFACE ICD43I.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE ICD43C.
01 I USAGE OBJECT REFERENCE ICD43I.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE ICD43C "NEW" RETURNING O
    SET I TO O
    IF I = O DISPLAY "THE CLASS HAS THE INTERFACE" END-IF
    STOP RUN.
END PROGRAM ICD43M.
