      *>--- conformance-case
      *> id: suite14_locale_clause_external_locale_name
      *> rules: [GR-8.3.2.3.7-p1, GR-8.3.2.2.14-p1, AR-15.3-12,
      *>    2014-GR-8.3.1.1.2.6-p1, 2014-GR-8.3.1.1.1.14-p1,
      *>    2014-AR-15.3-7, 2002-GR-8.3.1.1.2.6-p1,
      *>    2002-GR-8.3.1.1.1.14-p1, 2002-AR-15.2-7,
      *>    GR-12.3.7.4-5, 2014-GR-12.3.6.3-5, 2002-GR-12.2.6.3-5,
      *>    FMT-12.3.7.2, GR-8.3.2.3.1-p2, 2014-FMT-12.3.6.1,
      *>    AR-15.3-8, 2002-FMT-12.2.6.1]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:8.3.1.1.2.6: "An external-locale-name identifies a
      *> locale that specifies a set of cultural elements. This locale
      *> is provided in the operating environment." The word of LN
      *> identifies the same locale as the literal of L1 (the harness
      *> promises it), another than L2: with L2 as the current locale,
      *> LN as argument writes the date as L1 does and not as L2 does,
      *> and so does LN as the current locale. The dates are the
      *> locales' and are not shown.
      *> §2002:12.2.6.3 GR5: "locale-name-1 references a locale
      *> identified by external-locale-name-1 or the value of
      *> literal-4": LN is of the first form, L1 and L2 are of the
      *> second.
      *> Fails if a LOCALE clause is ignored and each name gives the
      *> current locale: LN then writes the date of L2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLLOCNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LN IS SUITE-LOCALE-NAME
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(40).
       01 D2 PIC X(40).
       01 X PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE("20021231" L1) TO D1
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-DATE("20021231") TO D2
           MOVE FUNCTION LOCALE-DATE("20021231" LN) TO X
           IF X = D1 AND X NOT = D2 DISPLAY "THE LOCALE NAMED"
           ELSE DISPLAY "ANOTHER LOCALE" END-IF
           SET LOCALE LC_TIME TO LN
           MOVE FUNCTION LOCALE-DATE("20021231") TO X
           IF X = D1 AND X NOT = D2 DISPLAY "THE LOCALE SET"
           ELSE DISPLAY "ANOTHER LOCALE" END-IF
           STOP RUN.
