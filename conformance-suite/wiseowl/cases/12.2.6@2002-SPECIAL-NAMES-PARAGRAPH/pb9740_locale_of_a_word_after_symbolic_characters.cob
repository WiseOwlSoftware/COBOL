      *>--- conformance-case
      *> id: pb9740_locale_of_a_word_after_symbolic_characters
      *> rules: [2002-FMT-12.2.6.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.1: a LOCALE clause with IS and an
      *> external-locale-name after a symbolic-characters clause whose
      *> ordinal is a constant-name (kb/Work PB9740): the IS is that of
      *> the LOCALE clause. Ordinal 66 is the letter A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9740C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC S1 K1
           LOCALE L1 IS EN-US.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K1 CONSTANT AS 66.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY S1
           SET LOCALE LC_ALL TO L1
           DISPLAY "SET"
           STOP RUN.
