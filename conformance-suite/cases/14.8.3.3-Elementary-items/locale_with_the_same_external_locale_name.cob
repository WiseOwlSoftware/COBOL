*>--- conformance-case
*> id: locale_with_the_same_external_locale_name
*> rules: [GR-14.8.3.3-L3.1, 2014-SR-14.8.2.2-L3.1, 2002-SR-14.7.2.2-L3.1,
*>    GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:14.8.2.3.2 and §2023:14.8.3.3 (§2014:14.8.1.2.1, §2014:14.8.2.2, §2002:14.7.1.2.1, §2002:14.7.2.2): two LOCALE
*> phrases with a locale-name match if both have "the same external identification, where the external
*> identification is the external-locale-name or literal value associated with a locale-name in the LOCALE clause".
*> SUITE-LOCALE-NAME is an external-locale-name, a word; SUITE-LOCALE-2 is a literal for another locale.
*> LA and LB, the locale-names of the two source elements, are associated with the same external-locale-name.
*> The control of returning-external-locale-name-to-a-literal-locale and
*> argument-literal-locale-for-an-external-locale-name.
*> Fails if a compiler compares the locale-names, or knows the identification only where it is a literal.
IDENTIFICATION DIVISION.
CLASS-ID. A26LNK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LB IS SUITE-LOCALE-NAME.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. TAKE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC Z(4)9.99 LOCALE IS LB SIZE IS 20.
PROCEDURE DIVISION USING L.
P1.
    DISPLAY "TAKEN".
END METHOD TAKE.
METHOD-ID. GIVE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC Z(4)9.99 LOCALE IS LB SIZE IS 20.
PROCEDURE DIVISION RETURNING L.
P1.
    MOVE 5 TO L
    DISPLAY "GIVEN".
END METHOD GIVE.
END OBJECT.
END CLASS A26LNK.
IDENTIFICATION DIVISION.
PROGRAM-ID. A26LNM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE LA IS SUITE-LOCALE-NAME
    LOCALE LC IS SUITE-LOCALE-2.
REPOSITORY.
    CLASS A26LNK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE A26LNK.
01 A PIC Z(4)9.99 LOCALE IS LA SIZE IS 20.
01 C PIC Z(4)9.99 LOCALE IS LC SIZE IS 20.
PROCEDURE DIVISION.
M-P.
    INVOKE A26LNK "NEW" RETURNING O
    MOVE 7 TO A
    MOVE 7 TO C
    INVOKE O "TAKE" USING A
    INVOKE O "GIVE" RETURNING A
    GOBACK.
END PROGRAM A26LNM.
