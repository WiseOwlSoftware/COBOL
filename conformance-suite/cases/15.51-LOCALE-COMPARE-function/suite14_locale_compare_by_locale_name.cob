      *>--- conformance-case
      *> id: suite14_locale_compare_by_locale_name
      *> rules: [RV-15.51.4-3, AR-15.51.3-4, 2014-RV-15.47.3-3,
      *>    2014-AR-15.47.2-4, 2002-RV-15.40.3-3, 2002-FMT-15.40.1,
      *>    GR-14.6.6-7, FMT-15.51.2, 2014-GR-14.6.6-7,
      *>    2002-GR-14.5.6-7, DOC-A.4.9-2]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:15.47.3 RV3: "If locale-name-1 is specified, the locale
      *> used for comparison is the one associated with locale-name-1;
      *> otherwise, the current locale is used." D1 and D2 are the
      *> results with L1 and L2 as the current locale. With the other
      *> locale current, the locale-name as argument gives the same
      *> results. They are the locales' and are not shown; the harness
      *> promises that the two locales differ here, so a compiler that
      *> ignores the SET statement and the argument alike shows THE
      *> LOCALES AGREE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLLCOMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(40).
       01 D2 PIC X(40).
       01 X PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_COLLATE TO L1
           MOVE FUNCTION LOCALE-COMPARE
               ("i" "I") TO D1
           SET LOCALE LC_COLLATE TO L2
           MOVE FUNCTION LOCALE-COMPARE
               ("i" "I") TO D2
           IF D1 NOT = D2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           MOVE FUNCTION LOCALE-COMPARE
               ("i" "I" L1) TO X
           IF X = D1 DISPLAY "L1 AS NAMED"
           ELSE DISPLAY "L1 NOT AS NAMED" END-IF
           SET LOCALE LC_COLLATE TO L1
           MOVE FUNCTION LOCALE-COMPARE
               ("i" "I" L2) TO X
           IF X = D2 DISPLAY "L2 AS NAMED"
           ELSE DISPLAY "L2 NOT AS NAMED" END-IF
           STOP RUN.
