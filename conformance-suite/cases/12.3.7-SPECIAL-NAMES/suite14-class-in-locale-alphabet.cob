      *>--- conformance-case
      *> id: suite14-class-in-locale-alphabet
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR17d: "Alphabet-name-4 shall not reference an
      *> alphabet specified with the LOCALE phrase."
      *> The alphabet is specified with the LOCALE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1EGPJ33.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS LOCALE
<<         CLASS CZ IS "P" IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
