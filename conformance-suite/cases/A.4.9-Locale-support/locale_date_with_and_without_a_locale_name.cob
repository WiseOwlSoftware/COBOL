      *>--- conformance-case
      *> id: locale_date_with_and_without_a_locale_name
      *> rules: [DOC-A.4.9-3, 2014-DOC-A.4.8-3]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:A.4.9 item 3 (§2014:A.4.8 item 3): the LOCALE-DATE
      *> function. §2023:15.52.4 RV1: "If locale-name-1 is specified,
      *> the locale used for formatting the date is the one associated
      *> with locale-name-1; otherwise, the current locale is used."
      *> The harness promises that the two locales write a date in two
      *> ways. D1 and D2, the dates by name, are the locales' and are
      *> not shown; each is written while the other locale is current.
      *> Fails if the function gives its argument back or does not use
      *> the locale: D1 is then D2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LDNAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1 PIC X(40).
       01  D2 PIC X(40).
       01  C1 PIC X(40).
       01  C2 PIC X(40).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           SET LOCALE LC_TIME TO L2
           MOVE FUNCTION LOCALE-DATE ("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-DATE ("20021231") TO C2
           SET LOCALE LC_TIME TO L1
           MOVE FUNCTION LOCALE-DATE ("20021231" L2) TO D2
           MOVE FUNCTION LOCALE-DATE ("20021231") TO C1
           IF D1 NOT = D2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           IF C1 = D1 DISPLAY "L1 AS CURRENT LOCALE"
           ELSE DISPLAY "L1 NOT AS CURRENT LOCALE" END-IF
           IF C2 = D2 DISPLAY "L2 AS CURRENT LOCALE"
           ELSE DISPLAY "L2 NOT AS CURRENT LOCALE" END-IF
           STOP RUN.
