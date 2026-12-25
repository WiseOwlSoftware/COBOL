      *>--- conformance-case
      *> id: set-program-pointer-from-data-pointer
      *> rules: [SR-14.9.39.3-21, 2014-SR-14.9.35.2-21,
      *>    2002-SR-14.8.35.2-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: set-program-pointer-from-data-pointer-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR21. Identifier-7 of the marked SET statement
      *> is a program-pointer, and identifier-8 is a data-pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPPD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       01  DP USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET PP TO DP
           DISPLAY "DONE".
           STOP RUN.
