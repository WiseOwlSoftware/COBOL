*>--- conformance-case
*> id: program_sequence_follows_the_locale
*> rules: [GR-8.1.5-p3, 2014-GR-8.1.4-p3, 2002-GR-8.1.4-p3, GR-8.2.1-T1.1, 2014-GR-8.2-T1.1, 2002-GR-8.2-T1.1,
*>    GR-8.2.1-p3, 2014-GR-8.2-p3, 2002-GR-8.2-p3, GR-14.6.6-4, 2014-GR-14.6.6-4, 2002-GR-14.5.6-4, GR-8.3.2.2-p2,
*>    GR-12.3.7.4-7, 2002-GR-12.2.6.3-7, 2014-GR-12.3.6.3-7]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2002:8.1.4 p3, §2014:8.1.4 p3, §2023:8.1.5 p3: "When a locale is specified, the associated ordering is determined at runtime."
*> §2002:14.5.6 GR4, §2014:14.6.6 GR4, §2023:14.6.6 GR4: the alphabet of the PROGRAM COLLATING SEQUENCE clause is associated with a
*> locale, so its category LC_COLLATE is used for comparisons and ordering. The alphabet has no locale-name, so the locale is the one
*> "current at the time the collating sequence is used at runtime" (§2002:12.2.5.3 GR12).
*> The harness promises that SUITE-LOCALE and SUITE-OTHER-LC-COLLATE put the letters i and I in opposite orders. Which order each has is
*> not shown. The subprogram compares the two letters by a relation and by LOCALE-COMPARE, sorts them without a COLLATING SEQUENCE
*> phrase, and returns the three outcomes and the relation of the two sorted letters; it neither names a locale nor sets one.
*>  L1, L2    the comparison and the SORT agree with LOCALE-COMPARE for the locale that is current at the call.
*>  SWITCH    the two calls give opposite orders, so the order is not fixed when the unit is compiled or first called.
*>  CATEGORY  with LC_COLLATE of L1 and the other five categories of the other locale, the order is the one of L1: Table 1 gives the
*>            collating sequence to LC_COLLATE alone.
*> Fails if the unit compares in the native sequence, if the first order is kept, or if another category moves it.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24PSEQ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-COLLATE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R1 PIC X(4).
01 R2 PIC X(4).
01 R3 PIC X(4).
01 X1 PIC X(4).
01 X2 PIC X(4).
01 E1 PIC X.
01 E2 PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LOCALE-COMPARE("i" "I" L1) TO E1
    MOVE FUNCTION LOCALE-COMPARE("i" "I" L2) TO E2
    STRING E1 E1 E1 "<" DELIMITED BY SIZE INTO X1
    STRING E2 E2 E2 "<" DELIMITED BY SIZE INTO X2
    SET LOCALE LC_COLLATE TO L1
    CALL "S24PSEQS" USING R1
    IF R1 = X1 DISPLAY "L1 FOLLOWED" ELSE DISPLAY "L1 NOT FOLLOWED" END-IF
    SET LOCALE LC_COLLATE TO L2
    CALL "S24PSEQS" USING R2
    IF R2 = X2 DISPLAY "L2 FOLLOWED" ELSE DISPLAY "L2 NOT FOLLOWED" END-IF
    IF R1 = R2 DISPLAY "SWITCH WITHOUT EFFECT" ELSE DISPLAY "SWITCH: ANOTHER ORDER" END-IF
    SET LOCALE LC_ALL TO L2
    SET LOCALE LC_COLLATE TO L1
    CALL "S24PSEQS" USING R3
    IF R3 = R1 DISPLAY "CATEGORY: LC_COLLATE ALONE" ELSE DISPLAY "CATEGORY: ANOTHER" END-IF
    STOP RUN.
END PROGRAM S24PSEQ.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24PSEQS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER PROGRAM COLLATING SEQUENCE IS LOC.
SPECIAL-NAMES.
    ALPHABET LOC IS LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS 2 TIMES.
01 SMALL-I PIC X VALUE "i".
01 CAPITAL-I PIC X VALUE "I".
LINKAGE SECTION.
01 R PIC X(4).
PROCEDURE DIVISION USING R.
MAIN-P.
    IF SMALL-I < CAPITAL-I MOVE "<" TO R(1:1) ELSE MOVE ">" TO R(1:1) END-IF
    MOVE FUNCTION LOCALE-COMPARE(SMALL-I CAPITAL-I) TO R(2:1)
    MOVE "Ii" TO T
    SORT E ASCENDING KEY E
    IF T = "iI" MOVE "<" TO R(3:1) ELSE MOVE ">" TO R(3:1) END-IF
    MOVE FUNCTION LOCALE-COMPARE(E(1) E(2)) TO R(4:1)
    GOBACK.
END PROGRAM S24PSEQS.
