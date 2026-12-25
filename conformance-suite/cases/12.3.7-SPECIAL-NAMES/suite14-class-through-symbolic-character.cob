      *>--- conformance-case
      *> id: suite14-class-through-symbolic-character
      *> rules: [SR-12.3.7.3-11, 2014-SR-12.3.6.2-11]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR11: "shall specify neither a
      *> symbolic-character figurative constant nor a zero-length
      *> literal."
      *> Literal-6, the one after THRU, is a symbolic-character
      *> figurative constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCYZ0ZJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         CLASS CZ IS "A" THRU ALL SA
           SYMBOLIC CHARACTERS SA IS 1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
