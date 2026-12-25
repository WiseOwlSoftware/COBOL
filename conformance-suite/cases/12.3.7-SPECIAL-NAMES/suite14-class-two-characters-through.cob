      *>--- conformance-case
      *> id: suite14-class-two-characters-through
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR17b4: "Each alphanumeric literal, when a
      *> THROUGH phrase is specified, shall be one character in length."
      *> A two-character literal is written with THROUGH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11Y3TQP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CZ IS "AB" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
