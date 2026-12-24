      *>--- conformance-case
      *> id: suite14-class-through-zero-length-literal
      *> rules: [SR-12.3.7.3-11, 2014-SR-12.3.6.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.6.2 SR11: "shall specify neither a
      *> symbolic-character figurative constant nor a zero-length
      *> literal."
      *> A literal of the clause has length zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W129ITU4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS CZ IS "A" THRU "".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
