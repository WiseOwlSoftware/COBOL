      *>--- conformance-case
      *> id: suite14_locale_time_from_seconds_by_locale_name
      *> rules: [RV-15.54.4-1, AR-15.54.3-2, 2014-RV-15.50.3-1,
      *>    2014-AR-15.50.2-2, RV-15.6-T21.48, 2014-RV-15.6-T22.44,
      *>    RV-15.54.4-2, 2014-RV-15.50.3-2, DOC-A.4.9-5]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:15.50.3 RV1: "If locale-name-1 is specified, the locale
      *> used for formatting the time is the one associated with
      *> locale-name-1; otherwise, the current locale is used." D1 and
      *> D2 are the results with L1 and L2 as the current locale. With
      *> the other locale current, the locale-name as argument gives
      *> the same results. They are the locales' and are not shown;
      *> the harness promises that the two locales differ here, so a
      *> compiler that ignores the SET statement and the argument
      *> alike shows THE LOCALES AGREE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLLTSEC.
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
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS
               (49507) TO D1
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS
               (49507) TO D2
           IF D1 NOT = D2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS
               (49507 L1) TO X
           IF X = D1 DISPLAY "L1 AS NAMED"
           ELSE DISPLAY "L1 NOT AS NAMED" END-IF
           SET LOCALE LC_TIME TO L1
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS
               (49507 L2) TO X
           IF X = D2 DISPLAY "L2 AS NAMED"
           ELSE DISPLAY "L2 NOT AS NAMED" END-IF
           STOP RUN.
