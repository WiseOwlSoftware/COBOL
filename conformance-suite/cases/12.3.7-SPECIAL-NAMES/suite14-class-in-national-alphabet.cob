      *>--- conformance-case
      *> id: suite14-class-in-national-alphabet
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR17b1: "alphabet-name-4 shall reference an
      *> alphabet that defines an alphanumeric character set"
      *> The ALPHANUMERIC phrase is implied and the alphabet defines a
      *> national set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W7SVEBI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NL FOR NATIONAL IS N"P" N"Q"
<<         CLASS CZ IS "P" IN NL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
