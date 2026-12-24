      *>--- conformance-case
      *> id: suite14-class-national-literal
      *> rules: [SR-12.3.7.3-17, 2014-SR-12.3.6.2-17,
      *>    2002-SR-12.2.6.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR17b3: "Each noninteger literal shall be an
      *> alphanumeric literal."
      *> The ALPHANUMERIC phrase is implied and the literal is national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W16AJ90Z.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CZ IS N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
