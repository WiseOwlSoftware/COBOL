      *>--- conformance-case
      *> id: test_numval_c_locale_forms
      *> rules: [DOC-A.4.9-12, 2014-DOC-A.4.8-12, RV-15.6-T21.88,
      *>    2014-RV-15.6-T22.81, 2002-AR-15.76.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:A.4.9 item 12 (§2014:A.4.8 item 12): the LOCALE keyword
      *> and locale-name-1 of the TEST-NUMVAL-C function. An amount is
      *> read by category LC_MONETARY of the locale named, and of the
      *> current locale when LOCALE has no name (§2023:15.68.3 AR5).
      *> The harness promises that 1,234.50 is an amount in one of the
      *> two locales and not in the other, so the results P1 and P2,
      *> which are the locales' and are not shown, differ. LOCALE
      *> without a name gives each of them in its own locale, and a
      *> locale-name gives them whatever locale is current. Spaces
      *> alone are an error in every locale: LENGTH + 1, 4
      *> (§2023:15.94.4 RV1c).
      *> Fails if a form is refused, or if the keyword or the name is
      *> read and not used: P1 is then P2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNVCLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-MONETARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P1 PIC 99.
       01  P2 PIC 99.
       01  R1 PIC 99.
       01  R2 PIC 99.
       01  R-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           SET LOCALE LC_MONETARY TO L2
           MOVE FUNCTION TEST-NUMVAL-C ("1,234.50" LOCALE L1) TO P1
           MOVE FUNCTION TEST-NUMVAL-C ("1,234.50" LOCALE) TO R2
           SET LOCALE LC_MONETARY TO L1
           MOVE FUNCTION TEST-NUMVAL-C ("1,234.50" LOCALE L2) TO P2
           MOVE FUNCTION TEST-NUMVAL-C ("1,234.50" LOCALE) TO R1
           IF P1 NOT = P2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           IF R1 = P1 DISPLAY "L1 AS CURRENT LOCALE"
           ELSE DISPLAY "L1 NOT AS CURRENT LOCALE" END-IF
           IF R2 = P2 DISPLAY "L2 AS CURRENT LOCALE"
           ELSE DISPLAY "L2 NOT AS CURRENT LOCALE" END-IF
           MOVE FUNCTION TEST-NUMVAL-C ("   " LOCALE L1) TO R-E
           DISPLAY "SPACES " R-E
           STOP RUN.
