      *>--- conformance-case
      *> id: suite14-alphabet-through-symbolic-character
      *> rules: [SR-12.3.7.3-11, 2014-SR-12.3.6.2-11,
      *>    2002-SR-12.2.6.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR11: "shall specify neither a
      *> symbolic-character figurative constant nor a zero-length
      *> literal."
      *> A literal of the clause is a symbolic-character figurative
      *> constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1NN8MLU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET AZ IS "A" THRU ALL SA
           SYMBOLIC CHARACTERS SA IS 1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
