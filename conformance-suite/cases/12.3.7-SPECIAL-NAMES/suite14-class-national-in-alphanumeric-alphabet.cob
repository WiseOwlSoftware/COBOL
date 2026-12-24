      *>--- conformance-case
      *> id: suite14-class-national-in-alphanumeric-alphabet
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR17c1: "alphabet-name-4 shall reference an
      *> alphabet that defines a national character set"
      *> The NATIONAL phrase is specified and the alphabet defines an
      *> alphanumeric set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WI1DOIP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "P" "Q"
<<         CLASS CZ FOR NATIONAL IS N"P" IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
