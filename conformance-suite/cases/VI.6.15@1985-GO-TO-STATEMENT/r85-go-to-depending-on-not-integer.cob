      *>--- conformance-case
      *> id: r85-go-to-depending-on-not-integer
      *> rules: [1985-SR-VI.6.15.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.15.3 SR1: "Identifier-1 must reference a numeric
      *> elementary data item which is an integer."
      *> S is PIC 9V9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C37.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC 9V9 VALUE 2.
       PROCEDURE DIVISION.
       M.
           GO TO M M DEPENDING ON S.
           STOP RUN.
