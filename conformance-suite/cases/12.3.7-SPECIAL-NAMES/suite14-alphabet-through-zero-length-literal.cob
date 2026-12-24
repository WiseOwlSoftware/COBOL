      *>--- conformance-case
      *> id: suite14-alphabet-through-zero-length-literal
      *> rules: [SR-12.3.7.3-11, 2014-SR-12.3.6.2-11]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_special_names_literals
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR11: "shall specify neither a
      *> symbolic-character figurative constant nor a zero-length
      *> literal."
      *> A literal of the clause has length zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WU6I3TZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET AZ IS "A" THRU "".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
