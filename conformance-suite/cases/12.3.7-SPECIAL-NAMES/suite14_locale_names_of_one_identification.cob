      *>--- conformance-case
      *> id: suite14_locale_names_of_one_identification
      *> rules: [GR-12.3.7.4-5, 2002-GR-12.2.6.3-5,
      *>    2014-GR-12.3.6.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.3 GR5: "When the LOCALE clause is specified,
      *> locale-name-1 references a locale identified by
      *> external-locale-name-1 or the value of literal-4."
      *> LX1 and LX2 have one literal, so they reference one locale
      *> and give one date, and one time, the same text. The texts
      *> themselves are not shown, as the locale decides them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LOCID.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LX1 IS SUITE-LOCALE
           LOCALE LX2 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(40).
       01 D2 PIC X(40).
       01 T1 PIC X(40).
       01 T2 PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE ("20240315" LX1) TO D1
           MOVE FUNCTION LOCALE-DATE ("20240315" LX2) TO D2
           MOVE FUNCTION LOCALE-TIME ("143000" LX1) TO T1
           MOVE FUNCTION LOCALE-TIME ("143000" LX2) TO T2
           IF D1 = D2 DISPLAY "ONE DATE"
           ELSE DISPLAY "TWO DATES" END-IF
           IF T1 = T2 DISPLAY "ONE TIME"
           ELSE DISPLAY "TWO TIMES" END-IF
           STOP RUN.
