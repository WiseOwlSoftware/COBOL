*>--- conformance-case
*> id: case_conversion_follows_the_locale
*> rules: [2002-GR-8.2-T1.2, 2014-GR-8.2-T1.2, GR-8.2.1-T1.2]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2002:8.2, §2014:8.2 and §2023:8.2.1, Table 1: LC_CTYPE is the category of "Character classification and case conversion".
*> §2002:12.2.5.3 GR7a: with the CHARACTER CLASSIFICATION clause the LC_CTYPE of the specified locale is used for the mappings of the
*> functions UPPER-CASE and LOWER-CASE; LOCALE is the current locale. The harness promises that SUITE-LOCALE and
*> SUITE-OTHER-LC-CTYPE map the basic letters in two ways, in both functions. The texts are the locales' and are not shown.
*> CANCEL gives the subprogram its initial state, with which the classification takes effect (§2002:12.2.5.3 GR8).
*>  UPPER, LOWER  the two locales give two texts.
*>  CATEGORY      with LC_CTYPE of the first locale and the other categories of the second one, the texts are those of the first.
*> Not shown: the classification of characters.
*> Fails if the functions map in one way whatever the locale is, or by another category.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24CASL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-CTYPE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 U1 PIC X(60).
01 U2 PIC X(60).
01 U3 PIC X(60).
01 W1 PIC X(60).
01 W2 PIC X(60).
01 W3 PIC X(60).
PROCEDURE DIVISION.
MAIN-P.
    SET LOCALE LC_CTYPE TO L1
    CANCEL "S24CASLS"
    CALL "S24CASLS" USING U1 W1
    SET LOCALE LC_CTYPE TO L2
    CANCEL "S24CASLS"
    CALL "S24CASLS" USING U2 W2
    SET LOCALE LC_ALL TO L2
    SET LOCALE LC_CTYPE TO L1
    CANCEL "S24CASLS"
    CALL "S24CASLS" USING U3 W3
    IF U1 = U2 DISPLAY "UPPER: ONE TEXT" ELSE DISPLAY "UPPER: TWO TEXTS" END-IF
    IF W1 = W2 DISPLAY "LOWER: ONE TEXT" ELSE DISPLAY "LOWER: TWO TEXTS" END-IF
    IF U1 = U3 AND W1 = W3 DISPLAY "CATEGORY: LC_CTYPE ALONE" ELSE DISPLAY "CATEGORY: ANOTHER" END-IF
    STOP RUN.
END PROGRAM S24CASL.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24CASLS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER CHARACTER CLASSIFICATION IS LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 LETTERS PIC X(52) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz".
LINKAGE SECTION.
01 U PIC X(60).
01 W PIC X(60).
PROCEDURE DIVISION USING U W.
MAIN-P.
    MOVE FUNCTION UPPER-CASE(LETTERS) TO U
    MOVE FUNCTION LOWER-CASE(LETTERS) TO W
    GOBACK.
END PROGRAM S24CASLS.
