      *>--- conformance-case
      *> id: suite02_locale_clause_after_symbolic_characters
      *> rules: [2002-FMT-12.2.6.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.1: the symbolic-characters clause stands directly
      *> before the LOCALE clause, and IS and CHARACTERS are optional
      *> words of the two. The harness promises that SUITE-LOCALE and
      *> SUITE-OTHER-LC-TIME write a date in different ways.
      *> Fails if the LOCALE clause is taken for a further group of the
      *> symbolic-characters clause (§2002:8.9: LOCALE is reserved and
      *> names no character).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BLS1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC S1 66
           LOCALE L1 SUITE-LOCALE
           LOCALE L2 SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X.
       01  D1 PIC X(40).
       01  D2 PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE S1 TO X
           IF X = S1 DISPLAY "S1" END-IF
           MOVE FUNCTION LOCALE-DATE ("20021231" L1) TO D1
           MOVE FUNCTION LOCALE-DATE ("20021231" L2) TO D2
           IF D1 = D2 DISPLAY "ONE LOCALE"
           ELSE DISPLAY "TWO LOCALES" END-IF
           STOP RUN.
