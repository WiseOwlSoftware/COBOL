      *>--- conformance-case
      *> id: suite14-class-national-zero-ordinal
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR17c2: "shall be an unsigned integer and shall
      *> have a value within the range of one through"
      *> Zero is no ordinal of the native national set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1EZWS0L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CZ FOR NATIONAL IS 0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
