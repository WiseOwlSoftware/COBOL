      *>--- conformance-case
      *> id: suite14-symbolic-national-in-alphanumeric-alphabet
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_symbolic_characters_in_alphabets
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR16f1: "alphabet-name-3 shall reference an
      *> alphabet that defines a national character set"
      *> The NATIONAL phrase is specified and the alphabet defines an
      *> alphanumeric set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WXT0MQ8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "P" "Q"
<<         SYMBOLIC CHARACTERS FOR NATIONAL S1 IS 1 IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
