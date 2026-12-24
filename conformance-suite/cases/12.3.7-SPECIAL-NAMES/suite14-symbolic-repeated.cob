      *>--- conformance-case
      *> id: suite14-symbolic-repeated
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_characters_in_alphabets
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR16a: "A given symbolic-character-1 may be
      *> specified only once"
      *> S1 is specified in two SYMBOLIC CHARACTERS clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11MTAL4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS S1 IS 66
<<         SYMBOLIC CHARACTERS S1 IS 67.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
