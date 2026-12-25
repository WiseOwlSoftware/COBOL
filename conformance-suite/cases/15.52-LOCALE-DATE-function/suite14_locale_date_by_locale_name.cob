      *>--- conformance-case
      *> id: suite14_locale_date_by_locale_name
      *> rules: [RV-15.52.4-1, AR-15.52.3-3, 2014-RV-15.48.3-1,
      *>    2014-AR-15.48.2-3, SR-12.3.7.3-10,
      *>    GR-8.3.2.2.14-p1, 2014-AR-15.3-7, 2014-SR-12.3.6.2-10,
      *>    2014-GR-8.3.1.1.1.14-p1, 2002-AR-15.2-7,
      *>    2002-SR-12.2.6.2-10, 2002-GR-8.3.1.1.1.14-p1, AR-15.3-8,
      *>    2002-RV-15.41.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:15.48.3 RV1: "If locale-name-1 is specified, the locale
      *> used for formatting the date is the one associated with
      *> locale-name-1; otherwise, the current locale is used." D1 and
      *> D2 are the results with L1 and L2 as the current locale. With
      *> the other locale current, the locale-name as argument gives
      *> the same results. They are the locales' and are not shown;
      *> the harness promises that the two locales differ here, so a
      *> compiler that ignores the SET statement and the argument
      *> alike shows THE LOCALES AGREE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLLDATE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(40).
       01 D2 PIC X(40).
       01 X PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_TIME TO L1
           MOVE FUNCTION LOCALE-DATE
               ("20021231") TO D1
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-DATE
               ("20021231") TO D2
           IF D1 NOT = D2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           MOVE FUNCTION LOCALE-DATE
               ("20021231" L1) TO X
           IF X = D1 DISPLAY "L1 AS NAMED"
           ELSE DISPLAY "L1 NOT AS NAMED" END-IF
           SET LOCALE LC_TIME TO L1
           MOVE FUNCTION LOCALE-DATE
               ("20021231" L2) TO X
           IF X = D2 DISPLAY "L2 AS NAMED"
           ELSE DISPLAY "L2 NOT AS NAMED" END-IF
           STOP RUN.
