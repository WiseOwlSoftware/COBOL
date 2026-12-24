      *>--- conformance-case
      *> id: pb9231-justified-index-85
      *> rules: [1985-SR-VI.5.6.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.6.3 SR4: "The JUSTIFIED clause must not be
      *> specified for an index data item."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231J5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE IS INDEX JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
