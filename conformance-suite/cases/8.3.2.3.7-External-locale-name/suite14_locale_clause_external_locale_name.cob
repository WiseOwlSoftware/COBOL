      *>--- conformance-case
      *> id: suite14_locale_clause_external_locale_name
      *> rules: [GR-8.3.2.3.7-p1, GR-8.3.2.2.14-p1, AR-15.3-12,
      *>    2014-GR-8.3.1.1.2.6-p1, 2014-GR-8.3.1.1.1.14-p1,
      *>    2014-AR-15.3-7, 2002-GR-8.3.1.1.2.6-p1,
      *>    2002-GR-8.3.1.1.1.14-p1, 2002-AR-15.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.1.2.6: "An external-locale-name identifies a
      *> locale that specifies a set of cultural elements. This locale
      *> is provided in the operating environment." The LOCALE clause
      *> names the locale by a word; it is the current locale after
      *> SET LOCALE, so a date is written as it is with the
      *> locale-name as argument. The date itself is the locale's and
      *> is not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLLOCNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE-NAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(40).
       01 B PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_TIME TO L1
           MOVE FUNCTION LOCALE-DATE("20021231") TO A
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO B
           IF A = B DISPLAY "THE LOCALE NAMED"
           ELSE DISPLAY "ANOTHER LOCALE" END-IF
           STOP RUN.
