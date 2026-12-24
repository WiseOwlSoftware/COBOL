      *>--- conformance-case
      *> id: suite14-class-national-two-characters-through
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR17c4: "Each national literal, when a THROUGH
      *> phrase is specified, shall be one character in length."
      *> A two-character national literal is written with THROUGH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W2YMUI5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CZ FOR NATIONAL IS N"AB" THRU N"C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
