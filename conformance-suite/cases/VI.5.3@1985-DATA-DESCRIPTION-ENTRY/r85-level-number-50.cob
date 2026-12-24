      *>--- conformance-case
      *> id: r85-level-number-50
      *> rules: [1985-SR-VI.5.3.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.3.3 SR1: "Level-number in format 1 may be any
      *> number from 01 through 49 or 77."
      *> The level-number of B is 50.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A.
               50  B PIC X.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
