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
      *> and give one date, and one time, the same text; LX3 has the
      *> literal of a locale that writes both in another way, as the
      *> harness promises. The texts themselves are not shown, as the
      *> locale decides them. The other operand of the clause, an
      *> external-locale-name, is in
      *> suite14_locale_clause_external_locale_name.
      *> Fails if the literal is ignored and every locale-name gives
      *> the current locale: then the third is the same too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LOCID.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LX1 IS SUITE-LOCALE
           LOCALE LX2 IS SUITE-LOCALE
           LOCALE LX3 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(40).
       01 D2 PIC X(40).
       01 T1 PIC X(40).
       01 T2 PIC X(40).
       01 D3 PIC X(40).
       01 T3 PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE ("20021231" LX1) TO D1
           MOVE FUNCTION LOCALE-DATE ("20021231" LX2) TO D2
           MOVE FUNCTION LOCALE-TIME ("134507" LX1) TO T1
           MOVE FUNCTION LOCALE-TIME ("134507" LX2) TO T2
           MOVE FUNCTION LOCALE-DATE ("20021231" LX3) TO D3
           MOVE FUNCTION LOCALE-TIME ("134507" LX3) TO T3
           IF D1 = D2 DISPLAY "ONE DATE"
           ELSE DISPLAY "TWO DATES" END-IF
           IF T1 = T2 DISPLAY "ONE TIME"
           ELSE DISPLAY "TWO TIMES" END-IF
           IF D1 NOT = D3 AND T1 NOT = T3 DISPLAY "ANOTHER LOCALE"
           ELSE DISPLAY "THE SAME LOCALE" END-IF
           STOP RUN.
