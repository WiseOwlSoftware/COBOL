      *>--- conformance-case
      *> id: suite14-symbolic-in-national-alphabet
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_characters_in_alphabets
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR16e1: "alphabet-name-3 shall reference an
      *> alphabet that defines an alphanumeric character set"
      *> The ALPHANUMERIC phrase is implied and the alphabet defines a
      *> national set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W159W27D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NL FOR NATIONAL IS N"P" N"Q"
<<         SYMBOLIC CHARACTERS S1 IS 1 IN NL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
