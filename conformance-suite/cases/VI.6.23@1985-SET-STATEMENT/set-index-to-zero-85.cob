      *>--- conformance-case
      *> id: set-index-to-zero-85
      *> rules: [1985-SR-VI.6.23.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: set-index-to-zero-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR4. integer-1 of the marked SET statement is
      *> zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTOZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 9 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET IX TO 0
           DISPLAY "DONE".
           STOP RUN.
